import 'package:get/get.dart';

import '../../features/all_wards/bindings/all_wards_binding.dart';
import '../../features/all_wards/views/all_wards_view.dart';
import '../../features/auth/bindings/forgot_password_binding.dart';
import '../../features/auth/bindings/login_binding.dart';
import '../../features/auth/bindings/signup_binding.dart';
import '../../features/auth/views/forgot_password_view.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/signup_view.dart';
import '../../features/client_overview/bindings/client_overview_binding.dart';
import '../../features/client_overview/views/client_overview_view.dart';
import '../../features/grievances/bindings/grievance_details_binding.dart';
import '../../features/grievances/views/grievance_details_view.dart';
import '../../features/home/bindings/home_binding.dart';
import '../../features/home/views/home_view.dart';
import '../../features/splash/bindings/splash_binding.dart';
import '../../features/splash/views/splash_view.dart';
import '../../features/ward_report/bindings/ward_report_binding.dart';
import '../../features/ward_report/views/ward_report_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.splash;

  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupView(),
      binding: SignupBinding(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.wardReport,
      page: () => const WardReportView(),
      binding: WardReportBinding(),
    ),
    GetPage(
      name: AppRoutes.allWards,
      page: () => const AllWardsView(),
      binding: AllWardsBinding(),
    ),
    GetPage(
      name: AppRoutes.grievances,
      page: () => const GrievanceDetailsView(),
      binding: GrievanceDetailsBinding(),
    ),
    GetPage(
      name: AppRoutes.clientOverview,
      page: () => const ClientOverviewView(),
      binding: ClientOverviewBinding(),
    ),
  ];
}
