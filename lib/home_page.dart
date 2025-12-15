import 'package:flutter/material.dart';
import 'merchant_detail_page.dart';
import 'category_page.dart';

class HomePage extends StatefulWidget {
  final String userId;
  const HomePage({super.key, required this.userId});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String searchQuery = "";
  int _scaleIndex = -1;

  // 🔹 Données front-end simulées
  List<Map<String, dynamic>> categories = [
    {"id": "1", "name": "Electronics", "iconUrl": ""},
    {"id": "2", "name": "Fashion", "iconUrl": ""},
    {"id": "3", "name": "Sports", "iconUrl": ""},
    {"id": "4", "name": "Home", "iconUrl": ""},
  ];

  List<Map<String, dynamic>> merchants = [
    {
      "id": "m1",
      "name": "Super Electronics",
      "category": "Electronics",
      "image": "",
      "coverImage": "",
    },
    {
      "id": "m2",
      "name": "Fashion Hub",
      "category": "Fashion",
      "image": "",
      "coverImage": "",
    },
    {
      "id": "m3",
      "name": "Sports Center",
      "category": "Sports",
      "image": "",
      "coverImage": "",
    },
  ];

  List<Map<String, dynamic>> products = [
    {
      "id": "p1",
      "name": "Smartphone",
      "price": 2500,
      "imageUrl": "",
    },
    {
      "id": "p2",
      "name": "T-Shirt",
      "price": 200,
      "imageUrl": "",
    },
    {
      "id": "p3",
      "name": "Football",
      "price": 150,
      "imageUrl": "",
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Filtrage par recherche
    final filteredMerchants = merchants
        .where((m) =>
            m["name"].toLowerCase().contains(searchQuery.toLowerCase()))
        .toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER ---
            Padding(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'My App',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),
              ),
            ),

            // --- SEARCH BAR ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(30),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search merchant...',
                    prefixIcon: const Icon(Icons.search, color: Colors.teal),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (value) => setState(() => searchQuery = value),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // --- CATEGORIES ---
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CategoryPage(
                          categoryId: category["id"],
                          categoryName: category["name"],
                        ),
                      ),
                    ),
                    child: Container(
                      width: 90,
                      margin:
                          const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: Colors.teal.shade50,
                            child: category["iconUrl"].toString().isEmpty
                                ? const Icon(
                                    Icons.category,
                                    size: 28,
                                    color: Colors.teal,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            category["name"],
                            style: const TextStyle(fontSize: 12),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // --- MERCHANTS & PRODUCTS ---
            Expanded(
              child: ListView(
                children: [
                  // --- Merchants Section ---
                  if (filteredMerchants.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "Our Partners",
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: PageView.builder(
                        controller: PageController(viewportFraction: 0.8),
                        itemCount: filteredMerchants.length,
                        itemBuilder: (context, index) {
                          final store = filteredMerchants[index];
                          return GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    MerchantDetailPage(store: store),
                              ),
                            ),
                            child: TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 400),
                              tween: Tween(begin: 0.95, end: 1.0),
                              curve: Curves.easeOut,
                              builder: (context, scale, child) {
                                return Transform.scale(
                                  scale: scale,
                                  child: Card(
                                    elevation: 5,
                                    margin: const EdgeInsets.symmetric(horizontal: 6),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    shadowColor: Colors.teal.shade100,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                            color: Colors.grey[300],
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(16),
                                            gradient: const LinearGradient(
                                              colors: [
                                                Colors.black26,
                                                Colors.transparent
                                              ],
                                              begin: Alignment.bottomCenter,
                                              end: Alignment.topCenter,
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          left: 8,
                                          bottom: 8,
                                          child: Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 24,
                                                backgroundColor: Colors.teal.shade50,
                                                child: const Icon(Icons.store,
                                                    size: 24, color: Colors.teal),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                store["name"],
                                                style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // --- PRODUCTS Section ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "Some Products",
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 220,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        return GestureDetector(
                          onTapDown: (_) => setState(() => _scaleIndex = index),
                          onTapUp: (_) => setState(() => _scaleIndex = -1),
                          child: AnimatedScale(
                            scale: _scaleIndex == index ? 1.05 : 1.0,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                            child: Card(
                              elevation: 3,
                              margin: const EdgeInsets.only(right: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Container(
                                width: 160,
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12),
                                          color: Colors.grey[300],
                                        ),
                                        child: const Icon(Icons.shopping_bag,
                                            size: 40, color: Colors.teal),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      product['name'],
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                                    Text(
                                      "${product['price']} MAD",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 12,
                                          color: Colors.black54),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
