import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../features/marketplace/models/product.dart';
import 'package:mobilebibitnesia/core/config/api_config.dart';

class ProductService {
  //static const String baseUrl = ApiConfig.baseUrl;
  static const String baseUrl = ApiConfig.baseUrl; //hotspot

  Future<List<Product>> getProducts({
    String? sellerId,
    String? search,
    String? lokasi,
  }) async {
    String urlString = '$baseUrl/produks';

    // Build query parameters
    List<String> queryParams = [];
    if (sellerId != null) queryParams.add('seller_id=$sellerId');
    if (search != null && search.isNotEmpty) queryParams.add('search=$search');
    if (lokasi != null && lokasi.isNotEmpty) queryParams.add('lokasi=$lokasi');

    if (queryParams.isNotEmpty) {
      urlString += '?${queryParams.join('&')}';
    }

    final url = Uri.parse(urlString);

    try {
      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> productsJson = data['data'];

          return productsJson.map((json) {
            // Mapping dari JSON API Laravel ke Model Product Flutter
            return Product(
              id: json['id_produk'].toString(), // ID produk
              title: json['nama_produk'] ?? 'Tanpa Nama',
              description: json['deskripsi'] ?? 'Deskripsi tidak tersedia',
              price: double.tryParse(json['harga'].toString()) ?? 0,
              image:
                  json['foto_produk1_url'] ??
                  'https://via.placeholder.com/150', // Gunakan foto url dari API
              images:
                  [
                    if (json['foto_produk1_url'] != null)
                      json['foto_produk1_url'],
                    if (json['foto_produk2_url'] != null)
                      json['foto_produk2_url'],
                    if (json['foto_produk3_url'] != null)
                      json['foto_produk3_url'],
                  ].isEmpty
                  ? ['https://via.placeholder.com/150']
                  : [
                      if (json['foto_produk1_url'] != null)
                        json['foto_produk1_url'],
                      if (json['foto_produk2_url'] != null)
                        json['foto_produk2_url'],
                      if (json['foto_produk3_url'] != null)
                        json['foto_produk3_url'],
                    ].cast<String>(),
              stock: json['stok'] ?? 0,
              sellerName: json['penjual'] != null
                  ? json['penjual']['nama_penjual'] ?? 'Toko'
                  : 'Toko',
              sellerId: json['penjual'] != null
                  ? json['penjual']['id_penjual'].toString()
                  : '0',
              sellerAvatar: json['penjual'] != null
                  ? (json['penjual']['user'] != null &&
                            json['penjual']['user']['profile_image'] != null
                        ? '${ApiConfig.storageUrl}/' +
                              json['penjual']['user']['profile_image']
                        : (json['penjual']['nama_penjual'] != null
                              ? json['penjual']['nama_penjual'][0]
                              : 'T'))
                  : 'T',
              category: json['kategori'] ?? 'Lainnya',
              location:
                  json['penjual'] != null && json['penjual']['provinsi'] != null
                  ? json['penjual']['provinsi']['nama_provinsi'] ?? 'Indonesia'
                  : 'Indonesia',
              rating: json['rating'] != null
                  ? double.tryParse(json['rating'].toString()) ?? 0.0
                  : 0.0,
              reviewCount: json['ulasan_count'] ?? 0,
              reviews: json['ulasans'] != null
                  ? (json['ulasans'] as List)
                        .map(
                          (u) => Review(
                            reviewerName: u['user'] != null
                                ? u['user']['nama'] ?? 'Pengguna'
                                : 'Pengguna',
                            comment: u['komentar'] ?? '',
                            rating:
                                double.tryParse(u['rating'].toString()) ?? 5.0,
                            date: u['created_at'] != null
                                ? u['created_at'].toString().split('T')[0]
                                : 'Baru saja',
                          ),
                        )
                        .toList()
                  : [],
            );
          }).toList();
        }
      }
      throw Exception('Gagal mengambil data produk');
    } catch (e) {
      throw Exception('Kesalahan jaringan: $e');
    }
  }

  Future<List<String>> getLokasi() async {
    final url = Uri.parse('$baseUrl/lokasi');

    try {
      final response = await http.get(
        url,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          final List<dynamic> lokasiJson = data['data'];
          return lokasiJson
              .map<String>((json) => json['nama_provinsi'].toString())
              .toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
