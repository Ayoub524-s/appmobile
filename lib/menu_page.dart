import 'package:flutter/material.dart';

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  
  final List<Map<String, dynamic>> categories = const [
    {
      'name': 'Électronique',
      'icon': Icons.electrical_services,
      'subCategories': [
        {'name': 'Téléphones', 'icon': Icons.phone_android},
        {'name': 'Ordinateurs', 'icon': Icons.computer},
        {'name': 'Accessoires', 'icon': Icons.headphones},
      ],
    },
    {
      'name': 'Mode & Accessoires',
      'icon': Icons.shopping_bag,
      'subCategories': [
        {'name': 'Vêtements', 'icon': Icons.checkroom},
        {'name': 'Chaussures', 'icon': Icons.shopping_cart},
        {'name': 'Sacs', 'icon': Icons.backpack},
      ],
    },
    {
      'name': 'Sports & Loisirs',
      'icon': Icons.sports,
      'subCategories': [
        {'name': 'Fitness', 'icon': Icons.fitness_center},
        {'name': 'Cyclisme', 'icon': Icons.directions_bike},
        {'name': 'Randonnée', 'icon': Icons.terrain},
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      body: ListView.builder(
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return ExpansionTile(
            leading: Icon(category['icon'], color: Colors.blue),
            title: Text(
              category['name'],
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            children: List.generate(
              category['subCategories'].length,
              (subIndex) {
                final subCategory = category['subCategories'][subIndex];
                return ListTile(
                  leading: Icon(subCategory['icon'], color: Colors.grey[700]),
                  title: Text(subCategory['name']),
                  onTap: () {
                  
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Clique sur ${subCategory['name']}')),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}
