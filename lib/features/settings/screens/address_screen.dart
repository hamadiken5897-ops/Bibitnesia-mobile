import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/auth_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddressScreen extends StatefulWidget {
  const AddressScreen({super.key});

  @override
  State<AddressScreen> createState() => _AddressScreenState();
}

class _AddressScreenState extends State<AddressScreen> {
  List<dynamic> _addresses = [];
  List<dynamic> _provinsis = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final token = await AuthService().getToken();
    if (token == null) return;

    try {
      final responses = await Future.wait([
        http.get(Uri.parse('${AuthService.baseUrl}/alamat'), headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'}),
        http.get(Uri.parse('${AuthService.baseUrl}/provinsi'), headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'}),
      ]);

      if (mounted) {
        setState(() {
          if (responses[0].statusCode == 200) {
            final dataAlamat = jsonDecode(responses[0].body);
            if (dataAlamat['success'] == true) _addresses = dataAlamat['data'];
          }
          if (responses[1].statusCode == 200) {
            final dataProvinsi = jsonDecode(responses[1].body);
            if (dataProvinsi['success'] == true) _provinsis = dataProvinsi['data'];
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showAddAddressDialog() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    final kecCtrl = TextEditingController();
    final posCtrl = TextEditingController();
    int? selectedProvinsiId;
    bool isUtama = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16, right: 16, top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Alamat Baru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder()))),
                        const SizedBox(width: 16),
                        Expanded(child: TextField(controller: phoneCtrl, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Nomor Telepon', border: OutlineInputBorder()))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      decoration: const InputDecoration(labelText: 'Pilih Provinsi', border: OutlineInputBorder()),
                      value: selectedProvinsiId,
                      items: _provinsis.map((prov) {
                        return DropdownMenuItem<int>(
                          value: prov['id_provinsi'],
                          child: Text(prov['nama_provinsi'] ?? ''),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setModalState(() => selectedProvinsiId = val);
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: TextField(controller: cityCtrl, decoration: const InputDecoration(labelText: 'Kota/Kabupaten', border: OutlineInputBorder()))),
                        const SizedBox(width: 16),
                        Expanded(child: TextField(controller: kecCtrl, decoration: const InputDecoration(labelText: 'Kecamatan', border: OutlineInputBorder()))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: posCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Kode Pos', border: OutlineInputBorder())),
                    const SizedBox(height: 16),
                    TextField(
                      controller: addressCtrl, 
                      maxLines: 4, 
                      decoration: const InputDecoration(
                        labelText: 'Nama Jalan, Gedung, No. Rumah', 
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(),
                      )
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Checkbox(
                          value: isUtama,
                          activeColor: AppColors.primary,
                          onChanged: (val) => setModalState(() => isUtama = val ?? false),
                        ),
                        const Text('Jadikan Alamat Utama', style: TextStyle(color: AppColors.textLight)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(foregroundColor: AppColors.textLight),
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Nanti Saja'),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                          onPressed: () async {
                            if (selectedProvinsiId == null) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih provinsi terlebih dahulu')));
                              return;
                            }
                            final token = await AuthService().getToken();
                            if (token == null) return;
                            
                            Navigator.pop(context); // Close bottom sheet
                            setState(() => _isLoading = true);

                            await http.post(
                              Uri.parse('${AuthService.baseUrl}/alamat'),
                              headers: {
                                'Content-Type': 'application/json',
                                'Accept': 'application/json',
                                'Authorization': 'Bearer $token',
                              },
                              body: jsonEncode({
                                'nama_penerima': nameCtrl.text,
                                'no_telepon': phoneCtrl.text,
                                'id_provinsi': selectedProvinsiId,
                                'kota': cityCtrl.text,
                                'kecamatan': kecCtrl.text,
                                'kode_pos': posCtrl.text,
                                'detail_alamat': addressCtrl.text,
                                'is_utama': isUtama,
                              }),
                            );
                            _fetchData();
                          },
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          }
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Alamat Tersimpan'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _addresses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('Belum ada alamat tersimpan', style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _addresses.length,
              itemBuilder: (context, index) {
                final alamat = _addresses[index];
                final prov = alamat['provinsi'] != null ? alamat['provinsi']['nama_provinsi'] : '';
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    title: Row(
                      children: [
                        Text(alamat['nama_penerima'] ?? 'Penerima', style: const TextStyle(fontWeight: FontWeight.bold)),
                        if (alamat['is_utama'] == 1) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                            child: const Text('Utama', style: TextStyle(color: AppColors.primary, fontSize: 10, fontWeight: FontWeight.bold)),
                          )
                        ]
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Text(alamat['no_telepon'] ?? '', style: const TextStyle(color: AppColors.textLight, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          '${alamat['detail_alamat']}, ${alamat['kecamatan']}, ${alamat['kota']}, $prov ${alamat['kode_pos']}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddAddressDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Alamat'),
      ),
    );
  }
}
