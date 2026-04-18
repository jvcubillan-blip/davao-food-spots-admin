import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../screens/dashboard_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() =>
      _LoginScreenState();
}

class _LoginScreenState
    extends State<LoginScreen> {

  final emailController =
      TextEditingController();
  final passwordController =
      TextEditingController();

  bool isLoading = false;

  Future<void> login() async {
    try {
      setState(() => isLoading = true);

      await FirebaseAuth.instance
          .signInWithEmailAndPassword(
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
              Text("Invalid credentials"),
        ),
      );
    }

    setState(() => isLoading = false);
  }

  Future<void> loginGuest() async {
    await FirebaseAuth.instance
        .signInAnonymously();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const DashboardScreen(),
      ),
    );
  }

  Future<void> loginGoogle() async {
    try {
      final googleSignIn = GoogleSignIn();

      await googleSignIn.signOut();

      final googleUser =
          await googleSignIn.signIn();

      if (googleUser == null) return;

      final googleAuth =
          await googleUser.authentication;

      final credential =
          GoogleAuthProvider.credential(
        accessToken:
            googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance
          .signInWithCredential(
              credential);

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
          content: Text(
              "Google login failed"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary =
        Theme.of(context)
            .colorScheme
            .primary;

    return Scaffold(
      body: SafeArea(
        child: Center(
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
                    Icons.restaurant,
                    color: Colors.white,
                    size: 36,
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  "Davao Food Spots",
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
                  "Discover the best local food",
                  style:
                      TextStyle(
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
                                    : login,
                            child:
                                isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors
                                            .white)
                                    : const Text(
                                        "Login"),
                          ),
                        ),

                        const SizedBox(height: 10),

                        /// NAVIGATE TO REGISTER
                        SizedBox(
                          width:
                              double.infinity,
                          height: 50,
                          child:
                              OutlinedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const RegisterScreen(),
                                ),
                              );
                            },
                            child: const Text(
                                "Create Account"),
                          ),
                        ),

                        const SizedBox(height: 10),

                        SizedBox(
                          width:
                              double.infinity,
                          height: 50,
                          child:
                              OutlinedButton.icon(
                            onPressed:
                                loginGoogle,
                            icon: const Icon(
                                Icons.g_mobiledata),
                            label: const Text(
                                "Continue with Google"),
                          ),
                        ),

                        const SizedBox(height: 10),

                        SizedBox(
                          width:
                              double.infinity,
                          height: 50,
                          child:
                              OutlinedButton(
                            onPressed:
                                loginGuest,
                            child: const Text(
                                "Continue as Guest"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  "Explore Davao's best food spots",
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}