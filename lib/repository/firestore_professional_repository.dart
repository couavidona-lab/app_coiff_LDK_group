import 'package:app_coif/dto/professional_dto.dart';
import 'package:app_coif/models/professional_model.dart';

import 'package:app_coif/repository/professional_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreProfessionalRepository implements ProfessionalRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<List<ProfessionalModel>> fetchAllProfessionals() async {
    try {
      final querySnapshot = await _firestore.collection('professionals').get();
      return querySnapshot.docs.map((doc) {
        final dto = ProfessionalDto.fromFirestore(doc);
        return ProfessionalModel.fromDTO(dto);
      }).toList();
    } catch (e) {
      print("Erreur Firestore Fetch: $e");
      throw Exception("Erreur lors de la récupération");
    }
  }

  @override
  Future<void> addProfessional(ProfessionalModel professional) async {
    try {
      // CORRECTION : Utilisation des noms de paramètres exacts du DTO
      final dto = ProfessionalDto(
        nom: professional.nom,          
        specialite: professional.specialite,
        images: professional.images,
        note: professional.note,
        services: professional.services, 
      );

      await _firestore.collection('professionals').add(dto.toFirestore());
      
    } catch (e) {
      print("Erreur Firestore Add: $e");
      throw Exception("Impossible d'ajouter le professionnel");
    }
  }
}