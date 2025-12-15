import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'main.dart';
import 'RegisterSupplier.dart';
import 'RegisterClient.dart';
import 'services/auth_service.dart'; // Assure-toi que AuthService est importé

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthService _authService = AuthService();

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _completePhoneNumber = "";
  bool _isLoading = false;
  String _selectedUserType = "client"; // client ou supplier

  Future<void> _login() async {
    if (_completePhoneNumber.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("enter_phone".tr())),
      );
      return;
    }

    String password = _passwordController.text.trim();
    if (password.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("enter_password".tr())),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Appel à ton API via AuthService
    var result = await _authService.login(
      phone: _completePhoneNumber,
      password: password,
      userType: _selectedUserType,
    );

    if (!mounted) return;

    if (result.containsKey('error')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['error'])),
      );
    } else {
      // Login réussi, tu peux récupérer token, userId etc.
      // Exemple: result['token'], result['user']
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNav()),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          PopupMenuButton<Locale>(
            icon: const Icon(Icons.language, color: Colors.blue),
            onSelected: (Locale locale) {
              context.setLocale(locale);
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: Locale('fr'), child: Text('Français')),
              const PopupMenuItem(value: Locale('en'), child: Text('English')),
              const PopupMenuItem(value: Locale('ar'), child: Text('العربية')),
            ],
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock, size: 60, color: Colors.blue),
                const SizedBox(height: 20),
                Text(
                  "login".tr(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // Champ numéro de téléphone
                IntlPhoneField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'phone_number'.tr(),
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.phone),
                  ),
                  initialCountryCode: 'FR',
                  onChanged: (phone) {
                    _completePhoneNumber = phone.completeNumber;
                  },
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 15),

                // Champ mot de passe
                TextField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                    labelText: "password".tr(),
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.lock),
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: 15),

                // Choix userType
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Login as: "),
                    DropdownButton<String>(
                      value: _selectedUserType,
                      items: const [
                        DropdownMenuItem(value: "client", child: Text("Client")),
                        DropdownMenuItem(value: "supplier", child: Text("Supplier")),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedUserType = value);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: Text(
                          "login".tr(),
                          style: const TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("no_account".tr()),
                    PopupMenuButton<String>(
                      child: const Text(
                        " Register ",
                        style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onSelected: (value) {
                        if (value == "client") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const RegisterClient()),
                          );
                        } else if (value == "supplier") {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const RegisterSupplier()),
                          );
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(
                          value: "client",
                          child: Text("Register Client"),
                        ),
                        const PopupMenuItem(
                          value: "supplier",
                          child: Text("Register Supplier"),
                        ),
                      ],
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
