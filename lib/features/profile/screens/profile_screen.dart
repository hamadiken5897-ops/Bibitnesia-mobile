import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../settings/screens/settings_screen.dart';
import '../../../core/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../orders/screens/orders_screen.dart';
import '../../history/screens/history_screen.dart';
import '../../settings/screens/profile_screen.dart' as edit_profile;
import 'package:mobilebibitnesia/core/config/api_config.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userProfile;
  List<dynamic> _orders = [];
  bool _isLoading = true;

  int _countBelumBayar = 0;
  int _countDikemas = 0;
  int _countDikirim = 0;
  int _countSelesai = 0;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final authService = AuthService();
    final localUser = await authService.getLocalUser();
    if (localUser != null && mounted) {
      setState(() => _userProfile = localUser);
    }

    final token = await authService.getToken();
    if (token != null) {
      // Update profile dari server
      final serverUser = await authService.getUserProfile();
      if (serverUser != null && mounted) {
        setState(() => _userProfile = serverUser);
      }
      
      // Ambil data pesanan untuk menghitung badge notifikasi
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
            final List<dynamic> ordersData = data['data'];
            int belumBayar = 0, dikemas = 0, dikirim = 0, selesai = 0;
            
            for (var order in ordersData) {
              final status = (order['status_pesanan'] ?? '').toString().trim().toLowerCase();
              if (status == 'menunggu pembayaran') {
                belumBayar++;
              } else if (status == 'menunggu konfirmasi penjual' || 
                         status == 'pesanan sedang diproses' || 
                         status == 'menunggu penjemputan kurir') {
                dikemas++;
              } else if (status == 'pesanan dalam pengiriman' || 
                         status == 'sampai tujuan') {
                dikirim++;
              } else if (status == 'pesanan selesai' || 
                         status == 'selesai') {
                selesai++;
              }
            }
            
            setState(() {
              _orders = ordersData;
              _countBelumBayar = belumBayar;
              _countDikemas = dikemas;
              _countDikirim = dikirim;
              _countSelesai = selesai;
            });
          }
        }
      } catch (e) {
        // Abaikan
      }
    }
    
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final nama = _userProfile?['nama'] ?? 'Pengguna';
    final email = _userProfile?['email'] ?? 'Memuat...';
    final hp = _userProfile?['no_telepon'] ?? '-';
    final role = _userProfile?['role'] ?? 'pembeli';
    final foto = _userProfile?['profile_image'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Profil Saya'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()))
                  .then((_) => _fetchData()); // Refresh on back
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Profile
            Container(
              color: AppColors.primary,
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 32, top: 8),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: Colors.white,
                        backgroundImage: foto != null
                            ? NetworkImage('${ApiConfig.storageUrl}/$foto')
                            : const NetworkImage('https://images.unsplash.com/photo-1599566150163-29194dcaad36?auto=format&fit=crop&q=80&w=200&h=200'),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(nama, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.orange,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(role.toString().toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(email, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                            const SizedBox(height: 2),
                            Text(hp, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      // Edit Button (Redirect to Settings > Profile)
                      SizedBox(
                        height: 32,
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const edit_profile.ProfileScreen()))
                                .then((_) => _fetchData()); // Refresh on back
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                          child: const Text('Edit', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Bio Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.format_quote, color: Colors.white54, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _userProfile?['deskripsi'] ?? 'Selamat datang di Bibitnesia!',
                            style: const TextStyle(color: Colors.white, fontStyle: FontStyle.italic, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Koin & Voucher Info
            Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 4))
                  ]
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStatItem(Icons.monetization_on, Colors.orange, 'Koin', '0'),
                    Container(width: 1, height: 40, color: AppColors.border),
                    _buildStatItem(Icons.local_activity, Colors.red, 'Voucher', '0 Diskon'),
                  ],
                ),
              ),
            ),

            // Pesanan Saya Shortcuts
            Transform.translate(
              offset: const Offset(0, -10),
              child: Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Pesanan Saya', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        InkWell(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()));
                          },
                          child: const Text('Lihat Riwayat >', style: TextStyle(color: AppColors.textLight, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildOrderShortcut(Icons.payment, 'Belum Bayar', _countBelumBayar, () => _openOrdersTab(0)),
                        _buildOrderShortcut(Icons.inventory_2_outlined, 'Dikemas', _countDikemas, () => _openOrdersTab(1)),
                        _buildOrderShortcut(Icons.local_shipping_outlined, 'Dikirim', _countDikirim, () => _openOrdersTab(2)),
                        _buildOrderShortcut(Icons.star_outline, 'Selesai', _countSelesai, () => _openOrdersTab(3)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            // Menu List
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  _buildMenuTile(Icons.article_outlined, 'Postingan Saya'),
                  _buildMenuTile(Icons.rate_review_outlined, 'Ulasan Saya'),
                  _buildMenuTile(Icons.storefront, 'Toko Diikuti'),
                  _buildMenuTile(Icons.headset_mic_outlined, 'Pusat Bantuan'),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _openOrdersTab(int index) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => OrdersScreen(initialIndex: index)));
  }

  Widget _buildStatItem(IconData icon, Color iconColor, String title, String value) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      ],
    );
  }

  Widget _buildOrderShortcut(IconData icon, String label, int count, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            backgroundColor: Colors.red,
            child: Icon(icon, size: 28, color: AppColors.textDark),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textDark)),
        ],
      ),
    );
  }

  Widget _buildMenuTile(IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textLight, size: 20),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fitur $title belum tersedia.')),
        );
      },
    );
  }
}
