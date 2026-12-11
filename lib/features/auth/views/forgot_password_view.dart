import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/primary_button.dart';
import '../controllers/forgot_password_controller.dart';
import 'widgets/auth_header.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Obx(
            () => controller.isEmailSent.value
                ? _EmailSentSection(
                    email: controller.emailController.text.trim(),
                    onBackToLogin: controller.backToLogin,
                  )
                : _ResetForm(controller: controller),
          ),
        ),
      ),
    );
  }
}

class _ResetForm extends StatelessWidget {
  const _ResetForm({required this.controller});

  final ForgotPasswordController controller;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeader(
            title: 'Forgot password?',
            subtitle:
                "Enter the email linked to your account and we'll send you a reset link.",
            showLogo: false,
          ),
          const SizedBox(height: 28),
          AppTextField(
            controller: controller.emailController,
            label: 'Email',
            hint: 'you@example.com',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: Validators.email,
            onSubmitted: (_) => controller.sendResetLink(),
          ),
          const SizedBox(height: 28),
          Obx(
            () => PrimaryButton(
              label: 'Send reset link',
              isLoading: controller.isLoading.value,
              onPressed: controller.sendResetLink,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmailSentSection extends StatelessWidget {
  const _EmailSentSection({required this.email, required this.onBackToLogin});

  final String email;
  final VoidCallback onBackToLogin;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Container(
          height: 88,
          width: 88,
          decoration: BoxDecoration(
            color: AppColors.accent.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.mark_email_read_outlined,
            size: 42,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Check your email',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'We have sent a password reset link to\n$email',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
        ),
        const SizedBox(height: 32),
        PrimaryButton(label: 'Back to login', onPressed: onBackToLogin),
      ],
    );
  }
}
