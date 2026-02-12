import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentDto {
  final String id;
  final String clientId;
  final String professionalId;
  final String professionalName; 
  final Timestamp date;
  final String time;
  final double price; 

  AppointmentDto({
    required this.id, 
    required this.clientId, 
    required this.professionalId, 
    required this.professionalName, 
    required this.date, 
    required this.time,
    required this.price, 
  });

  // Conversion depuis Firestore
  factory AppointmentDto.fromFirestore(Map<String, dynamic> json, String id) {
    return AppointmentDto(
      id: id,
      clientId: json['clientId'] ?? '',
      professionalId: json['professionalId'] ?? '',
      professionalName: json['professionalName'] ?? 'Inconnu', 
      date: json['date'] as Timestamp,
      time: json['time'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0, 
    );
  }

  // Conversion vers Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'clientId': clientId,
      'professionalId': professionalId,
      'professionalName': professionalName, 
      'date': date,
      'time': time,
      'price': price, 
    };
  }
}