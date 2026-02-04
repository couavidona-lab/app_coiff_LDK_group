import 'package:flutter/material.dart';

class BookingView extends StatelessWidget {
  const BookingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Réservations"),
        backgroundColor: Colors.blue,
      ),
      body: const Center(
        child: Text(
          "Bienvenue sur votre page de réservation !",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}