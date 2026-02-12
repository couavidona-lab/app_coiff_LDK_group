import 'package:cloud_firestore/cloud_firestore.dart';

class ProfessionalDto {
  final String? id;
  final String? nom;
  final String? specialite;
  final List<String>? images;
  final dynamic note;
  final List<dynamic>? services;
  final int? maxClientsPerDay;
  final Map<String, dynamic>? horaires;
  final List<String>? joursFermes;
  final String? address; 
  
  //  Le numéro de téléphone
  final String? phone; 

  ProfessionalDto({
    this.id, 
    this.nom, 
    this.specialite, 
    this.images, 
    this.note,
    this.services,
    this.maxClientsPerDay,
    this.horaires,
    this.joursFermes,
    this.address,
    this.phone, 
  });

  factory ProfessionalDto.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    
    return ProfessionalDto(
      id: doc.id,
      nom: data?['Nom'] ?? data?['nom'], 
      specialite: data?['spécialité'] ?? data?['specialite'],
      images: data?['Image'] != null ? List<String>.from(data?['Image']) : [],
      note: data?['note'] ?? data?['Note'] ?? 0.0,
      services: data?['services'] != null ? List<dynamic>.from(data?['services']) : [],
      maxClientsPerDay: data?['max_clients_per_day'] ?? 0,
      horaires: data?['horaires'] != null ? Map<String, dynamic>.from(data?['horaires']) : {},
      joursFermes: data?['jours_fermes'] != null ? List<String>.from(data?['jours_fermes']) : [],
      address: data?['address'], 
      
      // Récupération du champ 'phone' depuis Firestore
      phone: data?['phone'], 
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'Nom': nom,
      'spécialité': specialite,
      'Image': images,
      'Note': note,
      'services': services,
      'max_clients_per_day': maxClientsPerDay,
      'horaires': horaires,
      'jours_fermes': joursFermes,
      'address': address,
      //  Pour sauvegarder le téléphone
      'phone': phone, 
    };
  }
}