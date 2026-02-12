import 'package:app_coif/models/user_model.dart';
import 'package:app_coif/repository/user_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; 

class FirestoreUserRepository implements UserRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance; 

  @override
  Future<void> signUp(String email, String password, String nomComplet) async {
    try {
      // 1. CRÉATION DU COMPTE dans l'onglet "Authentication"
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Si ça réussit, on crée le profil dans "Firestore Database"
      if (credential.user != null) {
        UserModel newUser = UserModel(
          uid: credential.user!.uid,
          email: email,
          nomComplet: nomComplet,
          isPro: false, // Client par défaut
        );
        
        await createUser(newUser);
      }
    } catch (e) {
      print("Erreur d'inscription Firebase: $e");
      rethrow;
    }
  }

  @override
  Future<UserModel?> getUserById(String uid) async {
    try {
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        // Adaptation directe pour simplifier
        final data = doc.data() as Map<String, dynamic>;
        return UserModel(
          uid: doc.id,
          email: data['email'] ?? '',
          nomComplet: data['fullName'] ?? '',
          isPro: data['role'] == 'pro',
        );
      }
    } catch (e) {
      print("Erreur récupération utilisateur: $e");
    }
    return null;
  }

  @override
  Future<void> createUser(UserModel user) async {
    try {
      final userData = {
        'email': user.email,
        'fullName': user.nomComplet,
        'role': user.isPro ? 'pro' : 'client',
        'createdAt': FieldValue.serverTimestamp(),
      };
      // On utilise l'UID généré par l'Authentication
      await _db.collection('users').doc(user.uid).set(userData);
    } catch (e) {
      print("Erreur Firestore: $e");
      rethrow;
    }
  }

  @override
  Future<void> updateUser(UserModel user) async {
    try {
      await _db.collection('users').doc(user.uid).update({
        'fullName': user.nomComplet,
      });
    } catch (e) {
      print("Erreur mise à jour: $e");
    }
  }
}