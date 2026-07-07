import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobilebibitnesia/core/config/api_config.dart';

class CheckoutService {
  // Gunakan IP komputer lokal (Wi-Fi) untuk device fisik
  //static const String baseUrl = ApiConfig.baseUrl;
  static const String baseUrl = ApiConfig.baseUrl; //hotspot

  Future<Map<String, dynamic>> checkout({
    required List<Map<String, dynamic>> items,
    required String provinsi,
    required int ongkir,
    required String metode,
    required String alamat,
    required int isFromCart,
  }) async {
    final url = Uri.parse('$baseUrl/checkout');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) {
      throw Exception('Sesi telah berakhir, silakan login kembali');
    }

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'items': items,
          'provinsi': provinsi,
          'ongkir': ongkir,
          'metode': metode,
          'alamat': alamat,
          'is_from_cart': isFromCart,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'Gagal melakukan checkout: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan jaringan: $e');
    }
  }
}
