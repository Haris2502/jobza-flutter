import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart'; // Wajib ada
import 'app/routes/app_pages.dart';
import 'app/routes/auth_middleware.dart';

void main() async {
  // 1. Pastikan binding Flutter sudah siap
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inisialisasi GetStorage sebelum runApp dijalankan
  await GetStorage.init(); 

  // 3. Muat status autentikasi dari penyimpanan lokal
  await AuthState.load();

  runApp(
    GetMaterialApp(
      debugShowCheckedModeBanner: false, 
      title: "Jobza",
      initialRoute: AppPages.INITIAL,
      getPages: AppPages.routes,
    ),
  );
}