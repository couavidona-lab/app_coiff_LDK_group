//lib/models/appointment_model.dart

class AppointmentModel {
  final String id;
  final String clientId;
  final String professionalId;
  final String professionalName; 
  final DateTime date;
  final String time;
  final double price; 

  AppointmentModel({
    required this.id,
    required this.clientId,
    required this.professionalId,
    required this.professionalName,
    required this.date,
    required this.time,
    required this.price,
  });
}