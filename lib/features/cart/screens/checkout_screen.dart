import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/providers/cart_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/checkout_service.dart';
import '../../../core/services/alamat_service.dart';
import '../../main_navigation.dart';
import 'invoice_screen.dart';
import 'package:mobilebibitnesia/core/config/api_config.dart';

class CheckoutScreen extends StatefulWidget {
  final List<dynamic> selectedItems;
  final bool isFromCart;
  
  const CheckoutScreen({
    Key? key, 
    required this.selectedItems,
    this.isFromCart = true,
  }) : super(key: key);

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _alamatController = TextEditingController();
  
  String _selectedMetode = 'bca_va';
  bool _isLoading = false;

  final List<Map<String, String>> _metodePembayaran = [
    {'id': 'bca_va', 'name': 'BCA Virtual Account', 'image': '${ApiConfig.imgUrl}/banks/bca.png'},
    {'id': 'mandiri_va', 'name': 'Mandiri Virtual Account', 'image': '${ApiConfig.imgUrl}/banks/mandiri.png'},
    {'id': 'bni_va', 'name': 'BNI Virtual Account', 'image': '${ApiConfig.imgUrl}/banks/bni.png'},
    {'id': 'bri_va', 'name': 'BRI Virtual Account', 'image': '${ApiConfig.imgUrl}/banks/bri.png'},
    {'id': 'gopay', 'name': 'GoPay', 'image': '${ApiConfig.imgUrl}/banks/gopay.png'},
    {'id': 'other_qris', 'name': 'QRIS'},
  ];

  final AlamatService _alamatService = AlamatService();
  List<dynamic> _savedAlamats = [];
  List<dynamic> _provinsiList = [];
  
  String? _selectedProvinsiId;
  String? _selectedAlamatId;
  
  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final alamats = await _alamatService.getAlamat();
      final provinsis = await _alamatService.getProvinsi();
      
      setState(() {
        _savedAlamats = alamats;
        _provinsiList = provinsis;
        if (_savedAlamats.isNotEmpty) {
          _selectedAlamatId = _savedAlamats.first['id'].toString();
          _selectedProvinsiId = _savedAlamats.first['id_provinsi'].toString();
          _alamatController.text = _savedAlamats.first['detail_alamat'] ?? '';
        } else if (_provinsiList.isNotEmpty) {
          _selectedProvinsiId = _provinsiList.first['id_provinsi'].toString();
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal memuat alamat: $e')));
      }
    }
  }

  @override
  void dispose() {
    _alamatController.dispose();
    super.dispose();
  }

  void _prosesCheckout() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedProvinsiId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Silakan pilih provinsi')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final checkoutService = CheckoutService();
      
      List<Map<String, dynamic>> itemsPayload = widget.selectedItems.map((item) {
        return {
          'id_produk': item.product.id,
          'jumlah': item.quantity,
        };
      }).toList();

      final response = await checkoutService.checkout(
        items: itemsPayload,
        provinsi: _selectedProvinsiId!,
        ongkir: 15000,
        metode: _selectedMetode,
        alamat: _alamatController.text,
        isFromCart: widget.isFromCart ? 1 : 0,
      );

      if (response['success'] == true && response['data']['snap_token'] != null) {
        final snapToken = response['data']['snap_token'];
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pesanan berhasil dibuat!')));
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => InvoiceScreen(
              invoiceId: response['data']['pesanan_id']?.toString() ?? '-',
              totalHarga: response['data']['total_harga']?.toString() ?? '0',
              snapToken: snapToken,
            )),
            (route) => false,
          );
        }
      } else {
         if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Berhasil, namun token pembayaran gagal didapatkan: ${response['message']}')));
            Navigator.pop(context);
         }
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double subtotal = 0;
    for (var item in widget.selectedItems) {
      subtotal += (item.product.price * item.quantity);
    }
    double totalOngkir = 15000;
    double grandTotal = subtotal + totalOngkir;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      backgroundColor: AppColors.background,
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSectionTitle('Produk yang Dibeli', icon: Icons.shopping_bag_outlined),
                  _buildOrderItems(),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Alamat Pengiriman', icon: Icons.location_on_outlined),
                  _buildAlamatForm(),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Metode Pembayaran', icon: Icons.payment_outlined),
                  _buildPaymentMethods(),
                  
                  const SizedBox(height: 24),
                  _buildSectionTitle('Ringkasan Pembayaran', icon: Icons.receipt_long_outlined),
                  _buildSummary(subtotal, totalOngkir, grandTotal),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
      bottomNavigationBar: _isLoading ? null : _buildBottomBar(grandTotal),
    );
  }

  Widget _buildSectionTitle(String title, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark),
          ),
        ],
      ),
    );
  }

  Widget _buildAlamatForm() {
    if (_savedAlamats.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Provinsi',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              value: _selectedProvinsiId,
              items: _provinsiList.map((prov) {
                return DropdownMenuItem<String>(
                  value: prov['id_provinsi'].toString(),
                  child: Text(prov['nama_provinsi'].toString()),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  _selectedProvinsiId = val;
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _alamatController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Alamat Lengkap',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              validator: (value) => value == null || value.isEmpty ? 'Alamat tidak boleh kosong' : null,
            ),
          ],
        ),
      );
    }

    return Column(
      children: _savedAlamats.map((alamat) {
        final isSelected = _selectedAlamatId == alamat['id'].toString();
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedAlamatId = alamat['id'].toString();
              _selectedProvinsiId = alamat['id_provinsi'].toString();
              _alamatController.text = alamat['detail_alamat'] ?? '';
            });
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.primary : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: isSelected ? AppColors.primary : Colors.grey,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              alamat['nama_penerima'] ?? '',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (alamat['is_utama'] == 1)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('Utama', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        alamat['no_telepon'] ?? '',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${alamat['detail_alamat']}, ${alamat['kota']}, ${alamat['kode_pos']}',
                        style: TextStyle(color: Colors.grey.shade700, height: 1.4, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildOrderItems() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: widget.selectedItems.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = widget.selectedItems[index];
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(item.product.image, width: 60, height: 60, fit: BoxFit.cover),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.product.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      Text('${item.quantity} x Rp ${item.product.price.toStringAsFixed(0)}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    ],
                  ),
                ),
                Text('Rp ${(item.product.price * item.quantity).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _metodePembayaran.map((metode) {
        final isSelected = _selectedMetode == metode['id'];
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedMetode = metode['id']!;
            });
          },
          child: Container(
            width: (MediaQuery.of(context).size.width - 32 - 12) / 2, // 2 columns layout
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary.withValues(alpha: 0.05) : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? AppColors.primary : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
            ),
            alignment: Alignment.center,
            child: metode['image'] != null
                ? Image.network(
                    metode['image']!,
                    height: 20,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Text(metode['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center),
                  )
                : Text(metode['name']!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSummary(double subtotal, double ongkir, double grandTotal) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 2))],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Subtotal Produk', style: TextStyle(color: AppColors.textLight)),
              Text('Rp ${subtotal.toStringAsFixed(0)}'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Biaya Pengiriman', style: TextStyle(color: AppColors.textLight)),
              Text('Rp ${ongkir.toStringAsFixed(0)}'),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Pembayaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('Rp ${grandTotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.primary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(double grandTotal) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: ElevatedButton(
          onPressed: _prosesCheckout,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Buat Pesanan & Bayar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
    );
  }
}
