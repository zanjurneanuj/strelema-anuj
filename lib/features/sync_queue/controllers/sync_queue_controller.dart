import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../core/services/connectivity_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/snackbars.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/models/client_model.dart';
import '../../new_entry/models/grievance_model.dart';
import '../../new_entry/repositories/grievance_repository.dart';
import '../services/grievance_api.dart';

enum QueueFilter {
  all('All'),
  pending('Pending'),
  failed('Failed'),
  synced('Synced');

  const QueueFilter(this.label);

  final String label;
}

class QueueSection {
  const QueueSection(this.title, this.entries);

  final String title;
  final List<GrievanceModel> entries;
}

class SyncQueueController extends GetxController {
  SyncQueueController(
    this._home,
    this._repository,
    this._api,
    this._connectivity,
  );

  final HomeController _home;
  final GrievanceRepository _repository;
  final GrievanceApi _api;
  final ConnectivityService _connectivity;

  final RxList<GrievanceModel> entries = <GrievanceModel>[].obs;
  final RxBool isLoading = true.obs;
  final Rx<QueueFilter> filter = QueueFilter.all.obs;
  final RxnString clientFilter = RxnString();
  final RxBool autoSync = true.obs;

  final RxBool isSyncing = false.obs;
  final RxnString syncingId = RxnString();
  final RxInt syncIndex = 0.obs;
  final RxInt syncTotal = 0.obs;
  final Rxn<UploadProgress> progress = Rxn<UploadProgress>();

  final List<Worker> _workers = [];
  CancelToken? _cancelToken;

  bool get isOnline => _connectivity.isOnline.value;

  String get networkLabel => _connectivity.networkLabel;

  List<ClientModel> get clients => _home.clients;

  List<GrievanceModel> get _scoped {
    final client = clientFilter.value;
    if (client == null) return entries;
    return entries.where((e) => e.clientId == client).toList();
  }

  int countOf(QueueFilter value) {
    if (value == QueueFilter.all) return _scoped.length;
    return _scoped.where((e) => _matches(e, value)).length;
  }

  int get queueCount =>
      entries.where((e) => e.status != SyncStatus.synced).length;

  DateTime? get lastSyncedAt {
    DateTime? latest;
    for (final entry in entries) {
      final at = entry.syncedAt;
      if (at != null && (latest == null || at.isAfter(latest))) latest = at;
    }
    return latest;
  }

  double get overallProgress {
    if (syncTotal.value == 0) return 0;
    final current = progress.value?.fraction ?? 0;
    return ((syncIndex.value - 1 + current) / syncTotal.value).clamp(0, 1);
  }

  bool _matches(GrievanceModel entry, QueueFilter value) => switch (value) {
    QueueFilter.all => true,
    QueueFilter.pending => entry.status == SyncStatus.pending,
    QueueFilter.failed => entry.status == SyncStatus.failed,
    QueueFilter.synced => entry.status == SyncStatus.synced,
  };

  List<QueueSection> get sections {
    final visible = _scoped.where((e) => _matches(e, filter.value)).toList();
    if (visible.isEmpty) return const [];
    if (!isOnline && filter.value == QueueFilter.pending) {
      return [QueueSection('Waiting for network · ${visible.length}', visible)];
    }

    final groups = <DateTime, List<GrievanceModel>>{};
    for (final entry in visible) {
      final at = entry.createdAt;
      groups
          .putIfAbsent(DateTime(at.year, at.month, at.day), () => [])
          .add(entry);
    }
    return [
      for (final group in groups.entries)
        QueueSection(_sectionTitle(group.key, group.value), group.value),
    ];
  }

  String _sectionTitle(DateTime day, List<GrievanceModel> items) {
    final label = Formatters.dayLabel(day);
    final pending = items.where((e) => e.status == SyncStatus.pending).length;
    final failed = items.where((e) => e.status == SyncStatus.failed).length;
    final parts = [
      if (pending > 0) '$pending pending',
      if (failed > 0) '$failed failed',
    ];
    return parts.isEmpty ? label : '$label · ${parts.join(', ')}';
  }

