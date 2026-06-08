import 'package:flutter/material.dart'; 
import 'package:get/get.dart';

class DetailAdminView extends StatelessWidget {
  const DetailAdminView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Menangkap data dinamis yang dikirimkan secara lengkap
    final Map<String, dynamic> args = Get.arguments ?? {};
    
    debugPrint("=== KONEKSI SINKRONISASI DATA PROFILE PERUSAHAAN ===");
    debugPrint(args.toString());

    // Memetakan kunci argument agar sesuai dengan data asli database Laravel Anda
    final int adminId = args['admin_id'] ?? 1;
    final String adminName = args['admin_name'] ?? 'Muhammad Haris Jamil'; 
    final String companyName = args['company_name'] ?? 'Perusahaan';
    final String adminEmail = args['admin_email'] ?? 'haris@gmail.com';
    final String adminPhone = args['admin_phone'] ?? '-';
    
    // VARIABEL SINKRONISASI TABEL
    final String officeAddress = args['office_address'] ?? 'Alamat Tidak Tersedia';
    final String companyWebsite = args['company_website'] ?? '-';
    final String industryType = args['industry_type'] ?? '-';
    final String companyDescription = args['company_description'] ?? '-';
    final String rawLogo = args['company_logo'] ?? ''; // Menangkap URL Gambar Logo
    final String companyLogo = rawLogo.startsWith('http')
        ? rawLogo
        : rawLogo.isNotEmpty
            ? 'http://jobza_app.test/${rawLogo.startsWith('/') ? rawLogo.substring(1) : rawLogo}'
            : '';

    return Scaffold(
      backgroundColor: const Color(0xFF121212), 
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Profil Perusahaan', 
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),
            
            // ─── ✨ PERBAIKAN WIDGET TAMPILAN LOGO PERUSAHAAN ✨ ───
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white, // Diubah ke putih murni agar logo tameng hitam terlihat sangat jelas
                      border: Border.all(color: const Color(0xFF2D31FA), width: 2.5),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2D31FA).withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 1,
                        )
                      ]
                    ),
                    child: ClipOval(
                      child: companyLogo.isNotEmpty
                          ? Image.network(
                              companyLogo,
                              fit: BoxFit.contain, // contain memastikan logo tidak terpotong lingkaran luar
                              loadingBuilder: (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const Center(
                                  child: CircularProgressIndicator(color: Color(0xFF2D31FA), strokeWidth: 2),
                                );
                              },
                              errorBuilder: (context, error, stackTrace) {
                                debugPrint("❌ GAGAL RESOLVE URL GAMBAR: $companyLogo");
                                return Center(
                                  child: Text(
                                    companyName.length >= 2 ? companyName.substring(0, 2).toUpperCase() : companyName.toUpperCase(),
                                    style: const TextStyle(color: Color(0xFF2D31FA), fontSize: 32, fontWeight: FontWeight.bold),
                                  ),
                                );
                              },
                            )
                          : Center(
                              child: Text(
                                companyName.length >= 2 ? companyName.substring(0, 2).toUpperCase() : companyName.toUpperCase(),
                                style: const TextStyle(color: Color(0xFF2D31FA), fontSize: 32, fontWeight: FontWeight.bold),
                              ),
                            ),
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check, color: Colors.white, size: 14),
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),

            Text(
              companyName,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              "Penanggung Jawab: $adminName",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 14),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF2D31FA).withOpacity(0.15),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: const Color(0xFF2D31FA).withOpacity(0.3))
              ),
              child: const Text(
                "COMPANY VERIFIED / INSTANT RESPOND",
                style: TextStyle(color: Color(0xFF7C93E4), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
              ),
            ),
            const SizedBox(height: 30),

            // CARD 1: Informasi Kontak Utama
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Informasi Kontak Utama", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
                  const Divider(color: Colors.white10, height: 20),
                  _buildProfileItem(Icons.tag, "ID Terdaftar", "#$adminId"),
                  _buildProfileItem(Icons.email_outlined, "Email Resmi", adminEmail),
                  _buildProfileItem(Icons.phone_android_outlined, "WhatsApp Hubungan", adminPhone),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // CARD 2: Legalitas Perusahaan
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.05)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Profil & Legalitas Perusahaan", style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
                  const Divider(color: Colors.white10, height: 20),
                  _buildProfileItem(Icons.business_outlined, "Kategori Industri", industryType),
                  _buildProfileItem(Icons.language_outlined, "Situs Web Resmi", companyWebsite),
                  _buildProfileItem(Icons.location_on_outlined, "Alamat Kantor", officeAddress),
                  if (companyDescription != '-' && companyDescription.isNotEmpty) ...[
                    const Divider(color: Colors.white10, height: 20),
                    const Text("Tentang Perusahaan", style: TextStyle(color: Colors.grey, fontSize: 11)),
                    const SizedBox(height: 4),
                    Text(companyDescription, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF2D31FA), size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
              ],
            ),
          )
        ],
      ),
    );
  }
}