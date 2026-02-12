


import 'package:app_coif/repository/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreAuthRepository implements AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  User? get currentUser => _auth.currentUser;

  @override
  Future<User?> registerWithEmail(String email, String password) async {
    UserCredential result = await _auth.createUserWithEmailAndPassword(
      email: email, password: password
    );
    return result.user; // Firebase crée l'UID ici
  }
}