import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_coif/view_models/user_view_model.dart';
import 'package:app_coif/views/auth/register_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final userVM = context.watch<UserViewModel>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // DÉGRADÉ ROSE PASTEL 
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE4E1), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: [
                      const SizedBox(height: 50),
                      // LOGO CISEAUX 
                      const Icon(Icons.content_cut, size: 80, color: Color(0xFFD81B60)),
                      const Text(
                        "BeautyConnect",
                        style: TextStyle(
                          fontSize: 32, 
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          letterSpacing: 1.2
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Connectez-vous pour sublimer votre beauté",
                        style: TextStyle(color: Colors.black54, fontSize: 14),
                      ),
                      const SizedBox(height: 60),

                      // CHAMPS DE SAISIE 
                      _buildTextField(_emailController, "Email", Icons.email_outlined),
                      const SizedBox(height: 20),
                      _buildTextField(_passwordController, "Mot de passe", Icons.lock_outline, isObscure: true),
                      
                      const SizedBox(height: 40),

                      //  BOUTON DE CONNEXION
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD81B60),
                            foregroundColor: Colors.white,
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          onPressed: userVM.isLoading ? null : () async {
                            try {
                              await userVM.login(_emailController.text.trim(), _passwordController.text.trim());
                              // ignore: use_build_context_synchronously
                              if (mounted) Navigator.pushReplacementNamed(context, '/home-client');
                            } catch (e) {
                              if (mounted) {
                                // ignore: use_build_context_synchronously
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text("Email ou mot de passe incorrect")),
                                );
                              }
                            }
                          },
                          child: userVM.isLoading 
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                              : const Text("Se connecter", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      
                      const SizedBox(height: 20),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterView())),
                        child: const Text(
                          "Pas encore de compte ? Créer un compte",
                          style: TextStyle(color: Color(0xFFD81B60), fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // --- 5. SECTION ICÔNES DE SERVICES EN BAS ---
              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildServiceIcon(Icons.face, "Coiffure"),
                    _buildServiceIcon(Icons.back_hand_outlined, "Manucure"),
                    _buildServiceIcon(Icons.airline_seat_legroom_extra, "Pédicure"),
                    _buildServiceIcon(Icons.auto_awesome, "Henné"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isObscure = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          // ignore: deprecated_member_use
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isObscure,
        decoration: InputDecoration(
          prefixIcon: Icon(icon, color: const Color(0xFFD81B60)),
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }

  Widget _buildServiceIcon(IconData icon, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            // ignore: deprecated_member_use
            border: Border.all(color: const Color(0xFFD81B60).withOpacity(0.4), width: 1),
          ),
          child: Icon(icon, color: const Color(0xFFD81B60), size: 22),
        ),
        const SizedBox(height: 5),
        Text(
          label, 
          style: const TextStyle(
            fontSize: 11, 
            color: Colors.black87, 
            fontWeight: FontWeight.bold, 
          )
        ),
      ],
    );
  }
}