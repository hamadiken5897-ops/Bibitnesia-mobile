import '../../features/marketplace/models/product.dart';

class CartItem {
  final String id;
  final String userId;
  final Product product;
  int quantity;

  CartItem({
    required this.id,
    required this.userId,
    required this.product,
    this.quantity = 1,
  });

  double get totalPrice => product.price * quantity;
}
