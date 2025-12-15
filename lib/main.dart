import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';

import 'home_page.dart';
import 'products_page.dart' as products;
import 'cart_page.dart' as cart;
import 'profile_page.dart';
import 'login_page.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await EasyLocalization.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool("isDarkMode") ?? false;

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('fr'), Locale('en'), Locale('ar')],
      path: 'assets/lang',
      fallbackLocale: const Locale('fr'),
      child: MyApp(isDark: isDark),
    ),
  );
}

class MyApp extends StatefulWidget {
  final bool isDark;
  const MyApp({super.key, required this.isDark});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.isDark ? ThemeMode.dark : ThemeMode.light;
  }

  void _toggleTheme(bool isDark) async {
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool("isDarkMode", isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Marketplace App',
      theme: ThemeData.light(useMaterial3: true),
      darkTheme: ThemeData.dark(useMaterial3: true),
      themeMode: _themeMode,
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,

      // 🔥 Login -> MainNav automatique
      home: AuthGate(onThemeChanged: _toggleTheme),
    );
  }
}

// ----------------------------------------------------
// 🔥 AuthGate : montre LoginPage si pas connecté
//               et MainNav si connecté
// ----------------------------------------------------

class AuthGate extends StatelessWidget {
  final ValueChanged<bool>? onThemeChanged;
  const AuthGate({super.key, this.onThemeChanged});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData) {
          return const LoginPage(); // ➤ affiche Login
        }

        return MainNav(onThemeChanged: onThemeChanged); // ➤ affiche app
      },
    );
  }
}

// ----------------------------------------------------
// Navigation principale (inchangée)
// ----------------------------------------------------

class MainNav extends StatefulWidget {
  final ValueChanged<bool>? onThemeChanged;
  const MainNav({super.key, this.onThemeChanged});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(userId: FirebaseAuth.instance.currentUser?.uid ?? ''),
      const products.ProductsPage(),
      const cart.CartPage(),
      const ProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.teal,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home), label: 'home'.tr()),
          BottomNavigationBarItem(
              icon: const Icon(Icons.storefront), label: 'products'.tr()),
          BottomNavigationBarItem(
              icon: const Icon(Icons.shopping_cart), label: 'cart'.tr()),
          BottomNavigationBarItem(
              icon: const Icon(Icons.person), label: 'profile'.tr()),
        ],
      ),
    );
  }
}
