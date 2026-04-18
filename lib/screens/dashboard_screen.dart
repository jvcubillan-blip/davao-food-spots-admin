import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'food_spots_screen.dart';
import 'saved_favorites_screen.dart';
import 'account_screen.dart';
import 'search_screen.dart';
import '../auth/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState
    extends State<DashboardScreen> {

  String username = "User";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final uid =
        FirebaseAuth.instance.currentUser!.uid;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    if (!mounted) return;

    if (doc.exists) {
      final data = doc.data();
      username =
          data?["username"] as String? ??
          "User";
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => LoginScreen(),
      ),
      (route) => false,
    );
  }

  Widget glassCard({
    required Widget child,
    required BuildContext context,
  }) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
                alpha: isDark ? 0.45 : 0.12),
            blurRadius: 20,
            offset: const Offset(6, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(
              sigmaX: 10, sigmaY: 10),
          child: Container(
            padding:
                const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white.withValues(alpha: 0.75),
              borderRadius:
                  BorderRadius.circular(20),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget buildDrawer(BuildContext context) {
    final primary =
        Theme.of(context)
            .colorScheme
            .primary;

    return Drawer(
      child: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 10),

              Row(
                children: [
                  CircleAvatar(
                    backgroundColor:
                        primary,
                    child: Text(
                      username[0],
                      style:
                          const TextStyle(
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    username,
                    style:
                        const TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              ListTile(
                leading: const Icon(
                    Icons.person),
                title: const Text(
                    "Account Details"),
                onTap: () {
                  Navigator.pop(
                      context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const AccountScreen(),
                    ),
                  );
                },
              ),

              ListTile(
                leading: const Icon(
                    Icons.logout),
                title:
                    const Text("Logout"),
                onTap: logout,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    final primary =
        Theme.of(context)
            .colorScheme
            .primary;

    return Scaffold(
      drawer: buildDrawer(context),

      appBar: AppBar(
        leading: Builder(
          builder: (context) =>
              IconButton(
            icon: const Icon(
                Icons.menu),
            onPressed: () {
              Scaffold.of(context)
                  .openDrawer();
            },
          ),
        ),
      ),

      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding:
                  const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  Text(
                    "Hello, $username",
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "Find the best food in Davao",
                    style: TextStyle(
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withValues(alpha: 0.6),
                    ),
                  ),

                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const SearchScreen(),
                        ),
                      );
                    },
                    child: glassCard(
                      context: context,
                      child: const Row(
                        children: [
                          Icon(Icons.search),
                          SizedBox(width: 10),
                          Text("Search food spots..."),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const FoodSpotsScreen(),
                        ),
                      );
                    },
                    child: glassCard(
                      context: context,
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          Icon(
                            Icons.restaurant,
                            color: primary,
                            size: 30,
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            "Browse Food Spots",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            "Discover local restaurants",
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const SavedFavoritesScreen(),
                        ),
                      );
                    },
                    child: glassCard(
                      context: context,
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [

                          Icon(
                            Icons.favorite,
                            color: primary,
                            size: 30,
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            "Saved Favorites",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          const Text(
                            "View your saved spots",
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}