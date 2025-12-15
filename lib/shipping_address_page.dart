import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

class ShippingAddressPage extends StatefulWidget {
  const ShippingAddressPage({super.key});

  @override
  State<ShippingAddressPage> createState() => _ShippingAddressPageState();
}

class _ShippingAddressPageState extends State<ShippingAddressPage> {
  List<Map<String, String>> addresses = [
    {
      "label": "address_home",
      "address": "123 Main Street, Apt 4B",
      "city": "New York",
      "state": "NY",
      "zip": "10001",
      "default": "true"
    },
    {
      "label": "address_office",
      "address": "45 Wall Street, Floor 5",
      "city": "New York",
      "state": "NY",
      "zip": "10005",
      "default": "false"
    },
  ];

  void showAddressForm({Map<String, String>? address, int? index}) {
    final labelController = TextEditingController(text: address?["label"] ?? "");
    final addressController =
        TextEditingController(text: address?["address"] ?? "");
    final cityController = TextEditingController(text: address?["city"] ?? "");
    final stateController = TextEditingController(text: address?["state"] ?? "");
    final zipController = TextEditingController(text: address?["zip"] ?? "");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          top: 20,
          left: 20,
          right: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  address == null
                      ? "address_add_address".tr()
                      : "editProfile".tr(),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.redAccent),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: labelController,
              decoration: InputDecoration(
                labelText: "address_label".tr(),
                prefixIcon: const Icon(Icons.label, color: Colors.teal),
              ),
            ),
            TextField(
              controller: addressController,
              decoration: InputDecoration(
                labelText: "address_full_address".tr(),
                prefixIcon: const Icon(Icons.location_on, color: Colors.teal),
              ),
            ),
            TextField(
              controller: cityController,
              decoration: InputDecoration(
                labelText: "address_city".tr(),
                prefixIcon: const Icon(Icons.location_city, color: Colors.teal),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: stateController,
                    decoration: InputDecoration(
                      labelText: "address_state".tr(),
                      prefixIcon: const Icon(Icons.map, color: Colors.teal),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: zipController,
                    decoration: InputDecoration(
                      labelText: "address_zip_code".tr(),
                      prefixIcon: const Icon(Icons.confirmation_num,
                          color: Colors.teal),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final newAddress = {
                  "label": labelController.text,
                  "address": addressController.text,
                  "city": cityController.text,
                  "state": stateController.text,
                  "zip": zipController.text,
                  "default": "false",
                };

                setState(() {
                  if (index == null) {
                    addresses.add(newAddress);
                  } else {
                    addresses[index] = newAddress;
                  }
                });

                Navigator.pop(context);
              },
              child: Text(
                address == null ? "address_add_address".tr() : "save".tr(),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void deleteAddress(int index) {
    setState(() {
      addresses.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("shippingAddress".tr()),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () => showAddressForm(),
          )
        ],
      ),
      body: ListView.builder(
        itemCount: addresses.length,
        itemBuilder: (context, index) {
          final address = addresses[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              leading: const Icon(Icons.location_on, color: Colors.teal),
              title: Row(
                children: [
                  Text(
                    (address["label"] ?? "").tr(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (address["default"] == "true")
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red[100],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "address_default".tr(),
                        style:
                            const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),
                ],
              ),
              subtitle: Text(
                "${address["address"]}, ${address["city"]}, ${address["state"]} ${address["zip"]}",
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.orangeAccent),
                    onPressed: () =>
                        showAddressForm(address: address, index: index),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent),
                    onPressed: () => deleteAddress(index),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
