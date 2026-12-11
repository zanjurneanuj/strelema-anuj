import 'package:get/get.dart';

import '../controllers/grievance_details_controller.dart';

class GrievanceDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => GrievanceDetailsController(Get.find(), Get.find()));
  }
}
