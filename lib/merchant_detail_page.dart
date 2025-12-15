import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MerchantDetailPage extends StatefulWidget {
  final Map<String, dynamic> store;

  const MerchantDetailPage({super.key, required this.store});

  @override
  State<MerchantDetailPage> createState() => _MerchantDetailPageState();
}

class _MerchantDetailPageState extends State<MerchantDetailPage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  List<String> supplierCategories = [];
  String? selectedCategory;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSupplierCategories();
  }

  Future<void> _loadSupplierCategories() async {
    try {
      final merchantId = widget.store["id"] ?? "";
      final doc =
          await firestore.collection("commercants").doc(merchantId).get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        final categories = data["supplierCategories"];

        setState(() {
          if (categories is List) {
            supplierCategories =
                List<String>.from(categories.map((e) => e.toString()));
          } else if (categories is String) {
            supplierCategories = [categories];
          }

          if (supplierCategories.isNotEmpty) {
            supplierCategories.insert(0, "Tous");
            selectedCategory = "Tous";
          }
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("Erreur lors du chargement des catégories: $e");
      setState(() => isLoading = false);
    }
  }

  Stream<QuerySnapshot> _getProducts(String? supplierCategory) {
    final merchantId = widget.store["id"] ?? "";
    var query = firestore
        .collection("products")
        .where("merchantId", isEqualTo: merchantId);

    if (supplierCategory != null &&
        supplierCategory.isNotEmpty &&
        supplierCategory != "Tous") {
      query = query.where("supplierCategories", isEqualTo: supplierCategory);
    }
    return query.snapshots();
  }

  /// --- AJOUT AU PANIER (corrigé pour CartPage) ---
  Future<void> _addToCart(Map<String, dynamic> product) async {
    final user = auth.currentUser;
    if (user == null) return;

    try {
      final cartRef = firestore.collection("cart");
      final productId = product["id"] ?? "";
      if (productId.isEmpty) return;

      // Vérifie si ce produit est déjà dans le panier
      final existing = await cartRef
          .where("clientId", isEqualTo: user.uid)
          .where("productId", isEqualTo: productId)
          .limit(1)
          .get();

      if (existing.docs.isNotEmpty) {
        // Incrémente la quantité
        final docId = existing.docs.first.id;
        final currentQuantity =
            (existing.docs.first.data()["quantity"] ?? 1) as int;
        await cartRef.doc(docId).update({"quantity": currentQuantity + 1});
      } else {
        // Ajoute un nouveau produit
        await cartRef.add({
          "clientId": user.uid,
          "productId": productId,
          "name": product["name"] ?? "",
          "price": product["price"] ?? 0,
          "quantity": 1,
          "imageUrl": product["imageUrl"] ?? "",
          "createdAt": FieldValue.serverTimestamp(),
        });
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.teal,
          content: Text("${product["name"]} ajouté au panier"),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      print("Erreur lors de l'ajout au panier: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.teal,
        title: Text(
          widget.store["name"] ?? "Commerçant",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : Column(
              children: [
                _buildHeader(),
                const SizedBox(height: 16),
                _buildMerchantInfo(),
                const SizedBox(height: 16),
                if (supplierCategories.isNotEmpty) _buildCategories(),
                const SizedBox(height: 16),
                Expanded(child: _buildProductGrid()),
              ],
            ),
    );
  }

  /// --- HEADER IMAGE + LOGO (À GAUCHE) ---
  Widget _buildHeader() {
    return Stack(
      children: [
        Image.network(
          widget.store["coverImage"] ?? "https://via.placeholder.com/600x250",
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
        Container(height: 200, color: Colors.black.withOpacity(0.3)),

        // Logo circulaire à gauche
        Positioned(
          left: 16,
          bottom: 16,
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                )
              ],
            ),
            child: CircleAvatar(
              radius: 46,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 42,
                backgroundColor: Colors.teal,
                child: CircleAvatar(
                  radius: 38,
                  backgroundImage: NetworkImage(
                    widget.store["image"] ?? "https://via.placeholder.com/80",
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// --- INFOS DU MARCHAND ---
  Widget _buildMerchantInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.store["name"] ?? "",
              style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildBadge("15% sur certains articles", Colors.redAccent),
              _buildBadge("25% avec Prime", Colors.teal),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 20,
            children: [
              _buildInfo("⭐ 88%"),
              _buildInfo("⏱ 25-35 min"),
              _buildInfo("🚚 Frais 1,00 MAD"),
            ],
          ),
        ],
      ),
    );
  }

  /// --- CATEGORIES ---
  Widget _buildCategories() {
    return SizedBox(
      height: 45,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: supplierCategories.length,
        itemBuilder: (context, index) {
          final cat = supplierCategories[index];
          final isSelected = selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => selectedCategory = cat),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Colors.teal : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? Colors.teal : Colors.grey.shade300,
                ),
              ),
              child: Center(
                child: Text(
                  cat,
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// --- GRID PRODUITS ---
  Widget _buildProductGrid() {
    return StreamBuilder<QuerySnapshot>(
      stream: _getProducts(selectedCategory),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.teal));
        }
        if (snapshot.hasError) {
          return Center(child: Text("Erreur: ${snapshot.error}"));
        }

        final products = snapshot.data!.docs;
        if (products.isEmpty) {
          return const Center(
            child: Text("Aucun produit disponible",
                style: TextStyle(color: Colors.grey)),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index].data() as Map<String, dynamic>;
              product["id"] = products[index].id; // ID Firestore
              return _buildProductItem(product);
            },
          ),
        );
      },
    );
  }

  /// --- UNE CARTE PRODUIT ---
  Widget _buildProductItem(Map<String, dynamic> product) {
    final originalPrice = product["originalPrice"]?.toDouble() ?? 0.0;
    final currentPrice = product["price"]?.toDouble() ?? 0.0;
    final hasDiscount = originalPrice > currentPrice;
    final discountPercent = hasDiscount
        ? ((originalPrice - currentPrice) / originalPrice * 100).round()
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          elevation: 3,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  product["imageUrl"] ?? "https://via.placeholder.com/150",
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              if (hasDiscount)
                Positioned(
                  top: 8,
                  left: 8,
                  child: _buildBadge("-$discountPercent%", Colors.redAccent,
                      small: true),
                ),

              Positioned(
                top: 8,
                right: 8,
                child: _buildBadge("Prime", Colors.teal, small: true),
              ),

              Positioned(
                bottom: 8,
                right: 8,
                child: InkWell(
                  onTap: () => _addToCart(product),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.teal,
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(6),
                    child: const Icon(Icons.add,
                        color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          product["name"] ?? "Sans nom",
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600, height: 1.2),
        ),
        const SizedBox(height: 2),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasDiscount)
              Text(
                "${originalPrice.toStringAsFixed(2)} MAD",
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            Row(
              children: [
                Text(
                  "${currentPrice.toStringAsFixed(2)} MAD",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
                if (hasDiscount)
                  Container(
                    margin: const EdgeInsets.only(left: 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.redAccent.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      "-${(originalPrice - currentPrice).toStringAsFixed(2)} MAD",
                      style: const TextStyle(
                        fontSize: 10,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBadge(String text, Color color, {bool small = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: small ? 6 : 10, vertical: small ? 3 : 4),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(6)),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.white,
          fontSize: small ? 10 : 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildInfo(String text) {
    return Text(text,
        style: const TextStyle(
            color: Colors.black54,
            fontSize: 13,
            fontWeight: FontWeight.w500));
  }
}
