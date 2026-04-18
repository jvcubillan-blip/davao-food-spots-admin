import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'spot_detail_screen.dart';

class SavedFavoritesScreen extends StatelessWidget {
  const SavedFavoritesScreen({super.key});

  static const fallback =
      "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800";

  String safeImage(String? url) {
    if (url == null) return fallback;
    if (url.isEmpty) return fallback;
    if (!url.startsWith("http")) return fallback;
    return url;
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Saved Favorites"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("saved_spots")
            .doc(uid)
            .collection("spots")
            .snapshots(),
        builder: (context, snapshot) {

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No saved favorites"),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final doc = docs[index];
              final data =
                  doc.data() as Map<String, dynamic>;

              final spotId = doc.id;

              final name =
                  data["name"] as String? ?? "";

              final image = safeImage(
                  data["image_url"] as String? ??
                  data["imageUrl"] as String? ??
                  data["image"] as String? ??
                  data["img"] as String?
              );

              final category =
                  data["category_id"] as String? ?? "";

              final address =
                  data["address"] as String? ?? "";

              final price =
                  data["price_range"] as String? ?? "";

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          SpotDetailScreen(
                        data: data,
                        spotId: spotId,
                      ),
                    ),
                  );
                },
                child: Card(
                  margin: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      SizedBox(
                        height: 180,
                        width: double.infinity,
                        child: CachedNetworkImage(
                          imageUrl: image,
                          fit: BoxFit.cover,
                          placeholder:
                              (context, url) {
                            return Container(
                              color: Colors.grey[200],
                            );
                          },
                          errorWidget:
                              (context, url, error) {
                            return Container(
                              color: Colors.grey[300],
                              child: const Icon(
                                Icons.restaurant,
                                size: 40,
                              ),
                            );
                          },
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [

                            Text(
                              name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(category),

                            const SizedBox(height: 4),

                            Text(address),

                            const SizedBox(height: 4),

                            Text("Price: $price"),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}