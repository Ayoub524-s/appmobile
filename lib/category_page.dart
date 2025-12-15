import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'merchant_detail_page.dart';

class CategoryPage extends StatefulWidget {
  final String categoryId;
  final String categoryName;

  const CategoryPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  String searchQuery = "";
  String selectedSubCategory = "";

  List<Map<String, dynamic>> merchants = [];
  List<Map<String, dynamic>> subCategories = [];

  @override
  void initState() {
    super.initState();
    fetchCategoryData();
  }

  Future<void> fetchCategoryData() async {
    final doc =
        await firestore.collection("categories").doc(widget.categoryId).get();
    if (!doc.exists) return;

    final data = doc.data()!;

    // --- Sous-catégories ---
    if (data["subcategories"] != null) {
      subCategories = List<Map<String, dynamic>>.from(
        (data["subcategories"] as List).map((s) {
          return {
            "name": s["name"]?.toString() ?? "",
            "iconUrl": s["iconUrl"]?.toString() ?? "",
          };
        }),
      );
    }

    // --- Commerçants ---
    final merchantSnap = await firestore
        .collection("commercants")
        .where("categoryName", isEqualTo: data["name"])
        .get();

    merchants = merchantSnap.docs.map((d) {
      final m = d.data();
      return {
        "id": d.id,
        "name": m["name"]?.toString() ?? "",
        "coverImage": m["coverImage"]?.toString() ?? "",
        "image": m["image"]?.toString() ?? "",
        "categoryName": m["categoryName"]?.toString() ?? "",
        "subCategories": List<String>.from(m["subCategories"] ?? []),
        "promotion": m["promotion"]?.toString() ?? "",
        "rating": (m["rating"] ?? 0),
        "votes": (m["votes"] ?? 0),
        "address": m["address"]?.toString() ?? "",
      };
    }).toList();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final filteredMerchants = merchants.where((m) {
      final matchSearch =
          m["name"].toLowerCase().contains(searchQuery.toLowerCase());
      final matchSubCategory = selectedSubCategory.isEmpty ||
          (m["subCategories"] as List).contains(selectedSubCategory);
      return matchSearch && matchSubCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          // --- Barre de recherche ---
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Rechercher dans ${widget.categoryName}",
                prefixIcon: const Icon(Icons.search, color: Colors.teal),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (val) => setState(() => searchQuery = val),
            ),
          ),

          // --- Sous-catégories ---
          if (subCategories.isNotEmpty)
            SizedBox(
              height: 90,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: subCategories.length,
                itemBuilder: (context, index) {
                  final sc = subCategories[index];
                  final isSelected = selectedSubCategory == sc["name"];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedSubCategory =
                            isSelected ? "" : sc["name"]; // toggle
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: isSelected
                                ? Colors.teal.withOpacity(0.2)
                                : Colors.grey[200],
                            backgroundImage: sc["iconUrl"].isNotEmpty
                                ? NetworkImage(sc["iconUrl"])
                                : null,
                            child: sc["iconUrl"].isEmpty
                                ? const Icon(Icons.category, color: Colors.teal)
                                : null,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            sc["name"],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: isSelected ? Colors.teal : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 10),

          // --- Liste des commerçants ---
          Expanded(
            child: filteredMerchants.isEmpty
                ? const Center(child: Text("Aucun commerçant trouvé"))
                : ListView.builder(
                    itemCount: filteredMerchants.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (context, index) {
                      final m = filteredMerchants[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MerchantDetailPage(store: m),
                            ),
                          );
                        },
                        child: _buildMerchantCard(m),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// ✅ Carte du commerçant style image envoyée
  Widget _buildMerchantCard(Map<String, dynamic> m) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            // --- Cover image plein écran horizontal ---
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: m["coverImage"].isNotEmpty
                  ? Image.network(
                      m["coverImage"],
                      height: 160,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 160,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.store,
                          color: Colors.teal, size: 50),
                    ),
            ),

            // --- Logo du commerçant (agrandi et ombré) ---
            if (m["image"].toString().isNotEmpty)
              Positioned(
                left: 12,
                bottom: 10,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.8),
                        blurRadius: 6,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 30, // agrandi
                    backgroundColor: Colors.white,
                    child: ClipOval(
                      child: Image.network(
                        m["image"],
                        height: 46,
                        width: 46,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),

            // --- Nom superposé dans la carte ---
            Positioned(
              left: 90,
              bottom: 14,
              child: Text(
                m["name"],
                style: const TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1.5),
                      blurRadius: 4,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // --- Adresse sous la carte ---
        if (m["address"].isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              m["address"],
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),

        const SizedBox(height: 14),
      ],
    );
  }
}
