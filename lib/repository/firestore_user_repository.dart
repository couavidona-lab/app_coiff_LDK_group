
import 'package:app_coif/dto/user_dto.dart';
import 'package:app_coif/models/user_model.dart';
import 'package:app_coif/repository/user_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreUserRepository implements UserRepository {
  // Instance de Firestore pour interagir avec la base
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  @override
  Future<UserModel?> getUserById(String uid) async {
    try {
      // 1. On va chercher le document dans la collection "users"
      DocumentSnapshot doc = await _db.collection('users').doc(uid).get();

      // 2. Si le document existe, on le transforme
      if (doc.exists) {
        // Firestore -> DTO
        UserDTO dto = UserDTO.fromFirestore(doc);
        // DTO -> Model
        return UserModel.fromDTO(dto);
      }
    } catch (e) {
      print("Erreur lors de la récupération de l'utilisateur: $e");
    }
    return null; // Retourne null si l'utilisateur n'existe pas ou s'il y a une erreur
  }

  @override
  Future<void> createUser(UserModel user) async {
    try {
      // 1. On prépare les données via le DTO pour l'écriture
      // Note: On recrée un DTO à partir du Model pour utiliser sa méthode toFirestore
      final userData = {
        'email': user.email,
        'fullName': user.nomComplet,
        'role': user.isPro ? 'pro' : 'client',
        'createdAt': FieldValue.serverTimestamp(), // Utilise l'heure du serveur
      };

      // 2. On enregistre dans Firestore avec l'UID de l'utilisateur
      await _db.collection('users').doc(user.uid).set(userData);
    } catch (e) {
      print("Erreur lors de la création de l'utilisateur: $e");
      rethrow; // On renvoie l'erreur pour que le ViewModel puisse la gérer
    }
  }

  @override
  Future<void> updateUser(UserModel user) async {
    try {
      await _db.collection('users').doc(user.uid).update({
        'fullName': user.nomComplet,
        'phoneNumber': user.telephone,
      });
    } catch (e) {
      print("Erreur lors de la mise à jour: $e");
    }
  }
}