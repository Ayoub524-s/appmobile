import 'package:flutter/material.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  String selectedCategory = "Tous";
  String searchQuery = "";
  String selectedSort = "Aucun";
  int _scaleIndex = -1;

  RangeValues priceRange = const RangeValues(0, 500);

  final List<String> categories = [
    "Tous",
    "T-Shirts",
    "Shirts",
    "Jackets",
    "Accessories",
    "Chaussures",
    "Électronique",
  ];

  final List<Map<String, dynamic>> produits = [
    {
      "nom": "T-shirt homme",
      "prix": 120,
      "categorie": "T-Shirts",
      "image":
          "https://static.nike.com/a/images/t_web_pdp_535_v2/f_auto,u_126ab356-44d8-4a06-89b4-fcdcc8df0245,c_scale,fl_relative,w_1.0,h_1.0,fl_layer_apply/51cec23c-78c0-492b-ac00-3b8195c87461/M+J+DF+SPRT+JDN+SS+CREW.png",
      "description": "T-shirt coton de haute qualité",
      "isNew": true,
      "isHot": true,
      "soldOut": false,
      "isFavorite": false,
    },
    {
      "nom": "Chaussures de sport",
      "prix": 350,
      "categorie": "Chaussures",
      "image":
          "https://img.freepik.com/psd-premium/chaussures-baskets-sport-bleu-isoles-fond-transparent-png-psd_888962-1190.jpg",
      "description": "Confort et performance pour le sport",
      "isNew": false,
      "isHot": false,
      "soldOut": false,
      "isFavorite": false,
    },
    {
      "nom": "Montre élégante",
      "prix": 250,
      "categorie": "Accessories",
      "image":
          "https://png.pngtree.com/png-vector/20241030/ourlarge/pngtree-transparent-watch-elegant-png-image_14021451.png",
      "description": "Style moderne et résistant à l’eau",
      "isNew": true,
      "isHot": false,
      "soldOut": false,
      "isFavorite": false,
    },
    {
      "nom": "Casque Bluetooth",
      "prix": 180,
      "categorie": "Électronique",
      "image":
          "https://media.electroplanet.ma/media/catalog/product/cache/4ba182f8830f3062d1daaf27de459955/3/0/3044541-cb-31286_1.png",
      "description": "Son haute définition sans fil",
      "isNew": false,
      "isHot": false,
      "soldOut": true,
      "isFavorite": false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    // Filtrage par catégorie + recherche + prix
    final filteredProduits = produits.where((p) {
      final matchesCategory =
          selectedCategory == "Tous" || p['categorie'] == selectedCategory;
      final matchesSearch =
          p['nom'].toLowerCase().contains(searchQuery.toLowerCase());
      final matchesPrice =
          p['prix'] >= priceRange.start && p['prix'] <= priceRange.end;
      return matchesCategory && matchesSearch && matchesPrice;
    }).toList();

    // Tri
    if (selectedSort == "Prix ↑") {
      filteredProduits.sort((a, b) => a['prix'].compareTo(b['prix']));
    } else if (selectedSort == "Prix ↓") {
      filteredProduits.sort((a, b) => b['prix'].compareTo(a['prix']));
    } else if (selectedSort == "Nouveauté") {
      filteredProduits.sort((a, b) =>
          (b['isNew'] ? 1 : 0).compareTo(a['isNew'] ? 1 : 0));
    }

    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Products",
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal),
                  ),
                  CircleAvatar(
                    backgroundColor: Colors.teal,
                    child: const Icon(Icons.shopping_cart, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                decoration: InputDecoration(
                  hintText: "Search products...",
                  prefixIcon: Icon(Icons.search, color: Colors.teal.shade700),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none),
                ),
                onChanged: (value) => setState(() => searchQuery = value),
              ),
            ),

            const SizedBox(height: 12),

            // Categories horizontal
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                itemBuilder: (context, index) {
                  final cat = categories[index];
                  final isSelected = cat == selectedCategory;
                  return GestureDetector(
                    onTap: () => setState(() => selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.teal : Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight:
                                  isSelected ? FontWeight.bold : FontWeight.w500),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Sorting dropdown
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text("Sort by: ", style: TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: selectedSort,
                    items: ["Aucun", "Prix ↑", "Prix ↓", "Nouveauté"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (value) => setState(() => selectedSort = value!),
                  ),
                ],
              ),
            ),

            // Products grid
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: filteredProduits.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.65),
                  itemBuilder: (context, index) {
                    final p = filteredProduits[index];
                    return GestureDetector(
                      onTapDown: (_) => setState(() => _scaleIndex = index),
                      onTapUp: (_) => setState(() => _scaleIndex = -1),
                      onTap: () => showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(p['nom']),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.network(p['image'], height: 120),
                              const SizedBox(height: 8),
                              Text("${p['prix']} MAD",
                                  style: TextStyle(color: Colors.teal.shade700)),
                              const SizedBox(height: 8),
                              Text(p['description']),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.shopping_cart),
                                label: const Text("Add to Cart"),
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.teal.shade700),
                                onPressed: () {},
                              ),
                            ],
                          ),
                        ),
                      ),
                      child: AnimatedScale(
                        scale: _scaleIndex == index ? 1.05 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        child: Stack(
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [
                                  BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 6,
                                      offset: Offset(0, 3))
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(16)),
                                    child: Stack(
                                      children: [
                                        Image.network(
                                          p['image'],
                                          height: 140,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                        if (p['isNew'] == true)
                                          Positioned(
                                            top: 6,
                                            right: 6,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.green,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: const Text("NEW",
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12)),
                                            ),
                                          ),
                                        if (p['isHot'] == true)
                                          Positioned(
                                            top: 6,
                                            left: 6,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: Colors.orangeAccent,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: const Text("HOT",
                                                  style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12)),
                                            ),
                                          ),
                                        if (p['soldOut'] == true)
                                          Positioned.fill(
                                            child: Container(
                                              color: const Color.fromRGBO(
                                                  255, 255, 255, 0.6),
                                              child: const Center(
                                                child: Text(
                                                  "Sold out",
                                                  style: TextStyle(
                                                      color: Colors.red,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          p['nom'],
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14),
                                        ),
                                        const SizedBox(height: 4),
                                        Text("${p['prix']} MAD",
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: IconButton(
                                icon: Icon(
                                  p['isFavorite']
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => setState(
                                    () => p['isFavorite'] = !p['isFavorite']),
                              ),
                            ),
                            Positioned(
                              bottom: 10,
                              right: 10,
                              child: CircleAvatar(
                                backgroundColor: Colors.teal,
                                radius: 18,
                                child: const Icon(Icons.shopping_cart,
                                    color: Colors.white, size: 18),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
