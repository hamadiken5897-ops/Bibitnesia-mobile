import 'package:flutter/material.dart';
import '../models/cart_item.dart';
import '../../features/marketplace/models/product.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};
  final Set<String> _selectedItems = {};

  Map<String, CartItem> get items => {..._items};
  Set<String> get selectedItems => {..._selectedItems};

  int get itemCount => _items.length;
  
  bool get isAllSelected => _items.isNotEmpty && _selectedItems.length == _items.length;

  double get totalAmount {
    var total = 0.0;
    _items.forEach((key, cartItem) {
      if (_selectedItems.contains(key)) {
        total += cartItem.product.price * cartItem.quantity;
      }
    });
    return total;
  }

  void toggleSelection(String productId) {
    if (_selectedItems.contains(productId)) {
      _selectedItems.remove(productId);
    } else {
      _selectedItems.add(productId);
    }
    notifyListeners();
  }

  void toggleAllSelection() {
    if (isAllSelected) {
      _selectedItems.clear();
    } else {
      _selectedItems.addAll(_items.keys);
    }
    notifyListeners();
  }

  void addItem(Product product, int quantity) {
    if (_items.containsKey(product.id)) {
      // increase quantity
      _items.update(
        product.id,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          userId: existingCartItem.userId,
          product: existingCartItem.product,
          quantity: existingCartItem.quantity + quantity,
        ),
      );
    } else {
      // add new item
      _items.putIfAbsent(
        product.id,
        () => CartItem(
          id: DateTime.now().toString(), // dummy id for keranjang PK
          userId: 'USER-001', // dummy user
          product: product,
          quantity: quantity,
        ),
      );
      // Auto select newly added items
      _selectedItems.add(product.id);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.remove(productId);
    _selectedItems.remove(productId);
    notifyListeners();
  }

  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) {
      return;
    }
    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existingCartItem) => CartItem(
          id: existingCartItem.id,
          userId: existingCartItem.userId,
          product: existingCartItem.product,
          quantity: existingCartItem.quantity - 1,
        ),
      );
    }
    // Jika qty == 1, tidak dihapus otomatis. Penghapusan harus lewat tombol hapus/tong sampah.
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _selectedItems.clear();
    notifyListeners();
  }
}
