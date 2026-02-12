import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app_coif/dto/appointment_dto.dart'; 
import 'package:app_coif/models/appointment_model.dart'; // Importe le modèle unique
// Importe l'interface si elle est à part

class FirestoreAppointmentRepository {
  final CollectionReference _appointments = 
      FirebaseFirestore.instance.collection('appointments');
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> saveAppointment(AppointmentModel appointment) async {
    try {
      // 1. VÉRIFICATION DU QUOTA (Gestion 19h / Max clients)
      final profDoc = await _firestore.collection('professionals').doc(appointment.professionalId).get();
      final int maxClients = profDoc.data()?['max_clients_per_day'] ?? 999;

      // Compter les rendez-vous existants pour ce jour
      final startOfDay = DateTime(appointment.date.year, appointment.date.month, appointment.date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final existing = await _appointments
          .where('professionalId', isEqualTo: appointment.professionalId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      if (existing.docs.length >= maxClients) {
        throw Exception("Désolé, ce professionnel est déjà complet pour ce jour.");
      }

      // 2. PRÉPARATION DU DTO
      final dto = AppointmentDto(
        id: appointment.id,
        clientId: appointment.clientId,
        professionalId: appointment.professionalId,
        professionalName: appointment.professionalName, 
        date: Timestamp.fromDate(appointment.date), 
        time: appointment.time,
        price: appointment.price,
      );

      // 3. ENREGISTREMENT
      await _appointments.doc(dto.id).set(dto.toFirestore());
    } catch (e) {
      print("Erreur Firestore : $e");
      rethrow; 
    }
  }
}