import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  ConnectivityService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  final RxBool isOnline = true.obs;
  final Rx<ConnectivityResult> network = ConnectivityResult.wifi.obs;

  String get networkLabel => switch (network.value) {
    ConnectivityResult.wifi => 'Wi-Fi',
    ConnectivityResult.mobile => 'Mobile data',
    ConnectivityResult.ethernet => 'Ethernet',
    ConnectivityResult.vpn => 'VPN',
    _ => 'Connected',
  };

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  void onInit() {
    super.onInit();
    _connectivity.checkConnectivity().then(_update);
    _subscription = _connectivity.onConnectivityChanged.listen(_update);
  }

  void _update(List<ConnectivityResult> results) {
    final active = results.where((r) => r != ConnectivityResult.none);
    network.value = active.firstOrNull ?? ConnectivityResult.none;
    isOnline.value = active.isNotEmpty;
  }

  @override
  void onClose() {
    _subscription?.cancel();
    super.onClose();
  }
}
