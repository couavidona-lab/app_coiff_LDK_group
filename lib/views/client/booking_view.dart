import 'package:app_coif/models/professional_model.dart';
import 'package:app_coif/models/appointment_model.dart'; 
import 'package:app_coif/repository/firestore_appointment_repository.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

class BookingView extends StatefulWidget {
  final ProfessionalModel professional;
  final String serviceChosen; 
  final double priceChosen;   

  const BookingView({
    super.key, 
    required this.professional, 
    required this.serviceChosen, 
    required this.priceChosen
  });

  @override
  State<BookingView> createState() => _BookingViewState();
}

class _BookingViewState extends State<BookingView> {
  final _repository = FirestoreAppointmentRepository();
  bool _isLoading = false;
  final _uuid = const Uuid(); 

  DateTime _selectedDate = DateTime.now();
  String _selectedTime = ""; 

  List<String> _availableSlots = [];

  @override
  void initState() {
    super.initState();
    _generateTimeSlots();
  }

  //LOGIQUE DYNAMIQUE SÉCURISÉE 
  void _generateTimeSlots() {
    try {
      final ouvertureStr = (widget.professional.horaires['ouverture'] ?? "09:00").trim();
      final fermetureStr = (widget.professional.horaires['fermeture'] ?? "18:00").trim();
      
      int startHour = int.parse(ouvertureStr.split(":")[0]);
      int endHour = int.parse(fermetureStr.split(":")[0]);

      List<String> slots = [];
      
      for (int i = startHour; i < endHour; i++) {
        slots.add("${i.toString().padLeft(2, '0')}:00");
      }

      setState(() {
        _availableSlots = slots;
        if (_availableSlots.isNotEmpty) {
          _selectedTime = _availableSlots.first;
        }
      });
    } catch (e) {
      debugPrint("Erreur format heure: $e");
      setState(() {
        _availableSlots = ["09:00", "10:00", "11:00", "14:00", "15:00", "16:00"];
        _selectedTime = "09:00";
      });
    }
  }

  Future<void> _confirmBooking() async {
    final user = FirebaseAuth.instance.currentUser;
    
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Vous devez être connecté pour réserver"), backgroundColor: Colors.orange),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Création de l'appointment avec les VRAIES données passées au constructeur
      final newAppointment = AppointmentModel(
        id: _uuid.v4(), 
        clientId: user.uid,
        professionalId: widget.professional.id,
        professionalName: widget.professional.nom, 
        date: _selectedDate,
        time: _selectedTime,
        price: widget.priceChosen, // CORRIGÉ : Plus de 0.0 fixe
      );

      await _repository.saveAppointment(newAppointment);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Réservation réussie !"), backgroundColor: Colors.green),
        );
        Navigator.pop(context); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Finaliser la réservation", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Résumé du service choisi
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                // ignore: deprecated_member_use
                side: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE3F2FD),
                  child: Icon(Icons.cut, color: Colors.blueAccent),
                ),
                title: Text(widget.serviceChosen, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text("${widget.professional.nom} • ${widget.priceChosen}€"),
              ),
            ),
            const SizedBox(height: 25),

            const Text("Choisir une date", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (picked != null) setState(() => _selectedDate = picked);
              },
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  // ignore: deprecated_member_use
                  border: Border.all(color: Colors.grey.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}"),
                    const Icon(Icons.calendar_today, size: 20, color: Colors.grey),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),

            const Text("Choisir un créneau", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _availableSlots.map((time) {
                final isSelected = _selectedTime == time;
                return ChoiceChip(
                  label: Text(time),
                  selected: isSelected,
                  selectedColor: Colors.black,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  onSelected: (bool selected) {
                    setState(() => _selectedTime = time);
                  },
                );
              }).toList(),
            ),

            const Spacer(),
            
            _isLoading 
              ? const Center(child: CircularProgressIndicator(color: Colors.black)) 
              : SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: _confirmBooking,
                    child: const Text("Confirmer le rendez-vous", 
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}