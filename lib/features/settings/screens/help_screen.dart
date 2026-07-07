import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pusat Bantuan'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Pusat Bantuan BibitNesia',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          const Text(
            'Temukan jawaban atas pertanyaan Anda atau hubungi layanan pelanggan kami.',
            style: TextStyle(fontSize: 14, color: AppColors.textLight),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          
          _buildHelpSection(
            context,
            title: 'Panduan Pembeli',
            icon: Icons.shopping_bag,
            color: Colors.green,
            children: [
              _buildFaqItem('Bagaimana cara memesan bibit?', 'Cari produk yang Anda inginkan di halaman Beranda. Klik "Beli" atau tambahkan ke Keranjang. Setelah itu, masuk ke halaman Keranjang, pilih produk, dan klik "Checkout" untuk memproses pembayaran.'),
              _buildFaqItem('Apa saja metode pembayaran yang tersedia?', 'BibitNesia mendukung berbagai metode pembayaran melalui sistem Payment Gateway (Midtrans), termasuk Transfer Bank (Virtual Account), e-Wallet (GoPay, OVO, ShopeePay), dan pembayaran via minimarket.'),
              _buildFaqItem('Bagaimana cara melacak pesanan saya?', 'Anda dapat pergi ke halaman Pesanan Saya di menu samping, pilih pesanan yang sedang diproses, dan Anda akan melihat status terkini serta posisi kurir.'),
            ],
          ),
          
          const SizedBox(height: 16),
          _buildHelpSection(
            context,
            title: 'Panduan Penjual',
            icon: Icons.store,
            color: Colors.green[700]!,
            children: [
              _buildFaqItem('Bagaimana cara mendaftar menjadi penjual?', 'Buka menu samping dan klik Jadi Penjual. Anda akan diminta untuk mengisi formulir pendaftaran mitra. Setelah disetujui oleh admin, menu Dashboard Penjual akan aktif.'),
              _buildFaqItem('Bagaimana cara menambahkan produk baru?', 'Di Dashboard Penjual, masuk ke tab Produk, lalu klik tombol "Tambah Produk". Isi detail lengkap mengenai tanaman Anda beserta foto yang menarik.'),
            ],
          ),
          
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Icon(Icons.headset_mic, size: 40, color: Colors.orange),
                  const SizedBox(height: 16),
                  const Text('Butuh Bantuan Lain?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text(
                    'Tim Customer Service kami selalu siap sedia membantu menyelesaikan masalah Anda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.textLight),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fitur Customer Service akan segera hadir')));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text('Hubungi CS'),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHelpSection(BuildContext context, {required String title, required IconData icon, required Color color, required List<Widget> children}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: CircleAvatar(
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          children: children,
        ),
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 4),
          Text(answer, style: const TextStyle(color: AppColors.textDark, fontSize: 12)),
          const SizedBox(height: 8),
          const Divider(),
        ],
      ),
    );
  }
}
