import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'services/auth_service.dart';
import 'login_page.dart'; // Assure-toi d'avoir une page Login

class RegisterSupplier extends StatefulWidget {
  const RegisterSupplier({super.key});

  @override
  State<RegisterSupplier> createState() => _RegisterSupplierState();
}

class _RegisterSupplierState extends State<RegisterSupplier> {
  final AuthService _authService = AuthService();

  // --- Controllers ---
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _storeNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _activityController = TextEditingController();
  final TextEditingController _subActivityController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _localisationController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _passwordsMatch = true;
  String _completePhoneNumber = "";

  // --- Check password match ---
  void _checkPasswordsMatch() {
    setState(() {
      _passwordsMatch =
          _passwordController.text.trim() == _confirmPasswordController.text.trim();
    });
  }

  bool get _isFormValid {
    return _storeNameController.text.trim().isNotEmpty &&
        _emailController.text.trim().isNotEmpty &&
        _activityController.text.trim().isNotEmpty &&
        _passwordController.text.trim().isNotEmpty &&
        _confirmPasswordController.text.trim().isNotEmpty &&
        _passwordsMatch &&
        _completePhoneNumber.isNotEmpty;
  }

  // --- Register Supplier ---
  Future<void> _registerSupplier() async {
    if (!_isFormValid) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("fill_required_fields".tr())));
      return;
    }

    setState(() => _isLoading = true);

    final body = {
      "store_name": _storeNameController.text.trim(),
      "phone_number": _completePhoneNumber,
      "email": _emailController.text.trim(),
      "password": _passwordController.text.trim(),
      "activity": _activityController.text.trim(),
      "sub_activity": _subActivityController.text.trim(),
      "address": {
        "street": _streetController.text.trim(),
        "city": _cityController.text.trim(),
        "localisation": _localisationController.text.trim(),
      }
    };

    final result = await _authService.registerSupplier(body);
    setState(() => _isLoading = false);

    if (result['error'] != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(result['error'])));
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("registration_success".tr())));
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const LoginPage()),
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
            onSelected: (locale) => context.setLocale(locale),
            itemBuilder: (_) => const [
              PopupMenuItem(value: Locale('fr'), child: Text('Français')),
              PopupMenuItem(value: Locale('en'), child: Text('English')),
              PopupMenuItem(value: Locale('ar'), child: Text('العربية')),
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
                  spreadRadius: 2
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.store, size: 60, color: Colors.blue),
                const SizedBox(height: 20),
                Text(
                  "create_supplier_account".tr(),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 20),

                IntlPhoneField(
                  controller: _phoneController,
                  decoration: InputDecoration(
                    labelText: 'phone_number'.tr(), 
                    border: const OutlineInputBorder()
                  ),
                  initialCountryCode: 'FR',
                  onChanged: (phone) => _completePhoneNumber = phone.completeNumber,
                ),
                const SizedBox(height: 10),
                TextField(controller: _storeNameController, decoration: InputDecoration(labelText: "store_name".tr(), border: const OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _emailController, decoration: InputDecoration(labelText: "email".tr(), border: const OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _activityController, decoration: InputDecoration(labelText: "activity".tr(), border: const OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _subActivityController, decoration: InputDecoration(labelText: "sub_activity".tr(), border: const OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _streetController, decoration: InputDecoration(labelText: "street".tr(), border: const OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _cityController, decoration: InputDecoration(labelText: "city".tr(), border: const OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(controller: _localisationController, decoration: InputDecoration(labelText: "localisation".tr(), border: const OutlineInputBorder())),
                const SizedBox(height: 10),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  onChanged: (_) => _checkPasswordsMatch(),
                  decoration: InputDecoration(labelText: "password".tr(), border: const OutlineInputBorder()),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  onChanged: (_) => _checkPasswordsMatch(),
                  decoration: InputDecoration(labelText: "confirm_password".tr(), border: const OutlineInputBorder()),
                ),
                if (!_passwordsMatch)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text("passwords_do_not_match".tr(), style: const TextStyle(color: Colors.red)),
                  ),
                const SizedBox(height: 20),

                _isLoading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: _isFormValid ? _registerSupplier : null,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        backgroundColor: Colors.blue,
                      ),
                      child: Text("finish_registration".tr(), style: const TextStyle(fontSize: 18)),
                    ),
                const SizedBox(height: 15),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("already_have_account".tr(), style: const TextStyle(color: Colors.blue))
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
