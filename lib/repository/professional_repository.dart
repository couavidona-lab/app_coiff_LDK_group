
import '../models/professional_model.dart';

abstract class ProfessionalRepository {
  Future<List<ProfessionalModel>> fetchAllProfessionals();
  // On ajoute la signature pour l'ajout
  Future<void> addProfessional(ProfessionalModel professional);
}