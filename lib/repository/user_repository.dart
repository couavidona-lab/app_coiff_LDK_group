

import 'package:app_coif/models/user_model.dart';

abstract class UserRepository {
  
  // Récupérer les infos d'un utilisateur
  Future<UserModel?> getUserById(String uid);

  // Enregistrer un nouvel utilisateur (Client ou Pro)
  Future<void> createUser(UserModel user);

  // Mettre à jour le profil
  Future<void> updateUser(UserModel user);
}