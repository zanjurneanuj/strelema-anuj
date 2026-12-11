import 'package:get/get.dart';

import '../../features/auth/repositories/auth_repository.dart';
import '../database/app_database.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(AppDatabase.instance, permanent: true);
    Get.put(AuthRepository(Get.find()), permanent: true);
  }
}
