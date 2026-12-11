import 'package:get/get.dart';

import '../../home/controllers/home_controller.dart';
import '../../home/models/client_model.dart';
import '../../home/models/ward_model.dart';

class WardReportController extends GetxController {
  WardReportController(this._homeController);

  final HomeController _homeController;

  late final String clientId;
  late final String wardId;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? const {};
    clientId = args['clientId'] as String? ?? '';
    wardId = args['wardId'] as String? ?? '';
  }

  ClientModel? get client =>
      _homeController.clients.firstWhereOrNull((c) => c.id == clientId);

  WardModel? get ward => client?.wards.firstWhereOrNull((w) => w.id == wardId);
}
