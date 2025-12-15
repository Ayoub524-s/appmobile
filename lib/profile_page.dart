import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'my_orders_page.dart';
import 'shipping_address_page.dart';
import 'help_center_page.dart';
import 'login_page.dart';
import 'edit_profile_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  // 🔹 Données utilisateur front-end
  Map<String, dynamic> _userData = {
    "name": "John Doe",
    "email": "john.doe@example.com",
    "avatarUrl": null,
    "phone": "123-456-7890",
    "address": "123 Main St, City, Country",
  };

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  final MaterialColor primaryTeal = Colors.teal;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _logout() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _goToEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilePage(userData: _userData),
      ),
    ).then((updatedData) {
      if (updatedData != null) {
        setState(() {
          _userData = updatedData;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryTeal.shade50,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Stack(
          children: [
            // 🌈 Dégradé de fond
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    primaryTeal.shade100,
                    primaryTeal.shade200,
                    primaryTeal.shade400,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            Column(
              children: [
                const SizedBox(height: 70),

                // 🌟 Carte profil AGRANDIE
                AnimatedContainer(
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    gradient: LinearGradient(
                      colors: [
                        primaryTeal.shade600,
                        primaryTeal.shade400,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryTeal.withOpacity(0.4),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.white,
                        child: CircleAvatar(
                          radius: 55,
                          backgroundImage: _userData['avatarUrl'] != null
                              ? NetworkImage(_userData['avatarUrl'])
                              : null,
                          child: _userData['avatarUrl'] == null
                              ? Icon(Icons.person,
                                  size: 70, color: primaryTeal)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _userData['name'] ?? "User",
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _userData['email'] ?? "",
                        style:
                            const TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: _goToEditProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: primaryTeal,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 10,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 25, vertical: 12),
                        ),
                        icon: const Icon(Icons.edit, size: 20),
                        label: Text(
                          'editProfile'.tr(),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // 🧭 Menu stylé teal
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
                    decoration: BoxDecoration(
                      color: primaryTeal.shade50,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(35),
                        topRight: Radius.circular(35),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryTeal.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: ListView(
                      children: [
                        _menuCard(Icons.shopping_bag, 'My Orders', () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const MyOrdersPage()),
                          );
                        }),
                        _menuCard(Icons.location_on, 'Shipping Address', () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ShippingAddressPage()),
                          );
                        }),
                        _menuCard(Icons.help_outline, 'Help Center', () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const HelpCenterPage()),
                          );
                        }),
                        _menuCard(Icons.logout, 'Logout', _logout,
                            isLogout: true),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 🔹 Widget carte du menu
  Widget _menuCard(IconData icon, String title, VoidCallback onTap,
      {bool isLogout = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isLogout ? Colors.red.shade50 : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isLogout ? Colors.red.shade200 : Colors.teal.shade200,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.teal.withOpacity(0.08),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon,
                  color: isLogout ? Colors.red : Colors.teal.shade700, size: 26),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: isLogout ? FontWeight.bold : FontWeight.w600,
                    color: isLogout ? Colors.red.shade700 : Colors.teal.shade700,
                  ),
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.teal),
            ],
          ),
        ),
      ),
    );
  }
}
