class ApiConfig {
  // === PENGATURAN IP ADDRESS ===
  // Hapus komentar pada IP yang ingin digunakan dan beri komentar pada yang tidak

  // 1. IP WiFi Kos
   static const String ipAddress = '192.168.100.167';

  // 2. IP Mobile HotspotR
  //static const String ipAddress = '192.168.168.69';

  // ===============================

  // URL untuk memanggil API
  static const String baseUrl = 'http://$ipAddress:8000/api';

  // URL untuk mengambil gambar dari storage (seperti foto produk, foto profil)
  static const String storageUrl = 'http://$ipAddress:8000/storage';

  // URL untuk mengambil gambar statis dari public (seperti logo bank)
  static const String imgUrl = 'http://$ipAddress:8000/img';
}
