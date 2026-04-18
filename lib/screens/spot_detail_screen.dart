import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SpotDetailScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  final String spotId;

  const SpotDetailScreen({
    super.key,
    required this.data,
    required this.spotId,
  });

  @override
  State<SpotDetailScreen> createState() =>
      _SpotDetailScreenState();
}

class _SpotDetailScreenState
    extends State<SpotDetailScreen> {

  bool isFavorite = false;

  double avgRating = 0;
  int ratingCount = 0;
  double userRating = 0;

  @override
  void initState() {
    super.initState();
    checkFavorite();
    loadRatings();
    loadUserRating();
  }

  Future<void> checkFavorite() async {
    final uid =
        FirebaseAuth.instance.currentUser!.uid;

    final doc = await FirebaseFirestore.instance
        .collection("saved_spots")
        .doc(uid)
        .collection("spots")
        .doc(widget.spotId)
        .get();

    if (!mounted) return;

    setState(() {
      isFavorite = doc.exists;
    });
  }

  Future<void> loadUserRating() async {
    final uid =
        FirebaseAuth.instance.currentUser!.uid;

    final doc = await FirebaseFirestore
        .instance
        .collection("ratings")
        .doc(widget.spotId)
        .collection("users")
        .doc(uid)
        .get();

    if (!mounted) return;

    if (doc.exists) {
      setState(() {
        userRating =
            (doc["rating"] as num)
                .toDouble();
      });
    }
  }

  Future<void> loadRatings() async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection("ratings")
            .doc(widget.spotId)
            .collection("users")
            .get();

    if (!mounted) return;

    if (snapshot.docs.isEmpty) return;

    double total = 0;

    for (var doc in snapshot.docs) {
      total +=
          (doc["rating"] as num)
              .toDouble();
    }

    setState(() {
      avgRating =
          total / snapshot.docs.length;
      ratingCount =
          snapshot.docs.length;
    });
  }

  Future<void> rate(double value) async {
    final uid =
        FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection("ratings")
        .doc(widget.spotId)
        .collection("users")
        .doc(uid)
        .set({
      "rating": value,
    });

    setState(() {
      userRating = value;
    });

    loadRatings();
  }

  Future<void> toggleFavorite() async {
    final uid =
        FirebaseAuth.instance.currentUser!.uid;

    final ref = FirebaseFirestore.instance
        .collection("saved_spots")
        .doc(uid)
        .collection("spots")
        .doc(widget.spotId);

    if (isFavorite) {
      await ref.delete();
    } else {
      await ref.set(widget.data);
    }

    setState(() {
      isFavorite = !isFavorite;
    });
  }

  @override
  Widget build(BuildContext context) {

    final name =
        widget.data["name"] ?? "";

    final description =
        widget.data["description"] ?? "";

    final address =
        widget.data["address"] ?? "";

    final image =
        widget.data["image_url"] ??
        widget.data["imageUrl"] ??
        "";

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [

          IconButton(
            icon: Icon(
              isFavorite
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: isFavorite
                  ? Colors.red
                  : null,
            ),
            onPressed: toggleFavorite,
          )
        ],
      ),
      body: ListView(
        children: [

          CachedNetworkImage(
            imageUrl: image,
            height: 230,
            width: double.infinity,
            fit: BoxFit.cover,
          ),

          Padding(
            padding:
                const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                Text(
                  name,
                  style:
                      const TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Row(
                  children: [

                    const Icon(
                      Icons.star,
                      color: Colors.amber,
                    ),

                    const SizedBox(width: 5),

                    Text(
                      avgRating == 0
                          ? "No rating"
                          : avgRating
                              .toStringAsFixed(
                                  1),
                    ),

                    const SizedBox(width: 5),

                    Text("($ratingCount)"),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [

                    const Icon(
                      Icons.location_on,
                      size: 18,
                    ),

                    const SizedBox(width: 5),

                    Expanded(
                      child: Text(
                        address,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  "Your Rating",
                  style: TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Row(
                  children:
                      List.generate(5,
                          (index) {

                    final star =
                        index + 1;

                    return IconButton(
                      icon: Icon(
                        Icons.star,
                        color: userRating >=
                                star
                            ? Colors.amber
                            : Colors.grey,
                      ),
                      onPressed: () =>
                          rate(star
                              .toDouble()),
                    );
                  }),
                ),

                const SizedBox(height: 20),

                const Text(
                  "Description",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  description,
                  style:
                      const TextStyle(
                    height: 1.5,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}