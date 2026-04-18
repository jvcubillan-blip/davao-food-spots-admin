import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../auth/login_screen.dart';
import '../main.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() =>
      _AccountScreenState();
}

class _AccountScreenState
    extends State<AccountScreen> {

  String username = "";
  String email = "";
  String accountType = "Email";

  bool isLoading = true;
  bool darkMode = false;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final user =
        FirebaseAuth.instance.currentUser;

    if (user == null) return;

    email = user.email ?? "Guest";

    if (user.isAnonymous) {
      accountType = "Guest";
    } else if (user.providerData
        .any((p) => p.providerId == "google.com")) {
      accountType = "Google";
    } else {
      accountType = "Email";
    }

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    if (doc.exists) {
      final data = doc.data();

      username =
          data?["username"] as String? ?? "User";
    }

    if (!mounted) return;

    darkMode = MyApp.of(context).isDark;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> editUsername() async {
    final controller =
        TextEditingController(text: username);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Username"),
        content: TextField(
          controller: controller,
          decoration:
              const InputDecoration(
            labelText: "Username",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName =
                  controller.text.trim();

              if (newName.isEmpty) return;

              final uid = FirebaseAuth
                  .instance.currentUser!
                  .uid;

              await FirebaseFirestore.instance
                  .collection("users")
                  .doc(uid)
                  .set({
                "username": newName,
              }, SetOptions(merge: true));

              if (!mounted) return;

              setState(() {
                username = newName;
              });

              Navigator.pop(context);
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Account"),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child:
                    CircularProgressIndicator(),
              )
            : SingleChildScrollView(
                padding:
                    const EdgeInsets.all(16),
                child: Column(
                  children: [

                    const SizedBox(height: 10),

                    CircleAvatar(
                      radius: 40,
                      backgroundColor:
                          Theme.of(context)
                              .colorScheme
                              .primary,
                      child: Text(
                        username.isNotEmpty
                            ? username[0]
                            : "U",
                        style:
                            const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      username,
                      style:
                          const TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    ListTile(
                      leading: const Icon(
                          Icons.person),
                      title: const Text(
                          "Username"),
                      subtitle: Text(
                          username),
                      trailing: IconButton(
                        icon: const Icon(
                            Icons.edit),
                        onPressed:
                            editUsername,
                      ),
                    ),

                    ListTile(
                      leading: const Icon(
                          Icons.email),
                      title:
                          const Text("Email"),
                      subtitle:
                          Text(email),
                    ),

                    ListTile(
                      leading: const Icon(
                          Icons.security),
                      title: const Text(
                          "Account Type"),
                      subtitle:
                          Text(accountType),
                    ),

                    SwitchListTile(
                      secondary: const Icon(
                          Icons.dark_mode),
                      title:
                          const Text("Dark Mode"),
                      value: darkMode,
                      onChanged: (value) {
                        setState(() {
                          darkMode = value;
                        });

                        MyApp.of(context)
                            .toggleTheme(value);
                      },
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width:
                          double.infinity,
                      child: ElevatedButton(
                        onPressed: logout,
                        child:
                            const Text(
                          "Logout",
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