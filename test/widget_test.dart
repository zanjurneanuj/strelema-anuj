import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:strelema/core/constants/app_strings.dart';
import 'package:strelema/core/routes/app_pages.dart';
import 'package:strelema/core/routes/app_routes.dart';
import 'package:strelema/core/theme/app_theme.dart';
import 'package:strelema/features/auth/models/user_model.dart';
import 'package:strelema/features/auth/repositories/auth_repository.dart';
import 'package:strelema/features/auth/views/login_view.dart';

import 'helpers/fake_auth_repository.dart';

Widget _buildApp(String initialRoute) {
  return GetMaterialApp(
    theme: AppTheme.light,
    initialRoute: initialRoute,
    getPages: [
      for (final page in AppPages.pages)
        if (page.name == AppRoutes.home)
          GetPage(name: AppRoutes.home, page: () => const _HomeStub())
        else
          page,
    ],
  );
}

class _HomeStub extends StatelessWidget {
  const _HomeStub();

  @override
  Widget build(BuildContext context) => const Scaffold();
}

void main() {
  tearDown(Get.reset);

  testWidgets('splash goes to login when nobody is signed in', (tester) async {
    Get.put<AuthRepository>(FakeAuthRepository());

    await tester.pumpWidget(_buildApp(AppRoutes.splash));
    await tester.pump();
    expect(find.text(AppStrings.title), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(LoginView), findsOneWidget);
  });

  testWidgets('splash goes to home when a user is saved', (tester) async {
    Get.put<AuthRepository>(
      FakeAuthRepository(
        currentUser: UserModel(
          id: '1',
          name: 'Anuj',
          email: 'anuj@strelema.com',
          createdAt: DateTime(2026),
        ),
      ),
    );

    await tester.pumpWidget(_buildApp(AppRoutes.splash));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(_HomeStub), findsOneWidget);
  });

  testWidgets('login shows errors and does not submit an empty form', (
    tester,
  ) async {
    final repository = FakeAuthRepository();
    Get.put<AuthRepository>(repository);

    await tester.pumpWidget(_buildApp(AppRoutes.login));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your password'), findsOneWidget);
    expect(repository.loginCalls, 0);
  });
}
