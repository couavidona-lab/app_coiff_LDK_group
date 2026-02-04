import 'package:cloud_firestore/cloud_firestore.dart';

class UserDTO {
  final String id;
  final String email;
  final String fullName;
  final String role; // Doit être 'client' ou 'pro' dans Firestore
  final String? phoneNumber; // Optionnel pour le client, utile pour la Pro
  final DateTime createdAt;

  UserDTO({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.phoneNumber,
    required this.createdAt,
  });

  // 1. DU JSON VERS LE CODE (Lecture)
  // On utilise factory pour créer une instance de UserDTO à partir de Firestore
  factory UserDTO.fromFirestore(DocumentSnapshot doc) {
    // On extrait les données du document
    final data = doc.data() as Map<String, dynamic>;

    return UserDTO(
      id: doc.id, // L'ID n'est pas dans les champs, c'est l'ID du document lui-même
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      role: data['role'] ?? 'client',
      phoneNumber: data['phoneNumber'], // Peut être null
      // On convertit le Timestamp Firebase en DateTime Dart
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // 2. DU CODE VERS LE JSON (Écriture)
  // Utile pour la création de compte ou la mise à jour du profil
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'fullName': fullName,
      'role': role,
      'phoneNumber': phoneNumber,
      // On reconvertit en Timestamp avant d'envoyer à Firebase
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}