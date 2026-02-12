import 'package:app_coif/dto/professional_dto.dart';

class ProfessionalModel {
  final String id;
  final String nom;
  final String specialite;
  final List<String> images;
  final double note;
  final List<dynamic> services;
  
  // Nouveaux champs pour la gestion
  final int maxClientsPerDay;
  final Map<String, dynamic> horaires;
  final List<String> joursFermes;

  final String address;
  
  
  final String phone;

  ProfessionalModel({
    required this.id, 
    required this.nom, 
    required this.specialite, 
    required this.images,
    required this.note, 
    required this.services,
    required this.maxClientsPerDay,
    required this.horaires,
    required this.joursFermes,
    required this.address,
    required this.phone, 
  });

  factory ProfessionalModel.fromDTO(ProfessionalDto dto) {
    return ProfessionalModel(
      id: dto.id ?? '',
      nom: dto.nom ?? 'Styliste Inconnu',
      specialite: dto.specialite ?? 'Beauté',
      images: dto.images ?? [], 
      note: (dto.note is num) ? (dto.note as num).toDouble() : 0.0,
      services: dto.services ?? [],
      
      // Mapping des nouveaux champs
      maxClientsPerDay: dto.maxClientsPerDay ?? 0,
      horaires: dto.horaires ?? {'ouverture': '09:00', 'fermeture': '18:00'},
      joursFermes: dto.joursFermes ?? [],

      address: dto.address ?? 'Adresse non renseignée',
      
      // SÉCURITÉ : Valeur par défaut si le téléphone est vide dans Firestore
      phone: dto.phone ?? 'Non communiqué',
    );
  }
}