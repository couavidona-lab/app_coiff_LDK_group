import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthRepository {
  Future<User?> registerWithEmail(String email, String password);
  User? get currentUser;
}