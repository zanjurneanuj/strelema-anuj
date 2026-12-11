import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/snackbars.dart';
import '../repositories/auth_repository.dart';

class SignupController extends GetxController {
  SignupController(this._authRepository);

  final AuthRepository _authRepository;

  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isGoogleLoading = false.obs;
  final RxBool isPasswordHidden = true.obs;
  final RxBool isConfirmPasswordHidden = true.obs;

  void togglePasswordVisibility() => isPasswordHidden.toggle();

  void toggleConfirmPasswordVisibility() => isConfirmPasswordHidden.toggle();

  Future<void> signup() async {
    if (isLoading.value || isGoogleLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await _authRepository.signup(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      Get.offAllNamed(AppRoutes.home);
    } on AuthException catch (e) {
      Snackbars.error(e.message);
    } catch (_) {
      Snackbars.error('Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> continueWithGoogle() async {
    if (isLoading.value || isGoogleLoading.value) return;

    isGoogleLoading.value = true;
    try {
      await _authRepository.signInWithGoogle();
      Get.offAllNamed(AppRoutes.home);
    } on AuthException catch (e) {
      Snackbars.error(e.message);
    } catch (_) {
      Snackbars.error('Google sign-in failed. Please try again.');
    } finally {
      isGoogleLoading.value = false;
    }
  }

  void goToLogin() => Get.back();

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}
