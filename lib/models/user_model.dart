
import 'package:app_coif/dto/user_dto.dart';

class UserModel {
  final String uid;
  final String nomComplet;
  final String email;
  final bool isPro; // On transforme le String 'role' en un booléen simple
  final String? telephone;

  UserModel({
    required this.uid,
    required this.nomComplet,
    required this.email,
    required this.isPro,
    this.telephone,
  });

  // LE PONT : Créer un UserModel à partir d'un UserDTO
  // C'est ici qu'on fait la "traduction" logique
  factory UserModel.fromDTO(UserDTO dto) {
    return UserModel(
      uid: dto.id,
      nomComplet: dto.fullName,
      email: dto.email,
      // Si le rôle est 'pro', isPro devient true
      isPro: dto.role == 'pro',
      telephone: dto.phoneNumber,
    );
  }

  // Petite méthode pratique pour l'UI
  String get initiales {
    if (nomComplet.isEmpty) return "??";
    List<String> names = nomComplet.split(" ");
    if (names.length > 1) {
      return "${names[0][0]}${names[1][0]}".toUpperCase();
    }
    return names[0][0].toUpperCase();
  }
}