import 'package:get/get.dart';

import '../controllers/ward_report_controller.dart';

class WardReportBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WardReportController(Get.find()));
  }
}