  String constituencyOf(GrievanceModel entry) =>
      clients.firstWhereOrNull((c) => c.id == entry.clientId)?.constituency ??
      entry.clientName;

  @override
  void onInit() {
    super.onInit();
    _workers.addAll([
      ever(_connectivity.isOnline, (online) {
        if (online) _autoSync();
      }),
      ever(_home.pendingSync, (_) => load().then((_) => _autoSync())),
    ]);
    load().then((_) => _autoSync());
  }

  Future<void> load() async {
    try {
      entries.assignAll(await _repository.all());
    } catch (_) {
      Snackbars.error('Could not read saved entries from this device.');
    } finally {
      isLoading.value = false;
    }
  }

  void setFilter(QueueFilter value) => filter.value = value;

  void setClientFilter(String? clientId) {
    clientFilter.value = clientId;
    Get.back();
  }

  void toggleAutoSync(bool value) {
    autoSync.value = value;
    if (value) _autoSync();
  }

  void _autoSync() {
    if (!autoSync.value || !isOnline || isSyncing.value) return;
    if (entries.any((e) => e.status == SyncStatus.pending)) {
      syncNow(includeFailed: false, quiet: true);
    }
  }

  Future<void> retry(GrievanceModel entry) => syncNow(onlyId: entry.localId);

  void cancelSync() => _cancelToken?.cancel();

  Future<void> syncNow({
    bool includeFailed = true,
    bool quiet = false,
    String? onlyId,
  }) async {
    if (isSyncing.value) return;
    if (!isOnline) {
      Snackbars.error('You are offline. Entries will sync when you reconnect.');
      return;
    }

    final queue = entries.where((e) {
      if (onlyId != null) return e.localId == onlyId;
      return e.status == SyncStatus.pending ||
          (includeFailed && e.status == SyncStatus.failed);
    }).toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (queue.isEmpty) return;

    final token = CancelToken();
    _cancelToken = token;
    isSyncing.value = true;
    syncTotal.value = queue.length;
    var synced = 0;
    var failed = 0;
    var stoppedOffline = false;

    try {
      for (var i = 0; i < queue.length; i++) {
        if (token.isCancelled) break;
        final entry = queue[i];
        syncIndex.value = i + 1;
        syncingId.value = entry.localId;
        progress.value = null;
        try {
          await _api.upload(
            entry,
            cancelToken: token,
            onProgress: (value) => progress.value = value,
          );
          await _repository.markSynced(entry.localId, DateTime.now());
          synced++;
        } on DuplicateEntryException catch (e) {
          await _repository.markSynced(entry.localId, DateTime.now());
          Snackbars.info('${e.localId} was already synced.');
        } on SyncException catch (e) {
          if (e.isOffline) {
            stoppedOffline = true;
            break;
          }
          await _repository.markFailed(entry.localId, e.message);
          failed++;
        } on DioException catch (e) {
          if (CancelToken.isCancel(e)) break;
          await _repository.markFailed(entry.localId, 'connection problem');
          failed++;
        }
        await load();
      }
    } finally {
      _cancelToken = null;
      isSyncing.value = false;
      syncingId.value = null;
      progress.value = null;
      syncIndex.value = 0;
      syncTotal.value = 0;
      await load();
      _home.refreshPendingCount();
    }

    if (token.isCancelled) {
      Snackbars.info('Sync cancelled. Remaining entries stay queued.');
    } else if (stoppedOffline) {
      Snackbars.error('Connection lost. Remaining entries stay queued.');
    } else if (failed > 0) {
      Snackbars.error(
        '$failed ${failed == 1 ? 'entry' : 'entries'} failed. Tap one to retry.',
      );
    } else if (!quiet && synced > 0) {
      Snackbars.success(
        '$synced ${synced == 1 ? 'entry' : 'entries'} synced.',
      );
    }
  }

  @override
  void onClose() {
    _cancelToken?.cancel();
    for (final worker in _workers) {
      worker.dispose();
    }
    super.onClose();
  }
}
