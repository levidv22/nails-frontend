import 'package:flutter/material.dart';
import 'package:nailuxe/presentation/page/auth/login_page.dart';
import 'package:nailuxe/presentation/page/auth/register_page.dart';
import 'package:nailuxe/presentation/page/disponibility/availability_checker_page.dart';
import 'package:nailuxe/presentation/page/general/home_page.dart';
import 'package:nailuxe/presentation/page/general/splash_screen.dart';
import 'package:nailuxe/presentation/page/reservation/create_reservation_page.dart';
import 'package:nailuxe/presentation/page/service/services_list_page.dart';

class AppRouter {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String services = '/services';
  static const String adminServices = '/admin-services';
  static const String createReservation = '/create-reservation';
  static const String myReservations = '/my-reservations';
  static const String adminReservations = '/admin-reservations';
  static const String weeklySchedules = '/weekly-schedules';
  static const String scheduleExceptions = '/schedule-exceptions';
  static const String availability = '/availability';
  static const String reviews = '/reviews';
  static const String createReview = '/create-review';
  static const String dashboard = '/dashboard';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());

      case register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      case availability:
        return MaterialPageRoute(
          builder: (_) => const AvailabilityCheckerPage(),
        );
      case services:
        return MaterialPageRoute(builder: (_) => const ServicesListPage());
      case createReservation:
        return MaterialPageRoute(builder: (_) => const CreateReservationPage());

      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text("Página no encontrada"))),
        );
    }
  }
}
