import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../screens/dashboard_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() =>
      _RegisterScreenState();
}

class _RegisterScreenState
    extends State<RegisterScreen> {

  final emailController =
      TextEditingController();
  final passwordController =
      TextEditingController();
  final confirmController =
      TextEditingController();

  bool isLoading = false;

  Future<void> register() async {
    if (passwordController.text !=
        confirmController.text) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text("Passwords do not match"),
        ),
      );
      return;
    }

    try {
      setState(() => isLoading = true);

      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password:
            passwordController.text.trim(),
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              const DashboardScreen(),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content:
              Text("Registration failed"),
        ),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {

    final primary =
        Theme.of(context)
            .colorScheme
            .primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
            "Create Account"),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.all(24),
          child: Column(
            children: [

              const SizedBox(height: 20),

              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius:
                      BorderRadius.circular(
                          20),
                ),
                child: const Icon(
                  Icons.person_add,
                  color: Colors.white,
                  size: 36,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "Create Account",
                style:
                    Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(
                          fontWeight:
                              FontWeight.bold,
                        ),
              ),

              const SizedBox(height: 6),

              Text(
                "Join Davao Food Spots",
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),

              const SizedBox(height: 30),

              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.all(
                          20),
                  child: Column(
                    children: [

                      TextField(
                        controller:
                            emailController,
                        decoration:
                            InputDecoration(
                          labelText:
                              "Email",
                          prefixIcon:
                              const Icon(
                                  Icons.email),
                          border:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                                        12),
                          ),
                        ),
                      ),

                      const SizedBox(
                          height: 15),

                      TextField(
                        controller:
                            passwordController,
                        obscureText: true,
                        decoration:
                            InputDecoration(
                          labelText:
                              "Password",
                          prefixIcon:
                              const Icon(
                                  Icons.lock),
                          border:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                                        12),
                          ),
                        ),
                      ),

                      const SizedBox(
                          height: 15),

                      TextField(
                        controller:
                            confirmController,
                        obscureText: true,
                        decoration:
                            InputDecoration(
                          labelText:
                              "Confirm Password",
                          prefixIcon:
                              const Icon(
                                  Icons.lock),
                          border:
                              OutlineInputBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                                        12),
                          ),
                        ),
                      ),

                      const SizedBox(
                          height: 20),

                      SizedBox(
                        width:
                            double.infinity,
                        height: 50,
                        child:
                            ElevatedButton(
                          onPressed:
                              isLoading
                                  ? null
                                  : register,
                          child:
                              isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors
                                          .white)
                                  : const Text(
                                      "Create Account"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}