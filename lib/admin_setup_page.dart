import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminSetupPage extends StatefulWidget {
  const AdminSetupPage({super.key});

  @override
  State<AdminSetupPage> createState() => _AdminSetupPageState();
}

class _AdminSetupPageState extends State<AdminSetupPage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  // Controllers pour Catégorie
  final TextEditingController _categoryNameController = TextEditingController();
  final TextEditingController _categoryIconController = TextEditingController();
  List<Map<String, String>> _subCategories = [];

  // Controllers pour Merchant
  final TextEditingController _merchantNameController = TextEditingController();
  final TextEditingController _merchantEmailController = TextEditingController();
  final TextEditingController _merchantPhoneController = TextEditingController();
  final TextEditingController _merchantAddressController = TextEditingController();
  final TextEditingController _merchantLogoController = TextEditingController();
  final TextEditingController _merchantCoverController = TextEditingController();

  String? _selectedCategoryForMerchant;
  List<String> _selectedSubCategoriesForMerchant = [];

  // ---------------------- AJOUT CATEGORIE ----------------------
  Future<void> addCategory() async {
    if (_categoryNameController.text.isEmpty) return;

    await firestore.collection('categories').add({
      'name': _categoryNameController.text,
      'icon': _categoryIconController.text,
      'subcategories': _subCategories,
    });

    _categoryNameController.clear();
    _categoryIconController.clear();
    setState(() {
      _subCategories = [];
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Catégorie ajoutée !")));
  }

  // ---------------------- AJOUT MERCHANT ----------------------
  Future<void> addMerchant() async {
    if (_merchantNameController.text.isEmpty ||
        _selectedCategoryForMerchant == null ||
        _selectedSubCategoriesForMerchant.isEmpty) return;

    await firestore.collection('commercants').add({
      'name': _merchantNameController.text,
      'email': _merchantEmailController.text,
      'phone': _merchantPhoneController.text,
      'address': _merchantAddressController.text,
      'categoryName': _selectedCategoryForMerchant,
      'subCategories': _selectedSubCategoriesForMerchant, // liste de sous-catégories
      'image': _merchantLogoController.text,
      'coverImage': _merchantCoverController.text,
    });

    _merchantNameController.clear();
    _merchantEmailController.clear();
    _merchantPhoneController.clear();
    _merchantAddressController.clear();
    _merchantLogoController.clear();
    _merchantCoverController.clear();
    setState(() {
      _selectedCategoryForMerchant = null;
      _selectedSubCategoriesForMerchant = [];
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Commerçant ajouté !")));
  }

  // ---------------------- UI ----------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Setup")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ----------------- SECTION AJOUT CATEGORIE -----------------
            const Text("Ajouter une Catégorie",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextField(
              controller: _categoryNameController,
              decoration: const InputDecoration(labelText: "Nom de catégorie"),
            ),
            TextField(
              controller: _categoryIconController,
              decoration: const InputDecoration(labelText: "Icône (URL)"),
            ),
            const SizedBox(height: 10),

            const Text("Sous-catégories :"),
            Column(
              children: _subCategories
                  .map((sub) => ListTile(
                        title: Text(sub['name'] ?? ''),
                        subtitle: Text(sub['icon'] ?? ''),
                      ))
                  .toList(),
            ),
            ElevatedButton(
              onPressed: () {
                final nameController = TextEditingController();
                final iconController = TextEditingController();
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text("Ajouter une sous-catégorie"),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: nameController,
                          decoration:
                              const InputDecoration(labelText: "Nom"),
                        ),
                        TextField(
                          controller: iconController,
                          decoration:
                              const InputDecoration(labelText: "Icône (URL)"),
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text("Annuler"),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _subCategories.add({
                              'name': nameController.text,
                              'icon': iconController.text,
                            });
                          });
                          Navigator.pop(context);
                        },
                        child: const Text("Ajouter"),
                      ),
                    ],
                  ),
                );
              },
              child: const Text("Ajouter une sous-catégorie"),
            ),
            ElevatedButton(
              onPressed: addCategory,
              child: const Text("Enregistrer la catégorie"),
            ),

            const Divider(height: 40),

            // ----------------- SECTION AJOUT MERCHANT -----------------
            const Text("Ajouter un Commerçant",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextField(
              controller: _merchantNameController,
              decoration: const InputDecoration(labelText: "Nom commerçant"),
            ),
            TextField(
              controller: _merchantEmailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: _merchantPhoneController,
              decoration: const InputDecoration(labelText: "Téléphone"),
            ),
            TextField(
              controller: _merchantAddressController,
              decoration: const InputDecoration(labelText: "Adresse"),
            ),

            // Choix catégorie
            StreamBuilder<QuerySnapshot>(
              stream: firestore.collection('categories').snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox();
                final categories = snapshot.data!.docs;
                return DropdownButton<String>(
                  value: _selectedCategoryForMerchant,
                  hint: const Text("Choisir une catégorie"),
                  isExpanded: true,
                  items: categories.map((doc) {
                    final name = doc['name'] as String;
                    return DropdownMenuItem(
                      value: name,
                      child: Text(name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCategoryForMerchant = val;
                      _selectedSubCategoriesForMerchant = [];
                    });
                  },
                );
              },
            ),

            // Choix multi sous-catégories
            if (_selectedCategoryForMerchant != null)
              StreamBuilder<QuerySnapshot>(
                stream: firestore
                    .collection('categories')
                    .where('name', isEqualTo: _selectedCategoryForMerchant)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const SizedBox();
                  }
                  final subcats =
                      snapshot.data!.docs.first['subcategories'] as List;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Choisir sous-catégories :",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      ...subcats.map((sub) {
                        final subName = sub['name'] as String;
                        return CheckboxListTile(
                          title: Text(subName),
                          value: _selectedSubCategoriesForMerchant
                              .contains(subName),
                          onChanged: (val) {
                            setState(() {
                              if (val == true) {
                                _selectedSubCategoriesForMerchant.add(subName);
                              } else {
                                _selectedSubCategoriesForMerchant
                                    .remove(subName);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ],
                  );
                },
              ),

            TextField(
              controller: _merchantLogoController,
              decoration: const InputDecoration(labelText: "Logo (URL)"),
            ),
            TextField(
              controller: _merchantCoverController,
              decoration: const InputDecoration(labelText: "Image de couverture (URL)"),
            ),
            ElevatedButton(
              onPressed: addMerchant,
              child: const Text("Enregistrer le commerçant"),
            ),
          ],
        ),
      ),
    );
  }
}