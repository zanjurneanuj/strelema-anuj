import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../constants/app_colors.dart';

class Snackbars {
  Snackbars._();

  static void error(String message) => _show('Error', message, AppColors.error);

  static void success(String message) =>
      _show('Success', message, AppColors.success);

  static void info(String message) =>
      _show('Sync', message, AppColors.textDark);

  static void _show(String title, String message, Color color) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.snackbar(
      title,
      message,
      backgroundColor: color,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
    );
  }
}
