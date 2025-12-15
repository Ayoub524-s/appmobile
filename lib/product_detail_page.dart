import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'favorites_service.dart'; // Ton service favoris

class ProductDetailPage extends StatefulWidget {
  final Map<String, dynamic> product;
  const ProductDetailPage({super.key, required this.product});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    isFavorite = FavoritesService.isFavorite(widget.product['id']);
  }

  Future<void> toggleFavorite() async {
    await FavoritesService.toggleFavorite(widget.product);
    setState(() {
      isFavorite = FavoritesService.isFavorite(widget.product['id']);
    });
  }

  Future<void> addToCart() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Veuillez vous connecter pour ajouter un produit au panier")),
      );
      return;
    }

    final cartRef = FirebaseFirestore.instance.collection('cart');

    // Utiliser un ID unique basé sur clientId + productId
    final docId = "${currentUser.uid}_${widget.product['id']}";
    final docRef = cartRef.doc(docId);

    final doc = await docRef.get();

    if (doc.exists) {
      // Si le produit est déjà dans le panier → on incrémente la quantité
      final currentQuantity = (doc['quantity'] ?? 1);
      await docRef.update({'quantity': currentQuantity + 1});
    } else {
      // Nouveau produit
      await docRef.set({
        'clientId': currentUser.uid,
        'productId': widget.product['id'],
        'name': widget.product['name'],
        'price': widget.product['price'],
        'imageUrl': widget.product['imageUrl'] ?? "",
        'quantity': 1,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Produit ajouté au panier")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: Text(product['name'] ?? ""),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.white,
            ),
            onPressed: toggleFavorite,
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image produit
            SizedBox(
              height: 300,
              width: double.infinity,
              child: Image.network(
                product['imageUrl'] ?? "",
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.image, size: 100, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 16),

            // Nom du produit
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                product['name'] ?? "",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),

            // Prix
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Text(
                "${(product['price'] ?? 0).toStringAsFixed(2)} MAD",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.teal,
                ),
              ),
            ),

            // Description
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                product['description'] ?? "Pas de description disponible",
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
            ),

            const SizedBox(height: 20),

            // Bouton Add to Cart
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: addToCart,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: const Text("Ajouter au panier"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(fontSize: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
