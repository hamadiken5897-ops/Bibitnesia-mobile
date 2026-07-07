import 'package:mobilebibitnesia/core/config/api_config.dart';
class Review {
  final String reviewerName;
  final String comment;
  final double rating;
  final String date;

  Review({
    required this.reviewerName,
    required this.comment,
    required this.rating,
    required this.date,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      reviewerName: json['user'] != null ? json['user']['nama'] ?? 'Pengguna' : 'Pengguna',
      comment: json['komentar'] ?? '',
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) ?? 0.0 : 0.0,
      date: json['created_at'] != null ? json['created_at'].toString().split('T')[0] : '',
    );
  }
}

class Product {
  final String id;
  final String title;
  final double price;
  final String image;
  final List<String> images; // Added for multiple images
  final String category;
  final String sellerName;
  final String sellerId;
  final String sellerAvatar;
  final String location;
  final double rating;
  final int reviewCount;
  final int stock;
  final String description;
  final List<Review> reviews;

  Product({
    required this.id,
    required this.title,
    required this.price,
    required this.image,
    this.images = const [], // Default empty list
    required this.category,
    required this.sellerName,
    required this.sellerId,
    required this.sellerAvatar,
    required this.location,
    required this.rating,
    required this.reviewCount,
    required this.stock,
    required this.description,
    this.reviews = const [],
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Parsing images array if available
    List<String> productImages = [];
    if (json['gambar'] != null) {
      if (json['gambar'] is String) {
        productImages = [json['gambar']];
      } else if (json['gambar'] is List) {
        productImages = List<String>.from(json['gambar']);
      }
    }

    return Product(
      id: json['id_produk'] ?? json['id']?.toString() ?? '',
      title: json['nama_produk'] ?? '',
      price: json['harga'] != null ? double.tryParse(json['harga'].toString()) ?? 0.0 : 0.0,
      image: productImages.isNotEmpty ? '${ApiConfig.storageUrl}/' + productImages[0] : 'https://images.unsplash.com/photo-1550828520-4cb496926fc9?q=80&w=600&auto=format&fit=crop',
      images: productImages.map((img) => '${ApiConfig.storageUrl}/' + img).toList(),
      category: json['kategori'] ?? 'Lainnya',
      sellerName: json['penjual'] != null ? json['penjual']['nama_toko'] ?? json['penjual']['nama'] ?? 'Penjual' : 'Penjual',
      sellerId: json['id_user']?.toString() ?? '',
      sellerAvatar: json['penjual'] != null ? (json['penjual']['nama_toko'] ?? json['penjual']['nama'] ?? 'P')[0].toUpperCase() : 'P',
      location: json['lokasi'] ?? 'Lokasi tidak diketahui',
      rating: json['rating'] != null ? double.tryParse(json['rating'].toString()) ?? 0.0 : 0.0,
      reviewCount: json['ulasan_count'] ?? 0,
      stock: json['stok'] ?? json['stock'] ?? 0,
      description: json['deskripsi'] ?? '',
      reviews: json['ulasans'] != null ? (json['ulasans'] as List).map((i) => Review.fromJson(i)).toList() : [],
    );
  }
}

// Dummy data to show UI
final List<Product> mockProducts = [
  Product(
    id: 'PRD-001',
    title: 'Bibit Durian Musang King Kaki 3 Unggul',
    price: 150000,
    image: 'https://images.unsplash.com/photo-1550828520-4cb496926fc9?q=80&w=600&auto=format&fit=crop',
    category: 'Bibit Buah',
    sellerName: 'Agro Bibit',
    sellerId: '1',
    sellerAvatar: 'A',
    location: 'Jawa Timur',
    rating: 4.8,
    reviewCount: 120,
    stock: 50,
    description: 'Bibit durian musang king kaki 3 unggul asli dari penangkar terpercaya. Tinggi bibit 60-80cm, siap tanam, batang kokoh dan daun rimbun.',
  ),
  Product(
    id: 'PRD-002',
    title: 'Pupuk NPK Mutiara 16-16-16 1Kg',
    price: 35000,
    image: 'https://images.unsplash.com/photo-1628352081506-83c43123ed6d?q=80&w=600&auto=format&fit=crop',
    category: 'Pupuk',
    sellerName: 'Tani Makmur',
    sellerId: '2',
    sellerAvatar: 'T',
    location: 'Jawa Barat',
    rating: 4.9,
    reviewCount: 450,
    stock: 200,
    description: 'Pupuk NPK Mutiara berkualitas tinggi. Mempercepat pertumbuhan tunas dan akar, membuat tanaman lebih hijau dan sehat.',
  ),
  Product(
    id: 'PRD-003',
    title: 'Pot Hitam Tawon Ukuran 20',
    price: 5000,
    image: 'https://images.unsplash.com/photo-1485955900006-10f4d324d411?q=80&w=600&auto=format&fit=crop',
    category: 'Alat Tanam',
    sellerName: 'Kebun Kita',
    sellerId: '3',
    sellerAvatar: 'K',
    location: 'DKI Jakarta',
    rating: 4.7,
    reviewCount: 89,
    stock: 1000,
    description: 'Pot plastik tebal motif tawon ukuran 20cm, cocok untuk tanaman hias dan bibit buah kecil.',
  ),
  Product(
    id: 'PRD-004',
    title: 'Bibit Alpukat Miki Sambung Pucuk',
    price: 65000,
    image: 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?q=80&w=600&auto=format&fit=crop',
    category: 'Bibit Buah',
    sellerName: 'Hijau Daun',
    sellerId: '4',
    sellerAvatar: 'H',
    location: 'Banten',
    rating: 4.6,
    reviewCount: 230,
    stock: 25,
    description: 'Alpukat miki terkenal genjah, tahan serangan hama ulat dan memiliki daging buah yang tebal dan mentega.',
  ),
];
