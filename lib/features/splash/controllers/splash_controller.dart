import 'package:flutter/animation.dart';
import 'package:get/get.dart';

import '../../../core/routes/app_routes.dart';
import '../../auth/repositories/auth_repository.dart';

class SplashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  SplashController(this._authRepository);

  final AuthRepository _authRepository;

  late final AnimationController animationController;
  late final Animation<double> fadeAnimation;
  late final Animation<double> scaleAnimation;

  final RxBool isLoading = true.obs;

  static const Duration _splashDuration = Duration(seconds: 3);

  @override
  void onInit() {
    super.onInit();
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    fadeAnimation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeIn,
    );
    scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeOutBack),
    );
  }

  @override
  void onReady() {
    super.onReady();
    animationController.forward();
    _decideNextScreen();
  }

  Future<void> _decideNextScreen() async {
    final sessionCheck = _authRepository
        .getCurrentUser()
        .then((user) => user != null)
        .catchError((_) => false);

    await Future.delayed(_splashDuration);
    final isLoggedIn = await sessionCheck;

    if (isClosed) return;
    isLoading.value = false;
    Get.offAllNamed(isLoggedIn ? AppRoutes.home : AppRoutes.login);
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }
}
