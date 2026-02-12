import 'package:app_coif/models/professional_model.dart';
import 'package:flutter/material.dart';
import 'booking_view.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfessionalDetailView extends StatefulWidget {
  final ProfessionalModel professional;

  const ProfessionalDetailView({super.key, required this.professional});

  @override
  State<ProfessionalDetailView> createState() => _ProfessionalDetailViewState();
}

class _ProfessionalDetailViewState extends State<ProfessionalDetailView> {
  String? selectedService;
  double selectedPrice = 0.0;

  // 🧠 Calcul intelligent de l'état d'ouverture
  bool get _isOpenNow {
    final now = DateTime.now();
    final currentTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
    
    final opening = widget.professional.horaires['ouverture'] ?? "09:00";
    final closing = widget.professional.horaires['fermeture'] ?? "18:00";

    return currentTime.compareTo(opening) >= 0 && currentTime.compareTo(closing) < 0;
  }

  // 📍 Fonction pour ouvrir Maps (Correction de l'URL)
  Future<void> _openMap(String address) async {
    final String googleMapsUrl = "https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(address)}";
    final Uri url = Uri.parse(googleMapsUrl);
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      debugPrint("Impossible d'ouvrir la carte");
    }
  }

  double _extractPrice(String serviceText) {
    try {
      final RegExp regExp = RegExp(r'(\d+)');
      final match = regExp.firstMatch(serviceText);
      if (match != null) return double.parse(match.group(0)!);
    } catch (e) {
      debugPrint("Erreur extraction prix: $e");
    }
    return 0.0;
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      debugPrint("Impossible de lancer l'appel");
    }
  }

  @override
  Widget build(BuildContext context) {
    final double imageHeight = MediaQuery.of(context).size.height * 0.40;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 1. HEADER IMAGE
          Positioned(
            top: 0, left: 0, right: 0, height: imageHeight,
            child: widget.professional.images.isNotEmpty
                ? PageView.builder(
                    itemCount: widget.professional.images.length,
                    itemBuilder: (context, index) => Image.network(
                      widget.professional.images[index],
                      fit: BoxFit.cover,
                      alignment: const Alignment(0, -0.2),
                    ),
                  )
                : Container(color: Colors.grey[300], child: const Icon(Icons.person, size: 80)),
          ),

          // 2. BOUTON RETOUR
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 20,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_back, color: Colors.black),
              ),
            ),
          ),

          // 3. CARTE D'INFORMATIONS
          DraggableScrollableSheet(
            initialChildSize: 0.65,
            minChildSize: 0.6,
            maxChildSize: 0.95,
            builder: (context, scrollController) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: ListView(
                  controller: scrollController,
                  children: [
                    const SizedBox(height: 12),
                    Center(child: Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                    const SizedBox(height: 20),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(widget.professional.nom, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _isOpenNow ? Colors.green[50] : Colors.red[50],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _isOpenNow ? "OUVERT" : "FERMÉ",
                            style: TextStyle(color: _isOpenNow ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    Text(widget.professional.specialite, style: TextStyle(fontSize: 18, color: Colors.blueAccent[700])),
                    
                    const SizedBox(height: 20),

                    // --- SECTION ACTIONS RAPIDES ---
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.grey[100]!),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildActionIcon(Icons.location_on, "Adresse", Colors.redAccent, () => _openMap(widget.professional.address)),
                          _buildActionIcon(Icons.phone, "Appeler", Colors.green, () => _makePhoneCall(widget.professional.phone)),
                          _buildActionIcon(Icons.star, "${widget.professional.note}", Colors.orange, () {}),
                          _buildActionIcon(Icons.access_time_filled, "Horaires", Colors.blue, () {
                            _showHorairesSheet(context);
                          }),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 15),
                    Text("📍 ${widget.professional.address}", style: TextStyle(color: Colors.grey[600], fontSize: 14)),

                    const SizedBox(height: 30),
                    const Text("Services & Tarifs", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),

                    ...widget.professional.services.map((serviceText) {
                      bool isSelected = selectedService == serviceText;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: InkWell(
                          onTap: () => setState(() {
                            selectedService = serviceText;
                            selectedPrice = _extractPrice(serviceText);
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.black : Colors.grey[50],
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: isSelected ? Colors.black : Colors.grey[200]!),
                            ),
                            child: Row(
                              children: [
                                Expanded(child: Text(serviceText, style: TextStyle(fontSize: 16, color: isSelected ? Colors.white : Colors.black))),
                                Icon(isSelected ? Icons.check_circle : Icons.radio_button_off, color: isSelected ? Colors.white : Colors.blueAccent),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 120),
                  ],
                ),
              );
            },
          ),

          // 4. BOUTON RÉSERVER
          Positioned(
            bottom: 30, left: 24, right: 24,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: selectedService == null ? Colors.grey[400] : Colors.black,
                minimumSize: const Size(double.infinity, 60),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: selectedService == null ? null : () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => BookingView(
                  professional: widget.professional,
                  serviceChosen: selectedService!,
                  priceChosen: selectedPrice,
                )));
              },
              child: Text(selectedService == null ? "Sélectionnez un service" : "Réserver maintenant", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionIcon(IconData icon, String label, Color color, VoidCallback onTap) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(12),
            // ignore: deprecated_member_use
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      ],
    );
  }

  void _showHorairesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Horaires du salon", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.access_time, color: Colors.green),
              title: const Text("Heures d'ouverture"),
              subtitle: Text("${widget.professional.horaires['ouverture']} - ${widget.professional.horaires['fermeture']}"),
            ),
            ListTile(
              leading: const Icon(Icons.calendar_today, color: Colors.redAccent),
              title: const Text("Jours de fermeture"),
              subtitle: Text(widget.professional.joursFermes.join(", ").replaceAll('"', '')),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}