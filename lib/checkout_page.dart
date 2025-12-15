import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'order_confirmation_page.dart';

class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  const CheckoutPage({super.key, required this.cartItems});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  String _paymentMode = "à la livraison";
  bool _isLoading = false;

  double get totalPrice {
    return widget.cartItems.fold(
      0.0,
      (total, item) =>
          total + ((item['price'] ?? 0).toDouble() * ((item['quantity'] ?? 1) as int)),
    );
  }

  Future<void> _placeOrder() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final ordersRef = FirebaseFirestore.instance.collection('commandes');
      final orderDoc = ordersRef.doc();

      // ✅ Préparer les produits avec null-safety
      final productsForOrder = widget.cartItems.map((item) {
        return {
          'productId': item['id']?.toString() ?? "",
          'name': item['name']?.toString() ?? "Produit",
          'price': (item['price'] ?? 0).toDouble(),
          'quantity': (item['quantity'] ?? 1) as int,
          'imageUrl': item['imageUrl']?.toString() ?? "",
        };
      }).toList();

      // ✅ Créer la commande
      await orderDoc.set({
        "id": orderDoc.id,
        "clientId": currentUser.uid,
        "produits": productsForOrder,
        "total": totalPrice,
        "statut": "en attente",
        "dateCommande": FieldValue.serverTimestamp(),
        "adresseLivraison": _addressController.text,
        "paiement": {
          "mode": _paymentMode,
          "statut": _paymentMode == "en ligne" ? "payé" : "en attente",
        },
      });

      // ✅ Supprimer le panier
      final cartRef = FirebaseFirestore.instance.collection('cart');
      final snapshot =
          await cartRef.where('clientId', isEqualTo: currentUser.uid).get();
      final batch = FirebaseFirestore.instance.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // ✅ Aller à la confirmation
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => OrderConfirmationPage(
            orderId: orderDoc.id,
            totalPrice: totalPrice,
            products: productsForOrder,
            userId: currentUser.uid,
          ),
        ),
        (route) => false,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors de la commande : $e")),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Checkout"),
        backgroundColor: Colors.teal,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        children: [
                          const Text(
                            "Adresse de livraison",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: "Entrez votre adresse",
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Veuillez entrer une adresse";
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "Mode de paiement",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            initialValue: _paymentMode,
                            items: const [
                              DropdownMenuItem(
                                  value: "à la livraison",
                                  child: Text("À la livraison")),
                              DropdownMenuItem(
                                  value: "en ligne", child: Text("En ligne")),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _paymentMode = value);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "Produits",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          ...widget.cartItems.map((item) {
                            final name = item['name']?.toString() ?? "Produit";
                            final imageUrl =
                                item['imageUrl']?.toString() ?? "";
                            final quantity = (item['quantity'] ?? 1) as int;
                            final price = (item['price'] ?? 0).toDouble();

                            return ListTile(
                              leading: imageUrl.isNotEmpty
                                  ? Image.network(
                                      imageUrl,
                                      width: 50,
                                      height: 50,
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(Icons.image,
                                      size: 40, color: Colors.teal),
                              title: Text(name),
                              subtitle:
                                  Text("$quantity x ${price.toStringAsFixed(2)} MAD"),
                              trailing: Text(
                                "${(price * quantity).toStringAsFixed(2)} MAD",
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            );
                          })
                        ],
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total :",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          "${totalPrice.toStringAsFixed(2)} MAD",
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _placeOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text(
                          "Confirmer la commande",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
    );
  }
}
