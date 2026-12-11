import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/models/client_model.dart';
import '../../home/models/ward_model.dart';
import '../../new_entry/models/grievance_model.dart';
import '../../new_entry/repositories/grievance_repository.dart';

enum GrievanceWardFilter { all, overdue, highPending }

class CategoryShare {
  const CategoryShare(this.name, this.count, this.percent);

  final String name;
  final int count;
  final int percent;
}

class GrievanceDetailsController extends GetxController {
  GrievanceDetailsController(this._homeController, this._repository);

  final HomeController _homeController;
  final GrievanceRepository _repository;

  static const int collapsedEntryCount = 5;

  late final String clientId;

  final Rx<GrievanceWardFilter> filter = GrievanceWardFilter.all.obs;
  final RxList<GrievanceModel> savedEntries = <GrievanceModel>[].obs;
  final RxBool isLoadingEntries = true.obs;
  final RxBool showAllEntries = false.obs;

  Worker? _syncWorker;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? const {};
    clientId = args['clientId'] as String? ?? '';
    _syncWorker = ever(_homeController.pendingSync, (_) => loadEntries());
    loadEntries();
  }

  Future<void> loadEntries() async {
    try {
      savedEntries.assignAll(await _repository.forClient(clientId));
    } finally {
      isLoadingEntries.value = false;
    }
  }

  List<GrievanceModel> get visibleEntries => showAllEntries.value
      ? savedEntries
      : savedEntries.take(collapsedEntryCount).toList();

  void toggleShowAllEntries() => showAllEntries.toggle();

  String constituencyOf(GrievanceModel entry) => client?.constituency ?? '';

  ClientModel? get client =>
      _homeController.clients.firstWhereOrNull((c) => c.id == clientId);

  List<CategoryShare> get categories {
    final c = client;
    if (c == null) return const [];
    final counts = <String, double>{};
    for (final ward in c.wards) {
      for (final category in ward.categories) {
        counts[category.name] =
            (counts[category.name] ?? 0) +
            ward.grievanceTotal * category.percent / 100;
      }
    }
    final total = counts.values.fold<double>(0, (sum, v) => sum + v);
    if (total == 0) return const [];
    final shares =
        counts.entries
            .map(
              (e) => CategoryShare(
                e.key,
                e.value.round(),
                (e.value * 100 / total).round(),
              ),
            )
            .toList()
          ..sort((a, b) => b.count.compareTo(a.count));
    return shares;
  }

  List<WardModel> get wards {
    final c = client;
    if (c == null) return const [];
    final list = c.wards.where((ward) {
      switch (filter.value) {
        case GrievanceWardFilter.all:
          return true;
        case GrievanceWardFilter.overdue:
          return ward.overdue > 0;
        case GrievanceWardFilter.highPending:
          return ward.pending >= 30;
      }
    }).toList()..sort((a, b) => b.pending.compareTo(a.pending));
    return list;
  }

  void setFilter(GrievanceWardFilter value) => filter.value = value;

  @override
  void onClose() {
    _syncWorker?.dispose();
    super.onClose();
  }

  void openWard(WardModel ward) {
    Get.toNamed(
      AppRoutes.wardReport,
      arguments: {'clientId': clientId, 'wardId': ward.id},
    );
  }
}
