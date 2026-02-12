import 'package:app_coif/views/auth/login_view.dart';
import 'package:app_coif/views/auth/register_view.dart';
import 'package:app_coif/views/client/home_view.dart';
// import 'package:app_coif/views/client/booking_view.dart'; // Import prêt pour plus tard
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
  
  // Routes Professionnels
  static const String proDashboard = '/pro-dashboard';
  static const String proPlanning = '/pro-planning';
  static const String proServices = '/pro-services';

  static final Map<String, WidgetBuilder> routes = {
    routeInitiale: (context) => const LoginView(),
    login: (context) => const LoginView(),
    register: (context) => const RegisterView(),
    homeClient: (context) => const HomeView(),
    proDashboard: (context) => const DashbordView(),
    proPlanning: (context) => const PlanningView(),
    proServices: (context) => const ServicesView(),
  };

  static Route<dynamic> generateRoute(RouteSettings settings) {
    final WidgetBuilder? builder = routes[settings.name];
    if (builder != null) {
      return MaterialPageRoute(
        builder: builder, 
        settings: settings,
      );
    }
    
    // Page d'erreur si une route n'est pas trouvée
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        body: Center(
          child: Text('Route non définie : ${settings.name}'),
        ),
      ),
    );
  }
}