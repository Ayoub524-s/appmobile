import 'package:flutter/material.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact Us"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Get in touch with us",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Email
            Row(
              children: const [
                Icon(Icons.email, color: Colors.teal),
                SizedBox(width: 10),
                Text("support@yourshop.com"),
              ],
            ),
            const SizedBox(height: 15),

            // Phone
            Row(
              children: const [
                Icon(Icons.phone, color: Colors.teal),
                SizedBox(width: 10),
                Text("+212 6 12 34 56 78"),
              ],
            ),
            const SizedBox(height: 15),

            // Address
            Row(
              children: const [
                Icon(Icons.location_on, color: Colors.teal),
                SizedBox(width: 10),
                Text("123 Rue Mohammed V, Casablanca, Maroc"),
              ],
            ),
            const SizedBox(height: 30),

            // Message form
            const Text(
              "Send us a message",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 10),

            TextField(
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Write your message here...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text("Your message has been sent ✅")),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 24,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text("Send Message"),
            ),
          ],
        ),
      ),
    );
  }
}
