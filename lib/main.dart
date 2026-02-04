// ignore_for_file: dead_code

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; //
import 'package:provider/provider.dart';           //
import 'package:flutter_localizations/flutter_localizations.dart';

// --- VERIFIE CES CHEMINS ---
import 'package:app_coif/app_state.dart';
import 'package:app_coif/utils/routeur.dart'; 
import 'package:app_coif/utils/theme_perso.dart';
import 'package:app_coif/view_models/user_view_model.dart';
import 'package:app_coif/repository/firestore_user_repository.dart';

void main() async {
  // Initialisation indispensable pour Firebase
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  AppState appState = AppState();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => appState),
        ChangeNotifierProvider(
          create: (_) => UserViewModel(
            userRepository: FirestoreUserRepository(),
          ),
        ),
      ],
      child: const MonApplication(),
    ),
  );
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    // Écoute l'état pour le changement de thème
    final state = context.watch<AppState>();
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BeautyConnect',

      // Utilisation de ta classe Router
      initialRoute:Routeur.routeInitiale, 
      routes: Routeur.routes,
      onUnknownRoute: (settings) => Routeur.generateRoute(settings),
      // Ta configuration de localisation
      locale: const Locale('fr', 'FR'), 
      localizationsDelegates: const [
        GlobalWidgetsLocalizations.delegate, 
        GlobalMaterialLocalizations.delegate, 
        GlobalCupertinoLocalizations.delegate, 
      ],
      supportedLocales: const [Locale('fr', 'FR')],

      // Thème dynamique
      theme: ThemePerso.modeclair,
      darkTheme: ThemePerso.modesombre,
      
      
     themeMode: state.themeChoisi  //?? ThemeMode.system,
    );
  }
}