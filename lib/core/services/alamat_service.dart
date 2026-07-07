import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobilebibitnesia/core/config/api_config.dart';

class AlamatService {
  //static const String baseUrl = ApiConfig.baseUrl;
  static const String baseUrl = ApiConfig.baseUrl; //hotspot

  Future<List<dynamic>> getAlamat() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) throw Exception('Silakan login kembali');

    final response = await http.get(
      Uri.parse('$baseUrl/alamat'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return jsonResponse['data'] ?? [];
    } else {
      throw Exception('Gagal mengambil data alamat');
    }
  }

  Future<List<dynamic>> getProvinsi() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token == null) throw Exception('Silakan login kembali');

    final response = await http.get(
      Uri.parse('$baseUrl/provinsi'),
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      return jsonResponse['data'] ?? [];
    } else {
      throw Exception('Gagal mengambil data provinsi');
    }
  }
}
