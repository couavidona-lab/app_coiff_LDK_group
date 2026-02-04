

import 'package:app_coif/models/user_model.dart';
import 'package:app_coif/repository/user_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepository _userRepository;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserModel? _currentUser;
  bool _isLoading = false;

  // Constructeur : on demande le repository pour pouvoir discuter avec Firestore
  UserViewModel({required UserRepository userRepository}) : _userRepository = userRepository;

  // --- GETTERS ---
  // Permettent à l'interface (UI) de lire les infos sans les modifier directement
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  // --- LOGIQUE D'INSCRIPTION ---
  Future<void> register({
    required String email,
    required String password,
    required String nomComplet,
    required bool isPro,
  }) async {
    _setLoading(true);
    try {
      // 1. Création du compte dans Firebase Auth (Email/MDP)
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // 2. Préparation du modèle utilisateur
        UserModel newUser = UserModel(
          uid: credential.user!.uid,
          nomComplet: nomComplet,
          email: email,
          isPro: isPro,
        );

        // 3. Sauvegarde des données dans Firestore (via le repository)
        await _userRepository.createUser(newUser);
        _currentUser = newUser;
      }
    } catch (e) {
      print("Erreur lors de l'inscription : $e");
      rethrow; // Renvoie l'erreur à la vue pour l'afficher à l'utilisateur
    } finally {
      _setLoading(false);
    }
  }

  // --- LOGIQUE DE CONNEXION ---
  Future<void> login(String email, String password) async {
    _setLoading(true);
    try {
      // 1. Authentification Firebase
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // 2. Récupération du profil complet (rôle, nom, etc.) depuis Firestore
        _currentUser = await _userRepository.getUserById(credential.user!.uid);
      }
    } catch (e) {
      print("Erreur lors de la connexion : $e");
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // --- LOGIQUE DE DÉCONNEXION ---
  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  // --- OUTILS INTERNES ---
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); // Prévient Flutter qu'il faut rafraîchir l'écran (ex: afficher un loader)
  }
}