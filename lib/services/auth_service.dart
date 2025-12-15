import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  final String baseUrl = 'http://localhost:3000/api/v1';

  // ===================== OTP =====================
  Future<Map<String, dynamic>> generateOtp(String phoneNumber) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/generate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone_number': phoneNumber}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'error': jsonDecode(response.body)['message'] ?? 'Erreur'};
      }
    } catch (e) {
      return {'error': 'Erreur serveur: $e'};
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String phoneNumber, String otp) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/verify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone_number': phoneNumber, 'otp': otp}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'error': jsonDecode(response.body)['message'] ?? 'OTP invalide'};
      }
    } catch (e) {
      return {'error': 'Erreur serveur: $e'};
    }
  }

  // ===================== REGISTER CLIENT =====================
  Future<Map<String, dynamic>> registerClient({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? street,
    required String city,
    String? localisation,
    String? company,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register/client'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'password': password,
          'phone': phone,
          'address': {
            'street': street ?? '',
            'city': city,
            'localisation': localisation ?? '',
          },
          'company': company ?? '',
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        return {'error': jsonDecode(response.body)['error'] ?? 'Erreur lors de l\'enregistrement'};
      }
    } catch (e) {
      return {'error': 'Erreur serveur: $e'};
    }
  }

  // ===================== REGISTER SUPPLIER =====================
  Future<Map<String, dynamic>> registerSupplier(Map<String, dynamic> body) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register/supplier'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        return {'error': jsonDecode(response.body)['error'] ?? 'Erreur lors de l\'enregistrement'};
      }
    } catch (e) {
      return {'error': 'Erreur serveur: $e'};
    }
  }

  // ===================== LOGIN =====================
  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
    required String userType, // "supplier" ou "client"
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'phone_number': phone,
          'password': password,
          'userType': userType,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'error': jsonDecode(response.body)['error'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'error': 'Erreur serveur: $e'};
    }
  }

  // ===================== GENERATE SUPPLIER TOKEN (DEV ONLY) =====================
  Future<Map<String, dynamic>> generateSupplierToken(String supplierId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/token/generate'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'supplier_id': supplierId}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'error': jsonDecode(response.body)['error'] ?? 'Erreur lors de la génération du token'};
      }
    } catch (e) {
      return {'error': 'Erreur serveur: $e'};
    }
  }
}
