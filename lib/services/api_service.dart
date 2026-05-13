// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';

class ApiService {
  static const String baseUrl = 'https://task.itprojects.web.id';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // ==================== AUTH ====================

  // Simpan token ke secure storage
  static Future<void> saveToken(String token) async {
    await _storage.write(key: 'auth_token', value: token);
  }

  // Ambil token dari secure storage
  static Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  // Hapus token (logout)
  static Future<void> deleteToken() async {
    await _storage.delete(key: 'auth_token');
  }

  // Header standar dengan Bearer Token
  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ==================== LOGIN ====================
  static Future<Map<String, dynamic>> login(String nim) async {
    final url = Uri.parse('$baseUrl/api/auth/login');

    final response = await http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode({
        'username': nim,
        'password': nim,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final user = UserModel.fromJson(data['data']);
      await saveToken(user.token);
      return {'success': true, 'user': user};
    } else {
      return {
        'success': false,
        'message': data['message'] ?? 'Login gagal',
      };
    }
  }

  // ==================== PRODUK ====================

  // GET: Ambil semua draft produk milik user
  static Future<List<ProductModel>> getProducts() async {
    final url = Uri.parse('$baseUrl/api/products');
    final headers = await _authHeaders();

    final response = await http.get(url, headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['success'] == true) {
      final List productsJson = data['data']['products'];
      return productsJson.map((p) => ProductModel.fromJson(p)).toList();
    } else {
      throw Exception('Gagal memuat produk: ${data['message']}');
    }
  }

  // POST: Tambah draft produk baru
  static Future<Map<String, dynamic>> addProduct({
    required String name,
    required int price,
    required String description,
  }) async {
    final url = Uri.parse('$baseUrl/api/products');
    final headers = await _authHeaders();

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'name': name,
        'price': price,
        'description': description,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {'success': true};
    } else {
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal menambah produk',
      };
    }
  }

  // DELETE: Hapus produk (soft delete)
  static Future<Map<String, dynamic>> deleteProduct(int productId) async {
    final url = Uri.parse('$baseUrl/api/products/$productId');
    final headers = await _authHeaders();

    final response = await http.delete(url, headers: headers);
    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      return {'success': true};
    } else {
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal menghapus produk',
      };
    }
  }

  // ==================== SUBMIT TUGAS ====================
  static Future<Map<String, dynamic>> submitTugas({
    required String name,
    required int price,
    required String description,
    required String githubUrl,
  }) async {
    final url = Uri.parse('$baseUrl/api/products/submit');
    final headers = await _authHeaders();

    final response = await http.post(
      url,
      headers: headers,
      body: jsonEncode({
        'name': name,
        'price': price,
        'description': description,
        'github_url': githubUrl,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return {'success': true};
    } else {
      return {
        'success': false,
        'message': data['message'] ?? 'Gagal submit tugas',
      };
    }
  }
}