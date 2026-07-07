import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import '../../main_navigation.dart';
import 'order_detail_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../history/screens/history_screen.dart'; 
import 'package:mobilebibitnesia/core/config/api_config.dart';

class OrdersScreen extends StatefulWidget {
  final int initialIndex;
  const OrdersScreen({super.key, this.initialIndex = 0});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<dynamic> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this, initialIndex: widget.initialIndex);
    _fetchOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    final token = await AuthService().getToken();
    if (token == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await http.get(
        Uri.parse('${AuthService.baseUrl}/pesanan'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && mounted) {
          setState(() {
            _orders = data['data'];
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<dynamic> _getOrdersByTab(int tabIndex) {
    return _orders.where((order) {
      final status = (order['status_pesanan'] ?? '').toString().trim().toLowerCase();
      switch (tabIndex) {
        case 0: // Belum Bayar
          return status == 'menunggu pembayaran';
        case 1: // Menunggu Konfirmasi
          return status == 'menunggu konfirmasi' || status == 'menunggu konfirmasi penjual';
        case 2: // Dikemas
          return status == 'pesanan sedang diproses' || 
                 status == 'menunggu penjemputan kurir' ||
                 status == 'sedang dikemas';
        case 3: // Dikirim
          return status == 'pesanan dalam pengiriman' || 
                 status == 'sampai tujuan' ||
                 status == 'dikirim';
        case 4: // Selesai
          return status == 'pesanan selesai' || 
                 status == 'selesai';
        case 5: // Dibatalkan
          return status == 'dibatalkan' || status == 'batal';
        default:
          return false;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Belum Bayar'),
            Tab(text: 'Menunggu Konfirmasi'),
            Tab(text: 'Dikemas'),
            Tab(text: 'Dikirim'),
            Tab(text: 'Selesai'),
            Tab(text: 'Dibatalkan'),
          ],
        ),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : TabBarView(
            controller: _tabController,
            children: [
              _OrderListView(orders: _getOrdersByTab(0), emptyIcon: Icons.account_balance_wallet_outlined, emptyMessage: 'Belum ada pesanan yang perlu dibayar', onRefresh: _fetchOrders),
              _OrderListView(orders: _getOrdersByTab(1), emptyIcon: Icons.hourglass_empty, emptyMessage: 'Belum ada pesanan yang menunggu konfirmasi', onRefresh: _fetchOrders),
              _OrderListView(orders: _getOrdersByTab(2), emptyIcon: Icons.inventory_2_outlined, emptyMessage: 'Belum ada pesanan yang sedang dikemas', onRefresh: _fetchOrders),
              _OrderListView(orders: _getOrdersByTab(3), emptyIcon: Icons.local_shipping_outlined, emptyMessage: 'Belum ada pesanan yang sedang dikirim', onRefresh: _fetchOrders),
              _OrderListView(orders: _getOrdersByTab(4), emptyIcon: Icons.check_circle_outline, emptyMessage: 'Belum ada pesanan yang selesai', onRefresh: _fetchOrders),
              _OrderListView(orders: _getOrdersByTab(5), emptyIcon: Icons.cancel_outlined, emptyMessage: 'Tidak ada pesanan yang dibatalkan', onRefresh: _fetchOrders),
            ],
          ),
    );
  }
}

class _OrderListView extends StatelessWidget {
  final List<dynamic> orders;
  final IconData emptyIcon;
  final String emptyMessage;
  final VoidCallback onRefresh;

  const _OrderListView({
    required this.orders,
    required this.emptyIcon,
    required this.emptyMessage,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(emptyIcon, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(emptyMessage, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        // Handle Laravel's possible JSON serialization key differences
        final details = (order['detailPesanan'] ?? order['detail_pesanan']) as List<dynamic>? ?? [];
        final totalBelanja = int.tryParse(order['total_harga'].toString()) ?? 0;
        
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderDetailScreen(order: order),
              ),
            ).then((value) {
              onRefresh();
            });
          },
          child: Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(order['id_pesanan'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        order['status_pesanan'] ?? 'Unknown',
                        style: const TextStyle(color: AppColors.primaryDark, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                ...details.map((item) {
                  final produk = item['produk'] ?? {};
                  // Use robust image retrieval
                  String? imageUrl;
                  if (produk['foto_produk1'] != null) {
                    imageUrl = '${ApiConfig.storageUrl}/' + produk['foto_produk1'];
                  } else if (produk['gambar'] != null) {
                    imageUrl = '${ApiConfig.storageUrl}/' + produk['gambar'];
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 60, height: 60,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                            image: imageUrl != null 
                              ? DecorationImage(
                                  image: NetworkImage(imageUrl),
                                  fit: BoxFit.cover,
                                )
                              : null,
                          ),
                          child: imageUrl == null ? const Icon(Icons.image, color: Colors.grey) : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(produk['nama_produk'] ?? 'Produk', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              const SizedBox(height: 4),
                              Text('${item['jumlah']} barang', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Belanja', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    Text(currencyFormatter.format(totalBelanja), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary)),
                  ],
                ),
              ],
            ),
          ),
        ));
      },
    );
  }
}
