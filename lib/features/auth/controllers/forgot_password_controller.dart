import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/utils/snackbars.dart';
import '../repositories/auth_repository.dart';

class ForgotPasswordController extends GetxController {
  ForgotPasswordController(this._authRepository);

  final AuthRepository _authRepository;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isEmailSent = false.obs;

  Future<void> sendResetLink() async {
    if (isLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await _authRepository.sendPasswordReset(emailController.text.trim());
      isEmailSent.value = true;
    } on AuthException catch (e) {
      Snackbars.error(e.message);
    } catch (_) {
      Snackbars.error('Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  void backToLogin() => Get.back();

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
