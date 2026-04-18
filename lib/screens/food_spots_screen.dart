import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'spot_detail_screen.dart';

class FoodSpotsScreen extends StatefulWidget {
  const FoodSpotsScreen({super.key});

  @override
  State<FoodSpotsScreen> createState() => _FoodSpotsScreenState();
}

class _FoodSpotsScreenState extends State<FoodSpotsScreen> {
  final int limit = 10;

  final ScrollController _scrollController =
      ScrollController();

  List<DocumentSnapshot> docs = [];

  bool isLoading = false;
  bool hasMore = true;

  @override
  void initState() {
    super.initState();
    fetchFirst();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        fetchMore();
      }
    });
  }

  Future<void> fetchFirst() async {
    setState(() {
      isLoading = true;
    });

    final snapshot = await FirebaseFirestore.instance
        .collection("foodLocations")
        .limit(limit)
        .get();

    docs = snapshot.docs;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> fetchMore() async {
    if (isLoading || !hasMore) return;

    setState(() {
      isLoading = true;
    });

    final snapshot = await FirebaseFirestore.instance
        .collection("foodLocations")
        .startAfterDocument(docs.last)
        .limit(limit)
        .get();

    if (snapshot.docs.isEmpty) {
      hasMore = false;
    } else {
      docs.addAll(snapshot.docs);
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Browse Food Spots"),
      ),
      body: docs.isEmpty && isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView.builder(
              controller: _scrollController,
              cacheExtent: 1000,
              itemCount: docs.length + 1,
              itemBuilder: (context, index) {

                /// FOOTER
                if (index == docs.length) {
                  if (isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child:
                            CircularProgressIndicator(),
                      ),
                    );
                  }

                  if (!hasMore) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          "— No more food spots —",
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    );
                  }

                  return const SizedBox();
                }

                final doc = docs[index];
                final data =
                    doc.data() as Map<String, dynamic>;

                final spotId = doc.id;

                final name =
                    data["name"] as String? ?? "";

                final image =
                    data["image_url"] as String? ??
                    data["imageUrl"] as String? ??
                    data["image"] as String? ??
                    data["img"] as String? ??
                    "";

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
                    margin:
                        const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [

                        SizedBox(
                          height: 180,
                          width: double.infinity,
                          child: CachedNetworkImage(
                            imageUrl: image.isNotEmpty
                                ? image
                                : "https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=800",
                            fit: BoxFit.cover,
                            memCacheWidth: 800,
                            memCacheHeight: 400,
                            placeholder:
                                (context, url) {
                              return Container(
                                color: Colors
                                    .grey[200],
                              );
                            },
                            errorWidget:
                                (context, url,
                                    error) {
                              return Container(
                                color: Colors
                                    .grey[300],
                                child: const Icon(
                                  Icons
                                      .restaurant,
                                  size: 40,
                                ),
                              );
                            },
                          ),
                        ),

                        Padding(
                          padding:
                              const EdgeInsets.all(
                                  12),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [

                              Text(
                                name,
                                style:
                                    const TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),

                              const SizedBox(
                                  height: 4),

                              Text(category),

                              const SizedBox(
                                  height: 4),

                              Text(address),

                              const SizedBox(
                                  height: 4),

                              Text(
                                  "Price: $price"),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}