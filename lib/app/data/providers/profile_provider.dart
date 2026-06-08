import 'package:get/get.dart';

class ProfileProvider extends GetConnect {
  @override
  void onInit() {
    // 1. Set base URL secara terpusat (Gunakan 10.0.2.2 untuk emulator Android)
    baseUrl = 'http://10.0.2.2:8000/api';

    // 2. Batas waktu request (Timeout)
    timeout = const Duration(seconds: 15);

    super.onInit();
  }

  /// Fungsi untuk mengambil data profil pelamar ke API Laravel
  Future<Response> getProfile(String token) {
    return get(
      '/profile',
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }

  /// FUNGSI UPDATE PROFILE YANG BENAR (Mendukung File Upload / FormData)
  Future<Response> updateProfile(String token, FormData formData) {
    return post(
      '/profile/update',
      formData, // Dikirim berupa FormData, bukan Map biasa
      headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      },
    );
  }
}