import 'package:flutter/material.dart';
import 'package:app_coif/models/professional_model.dart';
import 'package:app_coif/repository/professional_repository.dart';

class ProfessionalViewModel extends ChangeNotifier {
  final ProfessionalRepository _repository;

  ProfessionalViewModel(this._repository);

  List<ProfessionalModel> _professionals = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ProfessionalModel> get professionals => _professionals;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); 

    try {
      _professionals = await _repository.fetchAllProfessionals();
      debugPrint("Chargés : ${_professionals.length} professionnels"); 
    } catch (e) {
      _errorMessage = "Erreur de connexion : $e";
      debugPrint(_errorMessage);
    } finally {
      _isLoading = false;
      notifyListeners(); 
    }
  }

  Future<void> addProfessional(ProfessionalModel pro) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _repository.addProfessional(pro);
      await fetchAll(); 
    } catch (e) {
      
      _errorMessage = "Impossible d'ajouter ${pro.nom}";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}