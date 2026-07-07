import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../../favorites/screens/favorites_screen.dart';
import '../../history/screens/history_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../settings/screens/help_screen.dart';
import '../../notifications/screens/notifications_screen.dart';
import '../../../core/services/product_service.dart';
import '../../../core/services/auth_service.dart';
import '../../auth/screens/login_screen.dart';
import 'package:mobilebibitnesia/core/config/api_config.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  final List<String> _categories = ['Semua', 'Tanaman Hias', 'Sayur', 'Buah'];
  int _selectedCategoryIndex = 0;
  
  List<Product> _products = [];
  bool _isLoading = true;
  
  String _searchQuery = '';
  String _selectedLokasi = 'Semua Lokasi';
  List<String> _lokasiOptions = ['Semua Lokasi'];
  
  Map<String, dynamic>? _userProfile;

  @override
  void initState() {
    super.initState();
    _fetchLokasi();
    _fetchProducts();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final authService = AuthService();
    var user = await authService.getLocalUser();
    if (user != null && mounted) {
      setState(() => _userProfile = user);
    }
    
    // Refresh dari server
    final serverUser = await authService.getUserProfile();
    if (serverUser != null && mounted) {
      setState(() => _userProfile = serverUser);
    }
  }

  Future<void> _fetchLokasi() async {
    final service = ProductService();
    final lokasi = await service.getLokasi();
    if (mounted) {
      setState(() {
        _lokasiOptions = ['Semua Lokasi', ...lokasi];
      });
    }
  }

  Future<void> _fetchProducts() async {
    try {
      final service = ProductService();
      final products = await service.getProducts(
        search: _searchQuery,
        lokasi: _selectedLokasi == 'Semua Lokasi' ? null : _selectedLokasi,
      );
      if (mounted) {
        setState(() {
          _products = products;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _checkLoginAndNavigate(Widget screen) async {
    final authService = AuthService();
    final isLoggedIn = await authService.isLoggedIn();
    if (!mounted) return;
    
    Navigator.pop(context); // Close drawer
    
    if (isLoggedIn) {
      Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
    } else {
      Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginScreen()));
    }
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Filter', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildFilterInput('Harga Minimum', 'Rp 0')),
                      const SizedBox(width: 16),
                      Expanded(child: _buildFilterInput('Harga Maximum', 'Rp 0')),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text('Lokasi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(8)),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedLokasi,
                        items: _lokasiOptions.map((String value) {
                          return DropdownMenuItem<String>(value: value, child: Text(value));
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setModalState(() {
                              _selectedLokasi = value;
                            });
                            setState(() {
                              _selectedLokasi = value;
                            });
                          }
                        },
                      ),
                    ),
                  ),
              const SizedBox(height: 16),
              const Text('Urutkan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(8)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: 'Terbaru',
                    items: ['Terbaru', 'Harga Terendah', 'Harga Tertinggi'].map((String value) {
                      return DropdownMenuItem<String>(value: value, child: Text(value));
                    }).toList(),
                    onChanged: (_) {},
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      _isLoading = true;
                    });
                    _fetchProducts();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Terapkan Filter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
          },
        );
      },
    );
  }

  Widget _buildFilterInput(String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(8)),
          child: TextField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: hint,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Marketplace Bibitnesia',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 2),
            Text(
              'Temukan tanaman dari penjual terpercaya',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.normal, color: Colors.white.withOpacity(0.9)),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      textAlignVertical: TextAlignVertical.center,
                      onSubmitted: (value) {
                        setState(() {
                          _searchQuery = value;
                          _isLoading = true;
                        });
                        _fetchProducts();
                      },
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: 'Cari bibit, pupuk, alat...',
                        hintStyle: TextStyle(color: AppColors.textLight, fontSize: 13),
                        prefixIcon: Icon(Icons.search, color: AppColors.textLight, size: 20),
                        prefixIconConstraints: BoxConstraints(minWidth: 40, minHeight: 36),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.only(right: 12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: _showFilterBottomSheet,
                  child: Container(
                    height: 36,
                    width: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.tune, color: Colors.white, size: 20),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primary),
              accountName: Text(_userProfile?['nama'] ?? 'Pengguna', style: const TextStyle(fontWeight: FontWeight.bold)),
              accountEmail: Text(_userProfile?['email'] ?? 'Belum Login'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: _userProfile?['profile_image'] != null 
                  ? NetworkImage('${ApiConfig.storageUrl}/' + _userProfile!['profile_image']) 
                  : const NetworkImage('https://images.unsplash.com/photo-1599566150163-29194dcaad36?auto=format&fit=crop&q=80&w=200&h=200'),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.storefront, color: AppColors.primary),
              title: const Text('Marketplace'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.favorite_outline, color: AppColors.textDark),
              title: const Text('Favorit', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w500)),
              onTap: () => _checkLoginAndNavigate(const FavoritesScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.history, color: AppColors.textLight),
              title: const Text('Riwayat'),
              onTap: () => _checkLoginAndNavigate(const HistoryScreen()),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings_outlined, color: AppColors.textLight),
              title: const Text('Pengaturan'),
              onTap: () => _checkLoginAndNavigate(const SettingsScreen()),
            ),
            ListTile(
              leading: const Icon(Icons.help_outline, color: AppColors.textLight),
              title: const Text('Bantuan'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const HelpScreen()));
              },
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Categories (Pill style)
            Container(
              height: 48,
              margin: const EdgeInsets.only(top: 8, bottom: 8),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  final isSelected = _selectedCategoryIndex == index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_categories[index]),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          _selectedCategoryIndex = index;
                        });
                      },
                      backgroundColor: Colors.white,
                      selectedColor: AppColors.primaryLight.withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.primaryDark : AppColors.textLight,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      side: BorderSide(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  );
                },
              ),
            ),

            // Products Grid
            Builder(
              builder: (context) {
                final filteredProducts = _selectedCategoryIndex == 0 
                  ? _products 
                  : _products.where((p) => p.category.toLowerCase() == _categories[_selectedCategoryIndex].replaceAll(' ', '_').toLowerCase()).toList();

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: _isLoading 
                    ? const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator()))
                    : filteredProducts.isEmpty 
                      ? const Center(child: Padding(padding: EdgeInsets.all(32.0), child: Text('Belum ada produk untuk kategori ini.')))
                      : GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.52,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                          ),
                          itemCount: filteredProducts.length,
                          itemBuilder: (context, index) {
                            return ProductCard(product: filteredProducts[index]);
                          },
                        ),
                );
              }
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fitur Pesan Masuk (Chat) belum tersedia')),
          );
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
      ),
    );
  }
}
