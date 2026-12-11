import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/models/client_model.dart';
import '../../home/models/ward_model.dart';
import '../../home/models/ward_query.dart';

class AllWardsController extends GetxController {
  AllWardsController(this._homeController);

  final HomeController _homeController;

  late final String clientId;

  final searchController = TextEditingController();
  final RxString query = ''.obs;
  final Rx<WardFilter> filter = WardFilter.all.obs;
  final Rx<WardSort> sort = WardSort.pending.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? const {};
    clientId = args['clientId'] as String? ?? '';
  }

  ClientModel? get client =>
      _homeController.clients.firstWhereOrNull((c) => c.id == clientId);

  List<WardModel> get wards {
    final c = client;
    if (c == null) return const [];
    return applyWardQuery(
      c.wards,
      query: query.value,
      filter: filter.value,
      sort: sort.value,
    );
  }

  void setFilter(WardFilter value) => filter.value = value;

  void setSort(WardSort value) => sort.value = value;

  void openWard(WardModel ward) {
    Get.toNamed(
      AppRoutes.wardReport,
      arguments: {'clientId': clientId, 'wardId': ward.id},
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
