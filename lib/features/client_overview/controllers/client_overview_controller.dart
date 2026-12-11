import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/models/client_model.dart';
import '../../home/models/ward_model.dart';

class ClientOverviewController extends GetxController {
  ClientOverviewController(this._homeController);

  final HomeController _homeController;

  late final String clientId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? const {};
    clientId = args['clientId'] as String? ?? '';
  }

  ClientModel? get client =>
      _homeController.clients.firstWhereOrNull((c) => c.id == clientId);

  List<WardModel> get wardsByOutreach {
    final wards = [...?client?.wards];
    wards.sort((a, b) => a.outreach.compareTo(b.outreach));
    return wards;
  }

  void openAllWards() {
    Get.toNamed(AppRoutes.allWards, arguments: {'clientId': clientId});
  }

  void openWard(WardModel ward) {
    Get.toNamed(
      AppRoutes.wardReport,
      arguments: {'clientId': clientId, 'wardId': ward.id},
    );
  }
}
