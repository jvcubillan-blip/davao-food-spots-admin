import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'web_navigation.dart';

class WebDashboard extends StatefulWidget {
  const WebDashboard({super.key});

  @override
  State<WebDashboard> createState() => _WebDashboardState();
}

class _WebDashboardState extends State<WebDashboard> {
  int _selectedIndex = 0;

  final List<String> _pageTitles = [
    "Dashboard",
    "Food Spots",
    "Saved Favorites",
    "Search",
    "Manage Spots",
  ];

  Widget _buildPage() {
    switch (_selectedIndex) {
      case 0:
        return const _WebDashboardHome();
      case 1:
        return const _WebFoodSpotsList();
      case 2:
        return const _WebSavedFavorites();
      case 3:
        return const _WebSearchPage();
      case 4:
        return const _WebManageSpots();
      default:
        return const _WebDashboardHome();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Row(
        children: [
          WebNavigation(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (i) => setState(() => _selectedIndex = i),
          ),
          Expanded(
            child: Column(
              children: [
                // Top bar
                Container(
                  height: 64,
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF18201C) : Colors.white,
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.grey.withValues(alpha: 0.15),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        _pageTitles[_selectedIndex],
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Builder(
                        builder: (ctx) {
                          return IconButton(
                            icon: Icon(
                              isDark ? Icons.light_mode : Icons.dark_mode,
                            ),
                            tooltip: "Toggle theme",
                            onPressed: () {
                              try {
                                final appState =
                                    ctx.findAncestorStateOfType<State<StatefulWidget>>() as dynamic;
                                appState?.toggleTheme(!isDark);
                              } catch (_) {}
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Page content
                Expanded(
                  child: _buildPage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// PAGE 1 — Dashboard Home
// ─────────────────────────────────────────────────────────
class _WebDashboardHome extends StatelessWidget {
  const _WebDashboardHome();

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final user = FirebaseAuth.instance.currentUser;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primary, primary.withValues(alpha: 0.7)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.isAnonymous == true
                      ? "Welcome, Guest!"
                      : "Welcome to Davao Food Spots!",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Explore and discover the best local food in Davao City",
                  style: TextStyle(color: Colors.white70, fontSize: 15),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          _StatsRow(),

          const SizedBox(height: 28),

          const Text(
            "Recent Food Spots",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 14),
          const _RecentSpotsGrid(),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// STATS ROW
// ─────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: "Total Spots",
            icon: Icons.restaurant,
            stream: FirebaseFirestore.instance
                .collection("foodLocations")
                .snapshots()
                .map((s) => s.docs.length.toString()),
            color: const Color(0xFF2ECC71),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatCard(
            label: "Your Favorites",
            icon: Icons.favorite,
            stream: FirebaseAuth.instance.currentUser != null
                ? FirebaseFirestore.instance
                    .collection("saved_spots")
                    .where(
                      "uid",
                      isEqualTo: FirebaseAuth.instance.currentUser!.uid,
                    )
                    .snapshots()
                    .map((s) => s.docs.length.toString())
                : Stream.value("0"),
            color: Colors.redAccent,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatCard(
            label: "Total Reviews",
            icon: Icons.star,
            stream: FirebaseFirestore.instance
                .collection("ratings")
                .snapshots()
                .map((s) => s.docs.length.toString()),
            color: Colors.amber,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Stream<String> stream;
  final Color color;

  const _StatCard({
    required this.label,
    required this.icon,
    required this.stream,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18201C) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StreamBuilder<String>(
                stream: stream,
                builder: (context, snap) => Text(
                  snap.data ?? "—",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// RECENT SPOTS GRID
// ─────────────────────────────────────────────────────────
class _RecentSpotsGrid extends StatelessWidget {
  const _RecentSpotsGrid();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("foodLocations")
          .limit(6)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const _EmptyState(
            icon: Icons.restaurant_outlined,
            message: "No food spots yet.\nAdd some from Manage Spots!",
          );
        }
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 320,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.1,
          ),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _SpotCard(data: data, docId: docs[i].id);
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
// PAGE 2 — Food Spots List (READ)
// ─────────────────────────────────────────────────────────
class _WebFoodSpotsList extends StatelessWidget {
  const _WebFoodSpotsList();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("foodLocations")
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const _EmptyState(
            icon: Icons.restaurant_outlined,
            message: "No food spots found.",
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(28),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 340,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.05,
          ),
          itemCount: docs.length,
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _SpotCard(data: data, docId: docs[i].id);
          },
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────
// PAGE 3 — Saved Favorites (READ + DELETE)
// ─────────────────────────────────────────────────────────
class _WebSavedFavorites extends StatelessWidget {
  const _WebSavedFavorites();

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const _EmptyState(
        icon: Icons.lock_outline,
        message: "Sign in to view your saved favorites.",
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection("saved_spots")
          .where("uid", isEqualTo: uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const _EmptyState(
            icon: Icons.favorite_outline,
            message: "No saved favorites yet.",
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(28),
          itemCount: docs.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final data = docs[i].data() as Map<String, dynamic>;
            return _SavedSpotRow(data: data, docId: docs[i].id);
          },
        );
      },
    );
  }
}

class _SavedSpotRow extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  const _SavedSpotRow({required this.data, required this.docId});

  Future<void> _delete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Remove Favorite"),
        content: const Text("Remove this spot from your saved favorites?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Remove"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection("saved_spots")
          .doc(docId)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final name = data["name"] as String? ?? "Unnamed";
    final category = data["category"] as String? ?? "";
    final address = data["address"] as String? ?? "";

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18201C) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.favorite, color: Colors.red, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                if (category.isNotEmpty || address.isNotEmpty)
                  Text(
                    [category, address]
                        .where((s) => s.isNotEmpty)
                        .join(" · "),
                    style: TextStyle(color: Colors.grey[500], fontSize: 13),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            tooltip: "Remove",
            onPressed: () => _delete(context),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// PAGE 4 — Search (READ with filter)
// ─────────────────────────────────────────────────────────
class _WebSearchPage extends StatefulWidget {
  const _WebSearchPage();

  @override
  State<_WebSearchPage> createState() => _WebSearchPageState();
}

class _WebSearchPageState extends State<_WebSearchPage> {
  final searchController = TextEditingController();
  String query = "";

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 16),
          child: TextField(
            controller: searchController,
            decoration: InputDecoration(
              hintText: "Search food spots by name or category...",
              prefixIcon: const Icon(Icons.search),
              suffixIcon: query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        searchController.clear();
                        setState(() => query = "");
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
            onChanged: (val) => setState(() => query = val.toLowerCase()),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("foodLocations")
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final allDocs = snapshot.data?.docs ?? [];
              final filtered = query.isEmpty
                  ? allDocs
                  : allDocs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final name =
                          (data["name"] as String? ?? "").toLowerCase();
                      final category =
                          (data["category"] as String? ?? "").toLowerCase();
                      return name.contains(query) || category.contains(query);
                    }).toList();

              if (filtered.isEmpty) {
                return _EmptyState(
                  icon: Icons.search_off,
                  message: query.isEmpty
                      ? "Start typing to search."
                      : "No results for \"$query\"",
                );
              }

              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 340,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.05,
                ),
                itemCount: filtered.length,
                itemBuilder: (context, i) {
                  final data = filtered[i].data() as Map<String, dynamic>;
                  return _SpotCard(data: data, docId: filtered[i].id);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// PAGE 5 — Manage Spots (CREATE + UPDATE + DELETE)
// ─────────────────────────────────────────────────────────
class _WebManageSpots extends StatelessWidget {
  const _WebManageSpots();

  void _openForm(
    BuildContext context,
    String? docId,
    Map<String, dynamic>? existing,
  ) {
    showDialog(
      context: context,
      builder: (_) => _SpotFormDialog(docId: docId, existing: existing),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 0),
          child: Row(
            children: [
              const Text(
                "All Food Spots",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text("Add Spot"),
                onPressed: () => _openForm(context, null, null),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection("foodLocations")
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final docs = snapshot.data?.docs ?? [];
              if (docs.isEmpty) {
                return const _EmptyState(
                  icon: Icons.restaurant_outlined,
                  message: "No food spots yet. Add one!",
                );
              }
              return _SpotsDataTable(docs: docs);
            },
          ),
        ),
      ],
    );
  }
}

class _SpotsDataTable extends StatelessWidget {
  final List<QueryDocumentSnapshot> docs;
  const _SpotsDataTable({required this.docs});

  Future<void> _confirmDelete(BuildContext context, String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Spot"),
        content:
            const Text("Are you sure you want to delete this food spot?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection("foodLocations")
          .doc(docId)
          .delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
      child: Card(
        child: DataTable(
          columnSpacing: 20,
          columns: const [
            DataColumn(label: Text("Name")),
            DataColumn(label: Text("Category")),
            DataColumn(label: Text("Address")),
            DataColumn(label: Text("Price Range")),
            DataColumn(label: Text("Actions")),
          ],
          rows: docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return DataRow(
              cells: [
                DataCell(Text(data["name"] as String? ?? "—")),
                DataCell(Text(data["category"] as String? ?? "—")),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: Text(
                      data["address"] as String? ?? "—",
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(Text(data["price_range"] as String? ?? "—")),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        tooltip: "Edit",
                        onPressed: () => showDialog(
                          context: context,
                          builder: (_) => _SpotFormDialog(
                            docId: doc.id,
                            existing: data,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: Colors.red,
                        ),
                        tooltip: "Delete",
                        onPressed: () => _confirmDelete(context, doc.id),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// CRUD FORM DIALOG — Create & Update
// ─────────────────────────────────────────────────────────
class _SpotFormDialog extends StatefulWidget {
  final String? docId;
  final Map<String, dynamic>? existing;

  const _SpotFormDialog({this.docId, this.existing});

  @override
  State<_SpotFormDialog> createState() => _SpotFormDialogState();
}

class _SpotFormDialogState extends State<_SpotFormDialog> {
  late final TextEditingController nameCtrl;
  late final TextEditingController categoryCtrl;
  late final TextEditingController addressCtrl;
  late final TextEditingController descCtrl;
  late final TextEditingController priceCtrl;
  late final TextEditingController imageCtrl;
  bool isSaving = false;

  bool get isEditing => widget.docId != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing ?? {};
    nameCtrl = TextEditingController(text: e["name"] as String? ?? "");
    categoryCtrl =
        TextEditingController(text: e["category"] as String? ?? "");
    addressCtrl =
        TextEditingController(text: e["address"] as String? ?? "");
    descCtrl =
        TextEditingController(text: e["description"] as String? ?? "");
    priceCtrl =
        TextEditingController(text: e["price_range"] as String? ?? "");
    imageCtrl =
        TextEditingController(text: e["image_url"] as String? ?? "");
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    categoryCtrl.dispose();
    addressCtrl.dispose();
    descCtrl.dispose();
    priceCtrl.dispose();
    imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name is required")),
      );
      return;
    }

    setState(() => isSaving = true);

    final payload = <String, dynamic>{
      "name": nameCtrl.text.trim(),
      "category": categoryCtrl.text.trim(),
      "address": addressCtrl.text.trim(),
      "description": descCtrl.text.trim(),
      "price_range": priceCtrl.text.trim(),
      "image_url": imageCtrl.text.trim(),
      "updated_at": FieldValue.serverTimestamp(),
    };

    try {
      if (isEditing) {
        await FirebaseFirestore.instance
            .collection("foodLocations")
            .doc(widget.docId)
            .update(payload);
      } else {
        payload["created_at"] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance
            .collection("foodLocations")
            .add(payload);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e")),
        );
      }
    }

    setState(() => isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return AlertDialog(
      title: Text(isEditing ? "Edit Food Spot" : "Add Food Spot"),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _FormField(
                ctrl: nameCtrl,
                label: "Name *",
                hint: "e.g. Claude's Kitchen",
              ),
              const SizedBox(height: 12),
              _FormField(
                ctrl: categoryCtrl,
                label: "Category",
                hint: "e.g. Filipino, BBQ",
              ),
              const SizedBox(height: 12),
              _FormField(
                ctrl: addressCtrl,
                label: "Address",
                hint: "e.g. Poblacion District",
              ),
              const SizedBox(height: 12),
              _FormField(
                ctrl: descCtrl,
                label: "Description",
                hint: "Short description...",
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              _FormField(
                ctrl: priceCtrl,
                label: "Price Range",
                hint: "e.g. ₱100–₱300",
              ),
              const SizedBox(height: 12),
              _FormField(
                ctrl: imageCtrl,
                label: "Image URL",
                hint: "https://...",
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: isSaving ? null : _save,
          child: isSaving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
              : Text(isEditing ? "Save Changes" : "Add Spot"),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// FORM FIELD HELPER
// ─────────────────────────────────────────────────────────
class _FormField extends StatelessWidget {
  final TextEditingController ctrl;
  final String label;
  final String hint;
  final int maxLines;

  const _FormField({
    required this.ctrl,
    required this.label,
    required this.hint,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// SHARED WIDGETS
// ─────────────────────────────────────────────────────────
class _SpotCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String docId;

  const _SpotCard({required this.data, required this.docId});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final name = data["name"] as String? ?? "Unnamed";
    final category = data["category"] as String? ?? "";
    final priceRange = data["price_range"] as String? ?? "";
    final address = data["address"] as String? ?? "";
    final imageUrl = data["image_url"] as String? ?? "";

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF18201C) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
            child: imageUrl.isNotEmpty
                ? Image.network(
                    imageUrl,
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _ImagePlaceholder(primary: primary),
                  )
                : _ImagePlaceholder(primary: primary),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (category.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          color: primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                if (address.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            address,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (priceRange.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      priceRange,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final Color primary;
  const _ImagePlaceholder({required this.primary});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      width: double.infinity,
      color: primary.withValues(alpha: 0.1),
      child: Icon(
        Icons.restaurant,
        color: primary.withValues(alpha: 0.4),
        size: 40,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[500], fontSize: 15),
          ),
        ],
      ),
    );
  }
}