import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class PasswordVisibilityIcon extends StatelessWidget {
  const PasswordVisibilityIcon({
    super.key,
    required this.isHidden,
    required this.onTap,
  });

  final bool isHidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: Icon(
        isHidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.textGrey,
        size: 20,
      ),
    );
  }
}
