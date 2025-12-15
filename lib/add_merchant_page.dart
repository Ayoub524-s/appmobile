import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Champs produit
  final TextEditingController productNameController = TextEditingController();
  final TextEditingController productDescriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();

  // Champs fournisseur
  final TextEditingController supplierNameController = TextEditingController();
  final TextEditingController supplierDescriptionController = TextEditingController(); // Description fournisseur
  final TextEditingController scheduleController = TextEditingController(); // Horaire
  final TextEditingController contactPersonController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController paymentConditionsController = TextEditingController();
  final TextEditingController deliveryTimeController = TextEditingController();

  Future<void> saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      await _firestore.collection('products').add({
        'name': productNameController.text,
        'description': productDescriptionController.text,
        'price': double.tryParse(priceController.text) ?? 0,
        'quantity': int.tryParse(quantityController.text) ?? 0,
        'category': categoryController.text,
        'supplier': {
          'name': supplierNameController.text,
          'description': supplierDescriptionController.text,
          'schedule': scheduleController.text,
          'contactPerson': contactPersonController.text,
          'email': emailController.text,
          'phone': phoneController.text,
          'address': addressController.text,
          'paymentConditions': paymentConditionsController.text,
          'deliveryTime': deliveryTimeController.text,
        },
        'createdAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produit ajouté avec succès !')),
      );

      _formKey.currentState!.reset();
      productNameController.clear();
      productDescriptionController.clear();
      priceController.clear();
      quantityController.clear();
      categoryController.clear();
      supplierNameController.clear();
      supplierDescriptionController.clear();
      scheduleController.clear();
      contactPersonController.clear();
      emailController.clear();
      phoneController.clear();
      addressController.clear();
      paymentConditionsController.clear();
      deliveryTimeController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de l\'ajout : $e')),
      );
    }
  }

  @override
  void dispose() {
    productNameController.dispose();
    productDescriptionController.dispose();
    priceController.dispose();
    quantityController.dispose();
    categoryController.dispose();
    supplierNameController.dispose();
    supplierDescriptionController.dispose();
    scheduleController.dispose();
    contactPersonController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    paymentConditionsController.dispose();
    deliveryTimeController.dispose();
    super.dispose();
  }

  Widget buildTextField(String label, TextEditingController controller,
      {TextInputType keyboardType = TextInputType.text, bool requiredField = true}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: (value) {
        if (requiredField && (value == null || value.isEmpty)) {
          return 'Champ requis';
        }
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajouter un produit'), backgroundColor: Colors.teal),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Informations du produit', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 10),
              buildTextField('Nom du produit', productNameController),
              const SizedBox(height: 10),
              buildTextField('Description du produit', productDescriptionController),
              const SizedBox(height: 10),
              buildTextField('Prix', priceController, keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              buildTextField('Quantité', quantityController, keyboardType: TextInputType.number),
              const SizedBox(height: 10),
              buildTextField('Catégorie', categoryController),
              const SizedBox(height: 20),
              const Text('Informations du fournisseur', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 10),
              buildTextField('Nom du fournisseur', supplierNameController),
              const SizedBox(height: 10),
              buildTextField('Description du fournisseur', supplierDescriptionController),
              const SizedBox(height: 10),
              buildTextField('Horaire du fournisseur', scheduleController),
              const SizedBox(height: 10),
              buildTextField('Personne de contact', contactPersonController),
              const SizedBox(height: 10),
              buildTextField('Email', emailController, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 10),
              buildTextField('Numéro de téléphone', phoneController, keyboardType: TextInputType.phone),
              const SizedBox(height: 10),
              buildTextField('Adresse physique', addressController),
              const SizedBox(height: 10),
              buildTextField('Conditions de paiement (optionnel)', paymentConditionsController, requiredField: false),
              const SizedBox(height: 10),
              buildTextField('Délais de livraison (optionnel)', deliveryTimeController, requiredField: false),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: saveProduct,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Ajouter le produit', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
