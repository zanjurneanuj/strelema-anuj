import 'package:get/get.dart';

import '../controllers/all_wards_controller.dart';

class AllWardsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AllWardsController(Get.find()));
  }
}
