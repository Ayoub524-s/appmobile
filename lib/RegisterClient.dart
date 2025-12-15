import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'services/auth_service.dart';
import 'main.dart';

class RegisterClient extends StatefulWidget {
  const RegisterClient({super.key});

  @override
  State<RegisterClient> createState() => _RegisterClientState();
}

class _RegisterClientState extends State<RegisterClient> {
  final AuthService _authService = AuthService();

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _localisationController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();

  String _completePhoneNumber = "";
  bool _isLoading = false;
  bool _passwordsMatch = true;

  void _checkPasswordsMatch() {
    setState(() {
      _passwordsMatch = _passwordController.text.trim() ==
          _confirmPasswordController.text.trim();
    });
  }

  bool get _isFormValid {
    return _nameController.text.trim().isNotEmpty &&
        _passwordController.text.trim().isNotEmpty &&
        _confirmPasswordController.text.trim().isNotEmpty &&
        _emailController.text.trim().isNotEmpty &&
        _cityController.text.trim().isNotEmpty &&
        _passwordsMatch;
  }

  // --- Enregistrer client ---
  Future<void> _registerClient() async {
    if (!_isFormValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("fill_required_fields".tr())),
      );
      return;
    }

    setState(() => _isLoading = true);

    final result = await _authService.registerClient(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      phone: _completePhoneNumber,
      street: _streetController.text.trim(),
      city: _cityController.text.trim(),
      localisation: _localisationController.text.trim(),
      company: _companyController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (result.containsKey('error')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['error'])),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("registration_success".tr())),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const MainNav()),
        (route) => false,
      );
    }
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
                const Icon(Icons.person_add, size: 60, color: Colors.blue),
                const SizedBox(height: 20),
                Text(
                  "create_account".tr(),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),

                IntlPhoneField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'phone_number'.tr(),
                    border: const OutlineInputBorder(),
                  ),
                  initialCountryCode: 'FR',
                  onChanged: (phone) => _completePhoneNumber = phone.completeNumber,
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    labelText: "email".tr(),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "full_name".tr(),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: _streetController,
                  decoration: InputDecoration(
                    labelText: "street".tr(),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: _cityController,
                  decoration: InputDecoration(
                    labelText: "city".tr(),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: _localisationController,
                  decoration: InputDecoration(
                    labelText: "localisation".tr(),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: _companyController,
                  decoration: InputDecoration(
                    labelText: "company".tr(),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  onChanged: (_) => _checkPasswordsMatch(),
                  decoration: InputDecoration(
                    labelText: "password".tr(),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                TextField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  onChanged: (_) => _checkPasswordsMatch(),
                  decoration: InputDecoration(
                    labelText: "confirm_password".tr(),
                    border: const OutlineInputBorder(),
                  ),
                ),
                if (!_passwordsMatch)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      "passwords_do_not_match".tr(),
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                const SizedBox(height: 20),

                _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _registerClient,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          backgroundColor: !_isFormValid ? Colors.grey : Colors.blue,
                        ),
                        child: Text(
                          "finish_registration".tr(),
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),

                const SizedBox(height: 15),

                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text(
                    "already_have_account".tr(),
                    style: const TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
