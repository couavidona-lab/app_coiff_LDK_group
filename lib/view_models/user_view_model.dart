import 'package:app_coif/models/user_model.dart';
import 'package:app_coif/repository/user_repository.dart';
import 'package:flutter/foundation.dart';

class UserViewModel extends ChangeNotifier {
  final UserRepository _userRepository;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage; 

  // Constructeur
  UserViewModel({required UserRepository userRepository}) : _userRepository = userRepository;

  // --- GETTERS ---
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // --- LOGIQUE D'INSCRIPTION ---
  // On appelle simplement la méthode du repository que nous avons créée ensemble
  Future<void> register({
    required String email,
    required String password,
    required String nomComplet,
  }) async {
    _setLoading(true);
    _errorMessage = null; 
    
    try {
      // APPEL AU REPOSITORY (C'est lui qui gère FirebaseAuth et Firestore maintenant)
      await _userRepository.signUp(email, password, nomComplet);
      
      // On peut tenter de récupérer l'utilisateur si besoin ou laisser la navigation faire
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      print("Erreur lors de l'inscription : $e");
      rethrow; 
    } finally {
      _setLoading(false);
    }
  }

  // --- LOGIQUE DE CONNEXION ---
  Future<void> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
 
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // --- LOGIQUE DE DÉCONNEXION ---
  Future<void> logout() async {

    _currentUser = null;
    notifyListeners();
  }

  // --- OUTILS INTERNES ---
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners(); 
  }
}