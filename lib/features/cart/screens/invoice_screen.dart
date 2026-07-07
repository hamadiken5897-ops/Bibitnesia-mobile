import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../main_navigation.dart';

class InvoiceScreen extends StatefulWidget {
  final String invoiceId;
  final String totalHarga;
  final String snapToken;

  const InvoiceScreen({
    super.key,
    required this.invoiceId,
    required this.totalHarga,
    required this.snapToken,
  });

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  final currencyFormatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

  Future<void> _launchPayment() async {
    final snapUrl = 'https://app.sandbox.midtrans.com/snap/v2/vtweb/${widget.snapToken}';
    final uri = Uri.parse(snapUrl);
    
    try {
      await launchUrl(uri, mode: LaunchMode.inAppWebView);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal membuka halaman pembayaran')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double parsedTotal = double.tryParse(widget.totalHarga) ?? 0.0;
    
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Invoice'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
             Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const MainNavigation(initialIndex: 1)),
              (route) => false,
            );
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Selesaikan Pembayaran', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  
                  const Text('Invoice', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(widget.invoiceId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Divider(height: 32),
                  
                  const Text('Metode Pembayaran', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 4),
                  const Text('Pembayaran Otomatis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Divider(height: 32),
                  
                  const Text('Total Pembayaran', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(
                    currencyFormatter.format(parsedTotal),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: AppColors.primary),
                  ),
                  const SizedBox(height: 8),
                  
                  // Text warning like web
                  const Text('Mohon segera lakukan pembayaran', style: TextStyle(color: Colors.red, fontSize: 12)),
                  
                  const SizedBox(height: 32),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: _launchPayment,
                      icon: const Icon(Icons.security),
                      label: const Text('Bayar Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const MainNavigation(initialIndex: 1)),
                          (route) => false,
                        );
                      },
                      child: const Text('Kembali ke Pesanan Saya', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
