import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/snackbars.dart';
import '../../auth/models/user_model.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../new_entry/repositories/grievance_repository.dart';
import '../models/client_model.dart';
import '../models/ward_model.dart';
import '../models/ward_query.dart';
import '../repositories/dashboard_repository.dart';

class HomeController extends GetxController {
  HomeController(
    this._authRepository,
    this._dashboardRepository,
    this._grievanceRepository,
    this._connectivity,
  );

  final AuthRepository _authRepository;
  final DashboardRepository _dashboardRepository;
  final GrievanceRepository _grievanceRepository;
  final ConnectivityService _connectivity;

  static const int collapsedWardCount = 6;

  final Rxn<UserModel> user = Rxn<UserModel>();
  final RxBool isLoggingOut = false.obs;

  final RxList<ClientModel> clients = <ClientModel>[].obs;
  final RxString selectedClientId = ''.obs;
  final RxBool isLoading = true.obs;
  final RxBool isLive = false.obs;
  final RxBool isBundled = false.obs;
  final Rxn<DateTime> updatedAt = Rxn<DateTime>();
  final RxnString errorMessage = RxnString();

  final Rx<MetricPeriod> period = MetricPeriod.month.obs;
  final wardSearchController = TextEditingController();
  final RxString wardQuery = ''.obs;
  final Rx<WardFilter> wardFilter = WardFilter.all.obs;
  final Rx<WardSort> wardSort = WardSort.pending.obs;
  final RxInt tabIndex = 0.obs;
  final RxInt section = 0.obs;
  final RxInt pendingSync = 0.obs;

  final RxString clientQuery = ''.obs;
  final RxString pendingClientId = ''.obs;

  StreamSubscription<DashboardSnapshot>? _subscription;
  Worker? _onlineWorker;

  bool get isOnline => _connectivity.isOnline.value;

  ClientModel? get selectedClient {
    if (clients.isEmpty) return null;
    return clients.firstWhereOrNull((c) => c.id == selectedClientId.value) ??
        clients.first;
  }

  int get selectedIndex {
    final client = selectedClient;
    return client == null ? 0 : clients.indexOf(client);
  }

  List<WardModel> get filteredWards {
    final client = selectedClient;
    if (client == null) return const [];
    return applyWardQuery(
      client.wards,
      query: wardQuery.value,
      filter: wardFilter.value,
      sort: wardSort.value,
    );
  }

  List<WardModel> get visibleWards =>
      filteredWards.take(collapsedWardCount).toList();

  List<ClientModel> get searchedClients {
    final query = clientQuery.value.trim().toLowerCase();
    if (query.isEmpty) return clients;
    return clients
        .where(
          (c) =>
              c.name.toLowerCase().contains(query) ||
              c.constituency.toLowerCase().contains(query) ||
              c.region.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    _loadUser();
    _listen();
    _onlineWorker = ever<bool>(_connectivity.isOnline, (online) {
      if (online && !isLive.value) _listen();
    });
    refreshPendingCount();
  }

  Future<void> refreshPendingCount() async {
    pendingSync.value = await _grievanceRepository.unsyncedCount();
  }

  Future<void> _loadUser() async {
    user.value = await _authRepository.getCurrentUser();
  }

  void _listen() {
    _subscription?.cancel();
    _subscription = _dashboardRepository.watchClients().listen(
      (snapshot) {
        clients.assignAll(snapshot.clients);
        isLive.value = snapshot.isLive;
        isBundled.value = snapshot.fromBundle;
        updatedAt.value = snapshot.updatedAt;
        errorMessage.value = snapshot.error;
        if (selectedClientId.value.isEmpty && snapshot.clients.isNotEmpty) {
          selectedClientId.value = snapshot.clients.first.id;
        }
        isLoading.value = false;
      },
      onError: (Object e) {
        errorMessage.value = e is DashboardException
            ? e.message
            : 'Something went wrong while loading the dashboard.';
        isLoading.value = false;
      },
    );
  }

  void retry() {
    errorMessage.value = null;
    isLoading.value = true;
    _listen();
  }

  Future<void> refreshData() async {
    if (!isOnline) {
      Snackbars.error('You are offline. Showing saved data.');
      return;
    }
    if (!isLive.value) _listen();
    try {
      await _dashboardRepository.refresh();
    } catch (_) {
      Snackbars.error('Could not reach the server. Showing cached data.');
    }
  }

  void _selectClient(String id) {
    if (selectedClientId.value == id) return;
    selectedClientId.value = id;
    wardSearchController.clear();
    wardQuery.value = '';
    wardFilter.value = WardFilter.all;
  }

  void openClientSwitcher() {
    pendingClientId.value = selectedClient?.id ?? '';
    clientQuery.value = '';
  }

  void confirmClientSwitch() {
    if (pendingClientId.value.isNotEmpty) _selectClient(pendingClientId.value);
    Get.back();
  }

  void setPeriod(MetricPeriod value) => period.value = value;

  void setWardFilter(WardFilter value) => wardFilter.value = value;

  void setWardSort(WardSort value) => wardSort.value = value;

  void openClientOverview() {
    final client = selectedClient;
    if (client == null) return;
    Get.toNamed(AppRoutes.clientOverview, arguments: {'clientId': client.id});
  }

  void openGrievances() {
    final client = selectedClient;
    if (client == null) return;
    Get.toNamed(AppRoutes.grievances, arguments: {'clientId': client.id});
  }

  void openAllWards() {
    final client = selectedClient;
    if (client == null) return;
    Get.toNamed(AppRoutes.allWards, arguments: {'clientId': client.id});
  }

  void openWard(WardModel ward) {
    final client = selectedClient;
    if (client == null) return;
    Get.toNamed(
      AppRoutes.wardReport,
      arguments: {'clientId': client.id, 'wardId': ward.id},
    );
  }

  String get updatedLabel {
    final value = updatedAt.value;
    return value == null ? '' : 'Updated ${Formatters.time(value)}';
  }

  void onTabSelected(int index) => tabIndex.value = index;

  void selectSection(int index) => section.value = index;

  Future<void> openWebsite() async {
    final opened = await launchUrl(
      Uri.parse(AppStrings.website),
      mode: LaunchMode.externalApplication,
    );
    if (!opened) Snackbars.error('Could not open ${AppStrings.websiteLabel}.');
  }

  void signIn() => Get.offAllNamed(AppRoutes.login);

  Future<void> logout() async {
    if (isLoggingOut.value) return;
    isLoggingOut.value = true;
    try {
      await _authRepository.logout();
      Get.offAllNamed(AppRoutes.login);
    } catch (_) {
      Snackbars.error('Could not log out. Please try again.');
    } finally {
      isLoggingOut.value = false;
    }
  }

  @override
  void onClose() {
    _subscription?.cancel();
    _onlineWorker?.dispose();
    wardSearchController.dispose();
    super.onClose();
  }
}
