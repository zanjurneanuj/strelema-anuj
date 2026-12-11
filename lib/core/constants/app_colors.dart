import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF6E1A2C);
  static const Color accent = Color(0xFFF2B705);
  static const Color secondary = Color(0xFFE07B1A);
  static const Color background = Color(0xFFFFFFFF);
  static const Color inputFill = Color(0xFFF9F6F7);
  static const Color border = Color(0xFFEBE2E4);
  static const Color error = Color(0xFFD93025);
  static const Color success = Color(0xFF1E8E3E);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textGrey = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFFA39A9C);
  static const Color surface = Color(0xFFF8F4F5);
  static const Color tile = Color(0xFFF7F1F2);
  static const Color header = Color(0xFF4A0D1D);
  static const Color headerEnd = Color(0xFF8A2438);
  static const Color headerDark = Color(0x40000000);
  static const Color headerChip = Color(0x26FFFFFF);
  static const Color headerMuted = Color(0xFFEBC3CC);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [header, headerEnd],
  );
  static const Color warning = Color(0xFFC2570C);
  static const Color warningLight = Color(0xFFFFF1E3);
  static const Color errorLight = Color(0xFFFDECEC);
  static const Color successLight = Color(0xFFE6F4EA);
  static const Color successSoft = Color(0xFFA8DDBA);
  static const Color neutral = Color(0xFFAAA0A3);
  static const Color selectedRow = Color(0xFFF7E6EA);
  static const Color track = Color(0xFFEFE6E8);
  static const Color primaryMuted = Color(0xFFB98A94);
  static const Color info = Color(0xFF1D5FD1);
  static const Color infoLight = Color(0xFFE8F0FE);
}
