import 'package:app_coif/models/user_model.dart';

abstract class UserRepository {
  Future<UserModel?> getUserById(String uid);
  Future<void> createUser(UserModel user);
  Future<void> updateUser(UserModel user);

  
  Future<void> signUp(String email, String password, String nomComplet);
}