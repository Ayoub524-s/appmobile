import 'package:flutter/material.dart';
import 'contact_page.dart';


class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Help Center"),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Frequently Asked Questions",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          _faqItem(
            "How do I track my order?",
            "Go to 'My Orders' in your profile. You can see the status of each order there.",
          ),
          _faqItem(
            "How can I change my shipping address?",
            "In 'Profile > Shipping Address', you can update your saved addresses.",
          ),
          _faqItem(
            "What payment methods are accepted?",
            "We currently accept credit cards, PayPal, and cash on delivery.",
          ),
          _faqItem(
            "How do I contact customer support?",
            "You can email us at support@yourshop.com or call +212 6 12 34 56 78.",
          ),

          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactPage()),
              );
            },
            icon: const Icon(Icons.support_agent),
            label: const Text("Contact Support"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),

        ],
      ),
    );
  }

  Widget _faqItem(String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            answer,
            style: const TextStyle(color: Colors.black87),
          ),
        ),
      ],
    );
  }
}
