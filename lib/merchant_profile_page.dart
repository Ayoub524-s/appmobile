import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MerchantProfilePage extends StatelessWidget {
  final String merchantId; // ID du fournisseur
  final String userId;     // ID du client connecté

  const MerchantProfilePage({
    super.key,
    required this.merchantId,
    required this.userId,
  });

  Future<void> _sendValidationRequest(
      BuildContext context, Map<String, dynamic> merchant) async {
    try {
      await FirebaseFirestore.instance.collection("validation_requests").add({
        "merchantId": merchant['id'],
        "merchantName": merchant['name'],
        "userId": userId,
        "status": "pending",
        "createdAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Votre demande a été envoyée à ${merchant['name']}"),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de l'envoi de la demande")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final merchantRef =
        FirebaseFirestore.instance.collection("commercants").doc(merchantId);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profil du fournisseur"),
        backgroundColor: Colors.teal,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: merchantRef.get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Fournisseur non trouvé"));
          }

          final merchant = snapshot.data!.data() as Map<String, dynamic>;
          final rating = merchant['rating'] ?? 0.0;

          return ListView(
            children: [
              // Image de couverture
              merchant['coverImage'] != null
                  ? Image.network(
                      merchant['coverImage'],
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      height: 180,
                      color: Colors.grey[300],
                      child: const Icon(Icons.store, size: 80, color: Colors.grey),
                    ),

              const SizedBox(height: 12),

              // Logo + Nom + Catégorie
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    merchant['image'] != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(40),
                            child: Image.network(
                              merchant['image'],
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: const Icon(Icons.store, size: 40, color: Colors.grey),
                          ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            merchant['name'] ?? '',
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            merchant['category'] ?? '',
                            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Adresse et horaires
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 20, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            merchant['address'] ?? 'Adresse non disponible',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 20, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          merchant['hours'] ?? 'Horaires non disponibles',
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Row(
                          children: List.generate(5, (index) {
                            final starColor = index < rating.floor()
                                ? Colors.amber
                                : (index < rating
                                    ? Colors.amber.withAlpha(100)
                                    : Colors.grey[300]);
                            return Icon(Icons.star, size: 16, color: starColor);
                          }),
                        ),
                        const SizedBox(width: 8),
                        Text(rating.toString(), style: const TextStyle(fontSize: 14)),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Bouton "Demander la validation"
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: ElevatedButton(
                  onPressed: () => _sendValidationRequest(context, merchant),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Demander la validation',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
