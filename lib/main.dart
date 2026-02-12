import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; 
import 'package:provider/provider.dart';           
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app_coif/app_state.dart';
import 'package:app_coif/utils/routeur.dart'; 
import 'package:app_coif/utils/theme_perso.dart';
import 'package:app_coif/view_models/user_view_model.dart';
import 'package:app_coif/view_models/professional_view_model.dart';
import 'package:app_coif/repository/firestore_user_repository.dart';
import 'package:app_coif/repository/firestore_professional_repository.dart';

void main() async {
  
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


        ChangeNotifierProvider(
          create: (_) => ProfessionalViewModel(
            FirestoreProfessionalRepository(), 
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
    final state = context.watch<AppState>();
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BeautyConnect',

  
      initialRoute: Routeur.routeInitiale, 
      onGenerateRoute: Routeur.generateRoute, 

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
      themeMode: state.themeChoisi,
    );
  }
}