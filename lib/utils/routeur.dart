import 'package:app_coif/views/auth/login_view.dart';
import 'package:app_coif/views/auth/register_view.dart';
import 'package:app_coif/views/client/booking_view.dart';
import 'package:app_coif/views/client/home_view.dart';
import 'package:app_coif/views/professional/dashbord_view.dart';
import 'package:app_coif/views/professional/planning_view.dart';
import 'package:app_coif/views/professional/services_view.dart';
import 'package:flutter/material.dart';


abstract class Routeur {
  static const String routeInitiale = '/'; 
  
  // Noms de routes pour naviguer
  static const String login = '/login';
  static const String register = '/register';
  static const String homeClient = '/home-client';
  static const String booking = '/booking'; // Pour la vue de réservation

  static final Map<String, WidgetBuilder> routes = {
    routeInitiale: (context) => const LoginView(),
    login: (context) => const LoginView(),
    register: (context) => const RegisterView(),
    homeClient: (context) => const HomeView(),
    booking: (context) => const BookingView(), // Correction ici aussi
    '/pro-dashboard': (context) => const DashbordView(),
    '/pro-planning': (context) => const PlanningView(),
    '/pro-services': (context) => const ServicesView(),
  };

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final WidgetBuilder? builder = routes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(builder: builder, settings: settings);
    }
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        body: Center(child: Text('Route non définie : ${settings.name}')),
      ),
    );
  }
}