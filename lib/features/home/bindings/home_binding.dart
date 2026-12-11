import 'package:get/get.dart';

import '../../../core/services/connectivity_service.dart';
import '../../auth/repositories/auth_repository.dart';
import '../../new_entry/controllers/new_entry_controller.dart';
import '../../new_entry/repositories/grievance_repository.dart';
import '../../new_entry/services/photo_service.dart';
import '../../sync_queue/controllers/sync_queue_controller.dart';
import '../../sync_queue/services/grievance_api.dart';
import '../controllers/home_controller.dart';
import '../repositories/dashboard_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DashboardRepository(Get.find()));
    Get.lazyPut(() => GrievanceRepository(Get.find()));
    Get.lazyPut(() => ConnectivityService());
    Get.lazyPut(() => PhotoService());
    Get.lazyPut(() => GrievanceApi(Get.find<AuthRepository>().idToken));
    Get.lazyPut(
      () => HomeController(Get.find(), Get.find(), Get.find(), Get.find()),
    );
    Get.lazyPut(
      () => NewEntryController(Get.find(), Get.find(), Get.find(), Get.find()),
    );
    Get.put(
      SyncQueueController(Get.find(), Get.find(), Get.find(), Get.find()),
    );
  }
}
