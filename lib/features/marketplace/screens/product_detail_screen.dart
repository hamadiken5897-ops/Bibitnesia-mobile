import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/cart_provider.dart';
import '../../../core/providers/favorites_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../cart/screens/cart_screen.dart';
import '../../cart/screens/checkout_screen.dart';
import '../../auth/screens/login_screen.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/models/cart_item.dart';
import '../models/product.dart';
import 'seller_profile_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _currentImageIndex = 0;
  int _quantity = 1;

  void _incrementQuantity() {
    setState(() {
      _quantity++;
    });
  }

  void _decrementQuantity() {
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  Future<bool> _checkLogin() async {
    final authService = AuthService();
    final isLoggedIn = await authService.isLoggedIn();
    if (!isLoggedIn) {
      if (!mounted) return false;
      final result = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
      return result == true;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> images = widget.product.images.isNotEmpty 
        ? widget.product.images 
        : [widget.product.image];

    double totalPrice = widget.product.price * _quantity;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Produk'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, size: 20),
            onPressed: () {},
          ),
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart_outlined, size: 20),
                    onPressed: () async {
                      if (await _checkLogin()) {
                        if (!context.mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const CartScreen()),
                        );
                      }
                    },
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Carousel with Favorite Button
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                CarouselSlider(
                  options: CarouselOptions(
                    height: 300.0,
                    viewportFraction: 1.0,
                    onPageChanged: (index, reason) {
                      setState(() {
                        _currentImageIndex = index;
                      });
                    },
                  ),
                  items: images.map((img) {
                    return Builder(
                      builder: (BuildContext context) {
                        return CachedNetworkImage(
                          imageUrl: img,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          placeholder: (context, url) => Container(
                            color: AppColors.background,
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
                Positioned(
                  bottom: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: images.asMap().entries.map((entry) {
                      return Container(
                        width: 8.0,
                        height: 8.0,
                        margin: const EdgeInsets.symmetric(horizontal: 4.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(_currentImageIndex == entry.key ? 0.9 : 0.4),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: Consumer<FavoritesProvider>(
                    builder: (context, favorites, child) {
                      final isFav = favorites.isFavorite(widget.product.id);
                      return Container(
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                          ]
                        ),
                        child: IconButton(
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: Colors.red,
                            size: 22,
                          ),
                          onPressed: () async {
                            if (await _checkLogin()) {
                              favorites.toggleFavorite(widget.product);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(isFav ? 'Dihapus dari favorit' : 'Ditambahkan ke favorit'),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // Product Info (Original Design Restored)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Rp ${widget.product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.product.rating} (${widget.product.reviewCount} Ulasan)',
                        style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.inventory_2_outlined, color: AppColors.textLight, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        'Stok: ${widget.product.stock}',
                        style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.local_offer_outlined, color: AppColors.textLight, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        widget.product.category,
                        style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Seller Info (Original Design Restored)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primaryLight.withOpacity(0.2),
                    foregroundColor: AppColors.primaryDark,
                    radius: 18,
                    backgroundImage: widget.product.sellerAvatar.startsWith('http') 
                        ? NetworkImage(widget.product.sellerAvatar) 
                        : null,
                    child: widget.product.sellerAvatar.startsWith('http') 
                        ? null 
                        : Text(widget.product.sellerAvatar, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.product.sellerName,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 12, color: AppColors.textLight),
                            const SizedBox(width: 4),
                            Text(
                              widget.product.location,
                              style: const TextStyle(fontSize: 11, color: AppColors.textLight),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 32,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SellerProfileScreen(
                              sellerId: widget.product.sellerId,
                              sellerName: widget.product.sellerName,
                              sellerAvatar: widget.product.sellerAvatar,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: const Text('Kunjungi Toko', style: TextStyle(color: AppColors.primary, fontSize: 11)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Description
            Container(
              color: Colors.white,
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Deskripsi Produk',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.description,
                    style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.textDark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Quantity & Total Price Box (Prettified)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Atur Jumlah Pesanan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Modern Quantity Counter
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            InkWell(
                              onTap: _decrementQuantity,
                              borderRadius: const BorderRadius.horizontal(left: Radius.circular(20)),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                child: Icon(Icons.remove, size: 16, color: _quantity > 1 ? AppColors.primary : Colors.grey),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text('$_quantity', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                            InkWell(
                              onTap: _incrementQuantity,
                              borderRadius: const BorderRadius.horizontal(right: Radius.circular(20)),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                child: const Icon(Icons.add, size: 16, color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Total Price Display
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Total Harga', style: TextStyle(fontSize: 11, color: AppColors.textLight)),
                          const SizedBox(height: 4),
                          Text(
                            'Rp ${totalPrice.toStringAsFixed(0)}',
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Daftar Ulasan
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Ulasan Pembeli', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      Text('Lihat Semua', style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (widget.product.reviews.isEmpty)
                    const Text('Belum ada ulasan untuk produk ini.', style: TextStyle(fontSize: 12, color: AppColors.textLight))
                  else
                    ...widget.product.reviews.map((review) {
                      return Column(
                        children: [
                          _buildReviewItem(review),
                          const Divider(height: 24),
                        ],
                      );
                    }).toList(),
                ],
              ),
            ),
            
            const SizedBox(height: 100), // padding for sticky bottom bar
          ],
        ),
      ),
      
      // Sticky Bottom Bar
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, -4),
              blurRadius: 10,
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Chat icon (restored)
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: const Icon(Icons.chat_outlined, color: AppColors.primary, size: 20),
                  onPressed: () async {
                    if (await _checkLogin()) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fitur chat akan segera hadir')),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 12),
              
              // Add to cart
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: () async {
                      if (await _checkLogin()) {
                        if (!context.mounted) return;
                        context.read<CartProvider>().addItem(widget.product, _quantity);
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            title: const Column(
                              children: [
                                Icon(Icons.check_circle, color: Colors.green, size: 48),
                                SizedBox(height: 16),
                                Text('Berhasil!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            content: const Text('Barang berhasil ditambahkan ke keranjang Anda.', textAlign: TextAlign.center),
                            actionsAlignment: MainAxisAlignment.center,
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Tutup', style: TextStyle(color: Colors.grey)),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Keranjang', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              
              // Buy Now
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (await _checkLogin()) {
                        final authService = AuthService();
                        final userStr = await authService.getLocalUser();
                        final isOwnProduct = userStr != null && userStr['id_user'] == widget.product.sellerId;
                        if (isOwnProduct) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Anda tidak bisa membeli produk Anda sendiri')),
                          );
                        } else {
                          if (!context.mounted) return;
                          // Navigasi ke CheckoutScreen dengan item tunggal (Beli Sekarang)
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CheckoutScreen(
                                isFromCart: false,
                                selectedItems: [
                                  CartItem(
                                    id: 'temp_checkout_id',
                                    userId: userStr?['id_user'] ?? '',
                                    product: widget.product, 
                                    quantity: 1
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: EdgeInsets.zero,
                    ),
                    child: const Text('Beli Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReviewItem(Review review) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Colors.grey[200],
          child: Text(review.reviewerName[0], style: const TextStyle(color: Colors.black54, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(review.reviewerName, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  Text(review.date, style: const TextStyle(fontSize: 10, color: AppColors.textLight)),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: List.generate(5, (index) {
                  return Icon(
                    Icons.star,
                    color: index < review.rating ? Colors.orange : Colors.grey[300],
                    size: 12,
                  );
                }),
              ),
              const SizedBox(height: 4),
              Text(
                review.comment,
                style: const TextStyle(fontSize: 11, color: AppColors.textDark),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
