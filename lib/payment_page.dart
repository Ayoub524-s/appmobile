import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentPage extends StatefulWidget {
  final List<Map<String, dynamic>> products;
  final double totalPrice;
  final String userId;

  const PaymentPage({
    super.key,
    required this.products,
    required this.totalPrice,
    required this.userId,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  int selectedPayment = 0; // 0 = Carte, 1 = PayPal
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController cardIdController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();
  final TextEditingController paypalEmailController = TextEditingController();

  @override
  void dispose() {
    cardNumberController.dispose();
    nameController.dispose();
    cardIdController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    paypalEmailController.dispose();
    super.dispose();
  }

  Widget paymentOption(int index, String asset) {
    bool isSelected = selectedPayment == index;
    return GestureDetector(
      onTap: () => setState(() => selectedPayment = index),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Image.asset(
          asset,
          width: 50,
          height: 50,
          errorBuilder: (_, __, ___) => const Icon(Icons.image, size: 50),
        ),
      ),
    );
  }

  Widget inputField(String label, TextEditingController controller,
      {String? placeholder, bool obscure = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            hintText: placeholder,
            border: const UnderlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget cardPreview() {
    if (selectedPayment != 0) return const SizedBox();
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16),
      padding: const EdgeInsets.all(20),
      height: 180,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [Colors.orangeAccent, Colors.lightBlueAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Align(
            alignment: Alignment.topRight,
            child: Icon(Icons.credit_card, color: Colors.white, size: 30),
          ),
          const Spacer(),
          Text(
            cardNumberController.text.isEmpty
                ? '1234 5678 1234 5678'
                : cardNumberController.text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                letterSpacing: 2,
                fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                nameController.text.isEmpty ? 'Nom' : nameController.text,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
              Text(
                cardIdController.text.isEmpty ? 'Type' : cardIdController.text,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                expiryController.text.isEmpty ? 'MM/YY' : expiryController.text,
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                cvvController.text.isEmpty ? 'CVV' : cvvController.text,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget productList() {
    return Column(
      children: widget.products.map((item) {
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: ListTile(
            leading: item['imageUrl'] != ""
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item['imageUrl'],
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.image, size: 50, color: Colors.teal),
                    ),
                  )
                : const Icon(Icons.image, size: 50, color: Colors.teal),
            title: Text(
              item['name'] ?? "Produit",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text("${item['price']} MAD x ${item['quantity']}"),
          ),
        );
      }).toList(),
    );
  }

  Widget cardForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        inputField("Numéro de carte (Nécessaire)", cardNumberController,
            placeholder: "1234 5678 1234 5678"),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
                child: inputField("Nom sur la carte (Nécessaire)", nameController,
                    placeholder: "Nom")),
            const SizedBox(width: 12),
            Expanded(
                child: inputField("Type de carte (Nécessaire)", cardIdController,
                    placeholder: "Visa/Mastercard")),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
                child: inputField(
                    "Date d'expiration (MM/YY) (Nécessaire)", expiryController,
                    placeholder: "07/29")),
            const SizedBox(width: 12),
            Expanded(
                child: inputField("CVV (Nécessaire)", cvvController,
                    placeholder: "123")),
          ],
        ),
      ],
    );
  }

  Widget paypalForm() {
    return inputField("Email PayPal (Nécessaire)", paypalEmailController,
        placeholder: "exemple@paypal.com");
  }

  // ---------- Sauvegarde paiement ----------
  Future<void> savePayment() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    Map<String, dynamic> paymentData = {
      'userId': widget.userId,
      'method': selectedPayment == 0 ? 'Card' : 'PayPal',
      'total': widget.totalPrice,
      'date': Timestamp.now(),
      'products': widget.products,
      'cardInfo': selectedPayment == 0
          ? {
              'number': cardNumberController.text,
              'name': nameController.text,
              'type': cardIdController.text,
              'expiry': expiryController.text,
              'cvv': cvvController.text,
            }
          : null,
      'paypalInfo': selectedPayment == 1
          ? {'email': paypalEmailController.text}
          : null,
    };

    await firestore.collection('payments').add(paymentData);
  }

  // ---------- Sauvegarde commande ----------
  Future<void> saveOrder() async {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    Map<String, dynamic> orderData = {
      'clientId': widget.userId,
      'produits': widget.products.map((item) {
        return {
          'produitId': item['docId'],
          'nom': item['name'],
          'quantité': item['quantity'],
          'prixUnitaire': item['price'],
        };
      }).toList(),
      'total': widget.totalPrice,
      'modeLivraison': "à domicile",
      'statut': "en attente",
      'dateCommande': Timestamp.now(),
      'adresseLivraison': "Adresse par défaut",
      'paiement': {
        'mode': selectedPayment == 0 ? "Carte" : "PayPal",
        'statut': "payé",
      },
    };

    await firestore.collection('commandes').add(orderData);
  }

  // ---------- Action bouton ----------
  void pay() async {
    await savePayment();
    await saveOrder();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(selectedPayment == 0
          ? "Paiement par carte effectué et commande enregistrée ✅"
          : "Paiement via PayPal effectué et commande enregistrée ✅")),
    );

    Future.delayed(const Duration(seconds: 2), () {
      Navigator.of(context).popUntil((route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Paiement"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            productList(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                paymentOption(0, "assets/images/card.png"),
                paymentOption(1, "assets/images/paypal.png"),
              ],
            ),
            cardPreview(),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),
              firstChild: cardForm(),
              secondChild: paypalForm(),
              crossFadeState: selectedPayment == 0
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
            ),
            const SizedBox(height: 20),
            Text(
              "Total à payer : ${widget.totalPrice.toStringAsFixed(2)} MAD",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: pay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "Payer",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
