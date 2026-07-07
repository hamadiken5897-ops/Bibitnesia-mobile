import 'package:flutter/material.dart';
import '../../features/marketplace/models/product.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../services/auth_service.dart';

class FavoritesProvider with ChangeNotifier {
  final Map<String, Product> _favoriteItems = {};
  bool _isLoading = false;

  Map<String, Product> get items => {..._favoriteItems};
  bool get isLoading => _isLoading;

  FavoritesProvider() {
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    final token = await AuthService().getToken();
    if (token == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${AuthService.baseUrl}/favorit'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          _favoriteItems.clear();
          for (var item in data['data']) {
            final product = Product.fromJson(item);
            _favoriteItems[product.id] = product;
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching favorites: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  bool isFavorite(String productId) {
    return _favoriteItems.containsKey(productId);
  }

  Future<void> toggleFavorite(Product product) async {
    // Optimistic update
    final isFav = isFavorite(product.id);
    if (isFav) {
      _favoriteItems.remove(product.id);
    } else {
      _favoriteItems.putIfAbsent(product.id, () => product);
    }
    notifyListeners();

    // API call
    final token = await AuthService().getToken();
    if (token == null) {
      // Revert if not logged in
      if (isFav) {
        _favoriteItems.putIfAbsent(product.id, () => product);
      } else {
        _favoriteItems.remove(product.id);
      }
      notifyListeners();
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('${AuthService.baseUrl}/favorit/toggle'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'produk_id': product.id}),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to toggle');
      }
    } catch (e) {
      // Revert on error
      if (isFav) {
        _favoriteItems.putIfAbsent(product.id, () => product);
      } else {
        _favoriteItems.remove(product.id);
      }
      notifyListeners();
    }
  }

  void clear() {
    _favoriteItems.clear();
    notifyListeners();
  }
}
