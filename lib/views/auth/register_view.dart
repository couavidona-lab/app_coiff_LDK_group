import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_coif/view_models/user_view_model.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final userVM = context.watch<UserViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text("Créer un compte")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(  
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: "Nom Complet")),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: _passwordController, decoration: const InputDecoration(labelText: "Mot de passe"), obscureText: true),
            const SizedBox(height: 30),
            
          
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: userVM.isLoading ? null : () async {
                  try {
                    await userVM.register(
                      email: _emailController.text.trim(),
                      password: _passwordController.text.trim(),
                      nomComplet: _nameController.text.trim(),
                    );
                    // ignore: use_build_context_synchronously
                    if (mounted) Navigator.pushReplacementNamed(context, '/home-client');
                  } catch (e) {
                    // ignore: use_build_context_synchronously
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                  }
                },
                child: userVM.isLoading 
                  ? const CircularProgressIndicator(color: Colors.white) 
                  : const Text("S'inscrire"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}