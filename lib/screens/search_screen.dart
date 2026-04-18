import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'spot_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() =>
      _SearchScreenState();
}

class _SearchScreenState
    extends State<SearchScreen> {

  String query = "";
  final controller = TextEditingController();

  Widget glassBox({
    required Widget child,
    required BuildContext context,
  }) {
    final isDark =
        Theme.of(context).brightness ==
            Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
                alpha: isDark ? 0.4 : 0.12),
            blurRadius: 18,
            offset: const Offset(5, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius:
            BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(
              sigmaX: 10, sigmaY: 10),
          child: Container(
            padding:
                const EdgeInsets.symmetric(
                    horizontal: 16),
            height: 55,
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.white.withValues(alpha: 0.75),
              borderRadius:
                  BorderRadius.circular(18),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget resultCard(
      Map<String, dynamic> data,
      String id) {

    final image =
        data["image_url"] ??
        data["imageUrl"] ??
        "";

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                SpotDetailScreen(
              data: data,
              spotId: id,
            ),
          ),
        );
      },
      child: Container(
        margin:
            const EdgeInsets.only(
                bottom: 14),
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withValues(alpha: 0.08),
              blurRadius: 15,
              offset:
                  const Offset(4, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius:
              BorderRadius.circular(18),
          child: Container(
            color: Theme.of(context)
                .cardColor,
            child: Row(
              children: [

                CachedNetworkImage(
                  imageUrl: image,
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Padding(
                    padding:
                        const EdgeInsets
                            .symmetric(
                            vertical: 10),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [

                        Text(
                          data["name"] ?? "",
                          style:
                              const TextStyle(
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(
                            height: 4),

                        Text(
                          data["address"] ??
                              "",
                          style:
                              TextStyle(
                            color: Colors
                                .grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.all(16),
          child: Column(
            children: [

              /// TOP ROW WITH BACK BUTTON
              Row(
                children: [

                  IconButton(
                    icon: const Icon(
                        Icons.arrow_back),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: glassBox(
                      context: context,
                      child: Row(
                        children: [

                          const Icon(
                              Icons.search),

                          const SizedBox(
                              width: 10),

                          Expanded(
                            child: TextField(
                              controller:
                                  controller,
                              autofocus: true,
                              decoration:
                                  const InputDecoration(
                                hintText:
                                    "Search food spots...",
                                border:
                                    InputBorder.none,
                              ),
                              onChanged:
                                  (value) {
                                setState(() {
                                  query = value
                                      .toLowerCase();
                                });
                              },
                            ),
                          ),

                          if (query
                              .isNotEmpty)
                            IconButton(
                              icon:
                                  const Icon(
                                      Icons
                                          .close),
                              onPressed: () {
                                controller
                                    .clear();

                                setState(() {
                                  query = "";
                                });
                              },
                            )
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Expanded(
                child: query.isEmpty
                    ? const Center(
                        child: Text(
                          "Search restaurants, cafes, food...",
                        ),
                      )
                    : StreamBuilder<
                            QuerySnapshot>(
                        stream:
                            FirebaseFirestore
                                .instance
                                .collection(
                                    "foodLocations")
                                .snapshots(),
                        builder: (context,
                            snapshot) {

                          if (!snapshot
                              .hasData) {
                            return const Center(
                              child:
                                  CircularProgressIndicator(),
                            );
                          }

                          final results =
                              snapshot.data!
                                  .docs
                                  .where((doc) {
                            final data = doc
                                .data()
                                as Map<
                                    String,
                                    dynamic>;

                            final name =
                                (data["name"] ??
                                        "")
                                    .toString()
                                    .toLowerCase();

                            final address =
                                (data["address"] ??
                                        "")
                                    .toString()
                                    .toLowerCase();

                            return name
                                    .contains(
                                        query) ||
                                address
                                    .contains(
                                        query);
                          }).toList();

                          if (results
                              .isEmpty) {
                            return const Center(
                              child: Text(
                                  "No results found"),
                            );
                          }

                          return ListView.builder(
                            itemCount:
                                results.length,
                            itemBuilder:
                                (context,
                                    index) {

                              final doc =
                                  results[
                                      index];

                              final data = doc
                                      .data()
                                  as Map<String,
                                      dynamic>;

                              return resultCard(
                                  data,
                                  doc.id);
                            },
                          );
                        },
                      ),
              )
            ],
          ),
        ),
      ),
    );
  }
}