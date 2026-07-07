import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/services/auth_service.dart';
import 'package:mobilebibitnesia/core/config/api_config.dart';

class OrderDetailScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderDetailScreen({Key? key, required this.order}) : super(key: key);

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> with WidgetsBindingObserver {
  late Map<String, dynamic> orderData;
  bool _isLoading = false;

  final List<String> _statusList = [
    'Belum\nBayar',
    'Menunggu\nKonfirmasi',
    'Sedang\nDikemas',
    'Dikirim',
    'Selesai',
  ];

  @override
  void initState() {
    super.initState();
    orderData = widget.order;
    WidgetsBinding.instance.addObserver(this);
    _refreshOrder();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (orderData['status_pesanan'] == 'Menunggu Pembayaran') {
        _refreshOrder();
      }
    }
  }

  Future<void> _refreshOrder() async {
    setState(() => _isLoading = true);
    try {
      final token = await AuthService().getToken();
      
      // Check payment status first if it's waiting for payment
      if (orderData['status_pesanan'] == 'Menunggu Pembayaran') {
        try {
          await http.post(
            Uri.parse('${ApiConfig.baseUrl}/pesanan/${orderData['id_pesanan']}/check-payment'),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          );
        } catch (e) {
          debugPrint('Error checking payment: $e');
        }
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/user/orders'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success']) {
          final orders = data['data'] as List;
          final updatedOrder = orders.firstWhere(
            (o) => o['id_pesanan'] == widget.order['id_pesanan'],
            orElse: () => null,
          );
          if (updatedOrder != null && mounted) {
            setState(() {
              orderData = updatedOrder;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error refreshing order: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  int _getCurrentStatusIndex() {
    int maxIndex = 0;

    void updateMax(String rs) {
      if (rs.contains('batal') || rs.contains('tolak')) {
        maxIndex = -1;
      } else if (rs.contains('selesai') || rs.contains('diterima')) {
        if (maxIndex < 4) maxIndex = 4;
      } else if (rs.contains('tujuan') || rs.contains('kirim') || rs.contains('kurir')) {
        if (maxIndex < 3) maxIndex = 3;
      } else if (rs.contains('proses') || rs.contains('kemas') || rs.contains('siap') || rs.contains('jemput')) {
        if (maxIndex < 2) maxIndex = 2;
      } else if (rs.contains('konfirmasi')) {
        if (maxIndex < 1) maxIndex = 1;
      }
    }

    final riwayatList = (orderData['riwayat'] as List<dynamic>?) ?? [];
    for (var r in riwayatList) {
      updateMax((r['status'] ?? '').toString().toLowerCase());
    }
    
    updateMax((orderData['status_pesanan'] ?? 'Menunggu Pembayaran').toString().toLowerCase());

    return maxIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshOrder,
          ),
        ],
      ),
      body: _isLoading && orderData.isEmpty
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _refreshOrder,
              color: AppColors.primary,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('ID Pesanan:', style: TextStyle(color: Colors.grey)),
                      Text(orderData['id_pesanan'] ?? '-', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildStepper(),
                  const SizedBox(height: 16),
                  _buildRiwayat(),
                  const SizedBox(height: 16),
                  _buildAlamat(),
                  const SizedBox(height: 16),
                  _buildPaymentDetails(),
                  const SizedBox(height: 16),
                  _buildOrderItems(),
                  const SizedBox(height: 16),
                  _buildSelesaiButton(),
                ],
              ),
            ),
    );
  }

  Widget _buildSelesaiButton() {
    final statusIndex = _getCurrentStatusIndex();
    // Tampilkan jika status adalah 'Dikirim' atau 'Sampai Tujuan'
    // Tapi belum selesai (belum 4 di backend)
    // Cek apakah di riwayat ada indikasi sudah sampai tujuan / paket diterima
    final riwayatList = (orderData['riwayat'] as List<dynamic>?) ?? [];
    bool isArrived = false;
    for (var r in riwayatList) {
      final rs = (r['status'] ?? '').toString().toLowerCase();
      if (rs.contains('tujuan') || rs.contains('diterima')) {
        isArrived = true;
      }
    }

    if ((statusIndex == 3 && isArrived) || statusIndex == 4) {
      final isAlreadyCompleted = (orderData['status_pesanan'] ?? '').toString().toLowerCase().contains('selesai');
      
      if (isAlreadyCompleted) {
        return const SizedBox.shrink(); // Hide if already finished
      }

      return SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () => _konfirmasiSelesai(),
          child: const Text('Konfirmasi Pesanan Diterima', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ),
      );
    }
    
    return const SizedBox.shrink();
  }

  Future<void> _konfirmasiSelesai() async {
    final token = await AuthService().getToken();
    if (token == null) return;

    try {
      if (mounted) setState(() => _isLoading = true);
      
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/pesanan/${widget.order['id_pesanan']}/selesai'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pesanan berhasil diselesaikan')));
          _refreshOrder();
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyelesaikan pesanan')));
        }
      }
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildStepper() {
    final currentIndex = _getCurrentStatusIndex();
    if (currentIndex == -1) {
      return Card(
        elevation: 0,
        color: Colors.red.shade50,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.red.shade200)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cancel, color: Colors.red.shade700),
              const SizedBox(width: 8),
              Text(
                'Pesanan Dibatalkan',
                style: TextStyle(color: Colors.red.shade700, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200)
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double itemWidth = constraints.maxWidth / _statusList.length;
            return Stack(
              children: [
                // Background Line
                Positioned(
                  top: 15,
                  left: itemWidth / 2,
                  right: itemWidth / 2,
                  child: Container(
                    height: 2,
                    color: Colors.grey.shade200,
                  ),
                ),
                // Progress Line
                if (currentIndex > 0)
                  Positioned(
                    top: 15,
                    left: itemWidth / 2,
                    width: itemWidth * currentIndex,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: 2,
                      color: AppColors.primary,
                    ),
                  ),
                // Dots and Text
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(_statusList.length, (index) {
                    final isCompleted = index <= currentIndex;
                    final isCurrent = index == currentIndex;
                    
                    return SizedBox(
                      width: itemWidth,
                      child: Column(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: isCompleted ? AppColors.primary : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isCompleted ? AppColors.primary : Colors.grey.shade300,
                                width: isCurrent ? 4 : 2,
                              ),
                              boxShadow: isCurrent ? [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                )
                              ] : [],
                            ),
                            child: Center(
                              child: Icon(
                                index == 4 ? Icons.star_rounded : (isCompleted ? Icons.check_rounded : Icons.circle),
                                color: isCompleted ? Colors.white : Colors.grey.shade300,
                                size: isCompleted ? 18 : 10,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _statusList[index],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              height: 1.2,
                              fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                              color: isCurrent ? AppColors.primary : (isCompleted ? Colors.black87 : Colors.grey.shade500),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRiwayat() {
    final riwayatList = (orderData['riwayat'] as List<dynamic>?) ?? [];
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200)
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_shipping_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text('Status Pengiriman', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 20),
            if (riwayatList.isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8)
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('Belum ada riwayat pesanan', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            else
              ...List.generate(riwayatList.length, (index) {
                final riwayat = riwayatList[index];
                final isFirst = index == 0;
                final isLast = index == riwayatList.length - 1;
                final date = DateTime.parse(riwayat['created_at']).toLocal();
                final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(date);
                
                return IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: isFirst ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: isFirst ? AppColors.primary : Colors.grey.shade400,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                              ),
                            ),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 2,
                                color: Colors.grey.shade200,
                              ),
                            )
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                riwayat['status'] ?? '', 
                                style: TextStyle(
                                  fontWeight: isFirst ? FontWeight.bold : FontWeight.w600, 
                                  color: isFirst ? AppColors.primary : Colors.black87,
                                  fontSize: 15
                                )
                              ),
                              const SizedBox(height: 4),
                              Text(formattedDate, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                              if (riwayat['keterangan'] != null && riwayat['keterangan'].toString().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade200)
                                  ),
                                  child: Text(
                                    riwayat['keterangan'], 
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4)
                                  ),
                                ),
                              ]
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildAlamat() {
    final alamatParts = (orderData['alamat'] ?? '').toString().split('|');
    final nama = alamatParts.isNotEmpty ? alamatParts[0] : '';
    final noHp = alamatParts.length > 1 ? alamatParts[1] : '';
    final detail = alamatParts.length > 2 ? alamatParts[2] : orderData['alamat'] ?? '';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200)
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text('Alamat Pengiriman', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade100)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(noHp, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  const SizedBox(height: 12),
                  Text(detail, style: TextStyle(fontSize: 14, color: Colors.black87, height: 1.4)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetails() {
    final totalBelanja = int.tryParse(orderData['total_harga'].toString()) ?? 0;
    final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200)
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.payment_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text('Rincian Pembayaran', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade100)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    currencyFormatter.format(totalBelanja),
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primary),
                  ),
                ],
              ),
            ),
            if (_getCurrentStatusIndex() == 0 && orderData['pembayaran'] != null && orderData['pembayaran']['snap_token'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () async {
                      final snapToken = orderData['pembayaran']['snap_token'];
                      final snapUrl = 'https://app.sandbox.midtrans.com/snap/v2/vtweb/$snapToken';
                      final uri = Uri.parse(snapUrl);
                      try {
                        await launchUrl(uri, mode: LaunchMode.inAppWebView);
                        _refreshOrder();
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal membuka halaman pembayaran')));
                        }
                      }
                    },
                    child: const Text('Bayar Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderItems() {
    final details = (orderData['detailPesanan'] ?? orderData['detail_pesanan']) as List<dynamic>? ?? [];
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200)
      ),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_bag_outlined, color: AppColors.primary),
                const SizedBox(width: 8),
                const Text('Daftar Produk', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            ...details.map((item) {
              final produk = item['produk'] ?? {};
              String? imageUrl;
              if (produk['foto_produk1'] != null) {
                imageUrl = '${ApiConfig.storageUrl}/' + produk['foto_produk1'];
              } else if (produk['gambar'] != null) {
                imageUrl = '${ApiConfig.storageUrl}/' + produk['gambar'];
              }

              final price = item['harga_satuan'] ?? produk['harga'] ?? 0;
              final qty = item['jumlah'] ?? 1;
              final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
              final isLast = item == details.last;

              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 70, height: 70,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          image: imageUrl != null 
                            ? DecorationImage(
                                image: NetworkImage(imageUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                          border: Border.all(color: Colors.grey.shade200)
                        ),
                        child: imageUrl == null ? Icon(Icons.image_outlined, color: Colors.grey.shade400) : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              produk['nama_produk'] ?? 'Produk', 
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  currencyFormatter.format(int.tryParse(price.toString()) ?? 0), 
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(6)
                                  ),
                                  child: Text('x$qty', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600, fontSize: 12)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!isLast)
                    Divider(height: 32, color: Colors.grey.shade200),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
