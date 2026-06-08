import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../routes/auth_middleware.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;

  // Text Editing Controller
  final emailC = TextEditingController();
  final passC = TextEditingController();

  // Endpoint API (Membaca server lokal Laravel)
  final String url = "http://localhost:8000/api/login";

  Future<void> login() async {
    // 1. Validasi Input Kosong
    if (emailC.text.isEmpty || passC.text.isEmpty) {
      _showSnack("Error", "Email dan password wajib diisi", Colors.red);
      return;
    }

    try {
      isLoading.value = true;
      
      // 2. Kirim Request ke Laravel (Menggunakan JSON Body)
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'email': emailC.text,
          'password': passC.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // BERHASIL LOGIN VIA API
        String token = data['token'];
        String name = data['user']['name'];
        int userId = data['user']['id']; 

        // 3. PROSES SIMPAN DATA USER SECARA LOKAL (Session Device)
        final prefs = await SharedPreferences.getInstance();
        
        // Disimpan sebagai 'auth_token' agar dibaca sukses oleh ProfileController
        await prefs.setInt('user_id', userId);  
        await prefs.setString('auth_token', token);  
        
        AuthState.login();

        _showSnack("Success", "Welcome back, $name!", Colors.green);
        
        // Selesai login, langsung lempar dan kunci user di halaman Home
        Get.offAllNamed('/home'); 

      } else {
        // GAGAL LOGIN (Kredensial salah)
        _showSnack("Login Failed", data['message'] ?? "Cek kembali akun anda", Colors.orange);
      }
    } catch (e) {
      print("❌ Error Koneksi Login: $e");
      _showSnack("Error", "Koneksi gagal: $e", Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  void _showSnack(String title, String msg, Color color) {
    Get.snackbar(
      title, 
      msg, 
      backgroundColor: color, 
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(15)
    );
  }

  @override
  void onClose() {
    emailC.dispose();
    passC.dispose();
    super.onClose();
  }
}
