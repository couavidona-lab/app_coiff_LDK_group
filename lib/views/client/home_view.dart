import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


import 'package:app_coif/models/professional_model.dart';
import 'package:app_coif/views/client/professional_detail_view.dart';
import 'package:app_coif/views/client/my_appointments_view.dart';
import 'package:app_coif/view_models/professional_view_model.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  
  @override
  void initState() {
    super.initState();
    // Chargement initial des professionnels
    Future.delayed(Duration.zero, () {
      if (mounted) {
        context.read<ProfessionalViewModel>().fetchAll();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final proViewModel = context.watch<ProfessionalViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // --- HEADER ---
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => FirebaseAuth.instance.signOut(),
                              icon: const Icon(Icons.logout, color: Colors.redAccent, size: 22),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Bonjour,", style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                                StreamBuilder<User?>(
                                  stream: FirebaseAuth.instance.authStateChanges(),
                                  builder: (context, authSnapshot) {
                                    final user = authSnapshot.data;
                                    if (user == null) return const Text("Invité", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold));
                                    
                                    return StreamBuilder<DocumentSnapshot>(
                                      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
                                      builder: (context, firestoreSnapshot) {
                                        String name = "Client";
                                        if (firestoreSnapshot.hasData && firestoreSnapshot.data!.exists) {
                                          var data = firestoreSnapshot.data!.data() as Map<String, dynamic>;
                                          name = data['fullName'] ?? "Client";
                                        }
                                        return Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)));
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MyAppointmentsView())),
                          child: const CircleAvatar(
                            radius: 25,
                            backgroundColor: Color(0xFF4A80F0),
                            child: Icon(Icons.person, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 25),
                    _buildSearchBar(),
                  ],
                ),
              ),
            ),

            // TITRE SECTION
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Nos Professionnels", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () => proViewModel.fetchAll(),
                      child: const Text("Actualiser", style: TextStyle(color: Colors.redAccent))
                    ),
                  ],
                ),
              ),
            ),

            //LISTE DES PROS
            if (proViewModel.isLoading)
              const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
            else if (proViewModel.professionals.isEmpty)
              const SliverFillRemaining(child: Center(child: Text("Aucun professionnel trouvé.")))
            else
              SliverPadding(
                padding: const EdgeInsets.only(top: 10),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildProfessionalCard(proViewModel.professionals[index]),
                    childCount: proViewModel.professionals.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        // ignore: deprecated_member_use
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: const TextField(
        decoration: InputDecoration(
          hintText: "Trouver un service...",
          border: InputBorder.none,
          icon: Icon(Icons.search, color: Colors.blueAccent),
        ),
      ),
    );
  }

  Widget _buildProfessionalCard(ProfessionalModel pro) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfessionalDetailView(professional: pro))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20, left: 24, right: 24),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          // ignore: deprecated_member_use
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 8))],
        ),
        child: Row(
          children: [
     
            SizedBox(
              width: 90,
              height: 90,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(
                  pro.images.isNotEmpty ? pro.images[0] : "",
                  fit: BoxFit.cover, 
                  errorBuilder: (c, e, s) => Container(
                    color: Colors.grey[200], 
                    child: const Icon(Icons.broken_image, color: Colors.grey)
                  ),
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(color: Colors.grey[100]);
                  },
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(pro.nom, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  Text(pro.specialite, style: TextStyle(color: Colors.blueAccent[700], fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 16),
                      Text(" ${pro.note}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}