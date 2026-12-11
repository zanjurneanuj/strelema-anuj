import 'package:get/get.dart';

import '../controllers/client_overview_controller.dart';

class ClientOverviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ClientOverviewController(Get.find()));
  }
}
