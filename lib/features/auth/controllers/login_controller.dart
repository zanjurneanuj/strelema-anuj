import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/snackbars.dart';
import '../repositories/auth_repository.dart';

class LoginController extends GetxController {
  LoginController(this._authRepository);

  final AuthRepository _authRepository;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final RxBool isLoading = false.obs;
  final RxBool isGoogleLoading = false.obs;
  final RxBool isPasswordHidden = true.obs;

  void togglePasswordVisibility() {
    isPasswordHidden.toggle();
  }

  Future<void> login() async {
    if (isLoading.value || isGoogleLoading.value) return;
    if (!(formKey.currentState?.validate() ?? false)) return;

    isLoading.value = true;
    try {
      await _authRepository.login(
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

  void skip() {
    if (isLoading.value || isGoogleLoading.value) return;
    Get.offAllNamed(AppRoutes.home);
  }

  void goToSignup() => Get.toNamed(AppRoutes.signup);

  void goToForgotPassword() => Get.toNamed(AppRoutes.forgotPassword);

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
