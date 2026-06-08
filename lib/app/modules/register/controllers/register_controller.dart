import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../routes/app_pages.dart';

class RegisterController extends GetxController {
  var isLoading = false.obs;

  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();

  final String url = "http://localhost:8000/api/register";

  Future<void> register() async {
    if (nameC.text.isEmpty || emailC.text.isEmpty || passC.text.isEmpty) {
      _showSnack("Error", "Semua kolom wajib diisi!", Colors.red);
      return;
    }

    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': nameC.text,
          'email': emailC.text,
          'password': passC.text,
          'password_confirmation': passC.text, // Laravel butuh ini
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 || response.statusCode == 200) {
        _showSnack("Berhasil", "Akun berhasil dibuat! Silakan login.", Colors.green);
        // Tunggu 1.5 detik lalu pindah ke halaman login
        Future.delayed(const Duration(milliseconds: 1500), () {
          Get.offNamed(Routes.LOGIN);
        });
      } else {
        String msg = data['errors'] != null ? data['errors'].values.first[0] : data['message'];
        _showSnack("Gagal", msg, Colors.orange);
      }
    } catch (e) {
      _showSnack("Error", "Gagal terhubung ke server", Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  void _showSnack(String title, String msg, Color color) {
    Get.snackbar(title, msg, backgroundColor: color, colorText: Colors.white, margin: const EdgeInsets.all(15));
  }
}