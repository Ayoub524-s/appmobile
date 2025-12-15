import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:easy_localization/easy_localization.dart';

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key});

  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final CollectionReference ordersRef =
      FirebaseFirestore.instance.collection('commandes');
  final currentUser = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return Center(child: Text("please_login_orders".tr()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("myOrders".tr()),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          indicatorColor: Colors.orange,
          tabs: [
            Tab(text: "orders_active".tr()),
            Tab(text: "orders_completed".tr()),
            Tab(text: "orders_cancelled".tr()),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildOrdersStream("en attente"),
          buildOrdersStream("livrée"),
          buildOrdersStream("annulée"),
        ],
      ),
    );
  }

  Widget buildOrdersStream(String statusFilter) {
    return StreamBuilder<QuerySnapshot>(
      stream: ordersRef
          .where('clientId', isEqualTo: currentUser!.uid)
          .where('statut', isEqualTo: statusFilter)
          .orderBy('dateCommande', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text("orders_error_loading".tr()));
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final ordersDocs = snapshot.data!.docs;
        if (ordersDocs.isEmpty) {
          return Center(child: Text("orders_empty".tr()));
        }

        return ListView.builder(
          itemCount: ordersDocs.length,
          itemBuilder: (context, index) {
            final doc = ordersDocs[index];
            final data = doc.data() as Map<String, dynamic>;

            final products = (data['produits'] as List<dynamic>? ?? []);
            int totalItems = products.fold<int>(
              0,
              (sum, item) => sum + ((item['quantity'] ?? 0) as int),
            );
            double totalPrice = (data['total'] ?? 0).toDouble();

            return Card(
              margin: const EdgeInsets.all(10),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      "https://cdn-icons-png.flaticon.com/512/743/743007.png",
                      width: 60,
                      height: 60,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${"order".tr()} ${data['id'] ?? doc.id}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                              "$totalItems ${"items".tr()} • ${totalPrice.toStringAsFixed(2)} ${"currency".tr()}"),
                          const SizedBox(height: 6),
                          Text(
                            statusFilter.tr(),
                            style: TextStyle(
                              color: statusFilter == "en attente"
                                  ? Colors.blue
                                  : statusFilter == "livrée"
                                      ? Colors.green
                                      : Colors.red,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextButton(
                            onPressed: () {
                              // Naviguer vers détails si tu veux
                            },
                            child: Text(
                              "view_details".tr(),
                              style:
                                  const TextStyle(color: Colors.deepOrange),
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
