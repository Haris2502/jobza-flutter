import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart'; // Dibutuhkan untuk mendeteksi kIsWeb
import '../../../data/models/job_model.dart';

class HomeController extends GetxController {
  var isLoading = true.obs;
  var jobList = <JobModel>[].obs;

  @override
  void onInit() {
    fetchJobs();
    super.onInit();
  }

  Future<void> fetchJobs() async {
    try {
      isLoading(true);
      
      // Menggunakan IP 10.0.2.2 untuk Android Emulator, atau 127.0.0.1 untuk Web Chrome
      String apiUrl = "http://10.0.2.2:8000/api/jobs"; 
      
      if (kIsWeb) {
        apiUrl = "http://127.0.0.1:8000/api/jobs"; 
      }

      print("Menghubungkan ke API Laravel di: $apiUrl ...");

      var response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ).timeout(const Duration(seconds: 15));

      print("Laravel Response Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        var responseBody = json.decode(response.body);
        
        if (responseBody != null && responseBody['data'] != null) {
          Iterable listData = responseBody['data'];
          
          var parsedJobs = listData.map((e) {
            try {
              return JobModel.fromJson(e);
            } catch (modelError) {
              print("❌ Gagal mapping data dari database: $modelError");
              print("Payload Baris Bermasalah: $e");
              return null;
            }
          }).whereType<JobModel>().toList();

          jobList.assignAll(parsedJobs);
          print("🎉 Berhasil memuat ${jobList.length} lowongan dari database ke view.");
        } else {
          print("Response sukses tapi key 'data' kosong.");
          jobList.clear();
        }
      } else {
        print("Server error saat mengambil data: ${response.statusCode}");
        jobList.clear();
      }
    } on TimeoutException catch (_) {
      print("🚨 Error: Waktu tunggu habis (Timeout). Pastikan server Laravel kamu masih aktif berjalan!");
      jobList.clear();
    } catch (e) {
      print("🚨 Error koneksi atau sistem Flutter: $e");
      jobList.clear();
    } finally {
      isLoading(false);
    }
  }

  // ─── ✨ FIX FINAL: SINKRONISASI MAP ARTIFACTS DENGAN KEY PROFIL ───
  void goToAdminProfile(JobModel job) {
    // Kita kirim kembali dalam bentuk Map untuk menghindari TypeError,
    // namun dengan nilai fallback yang rapi agar data terisi ke profil.
    Get.toNamed(
      '/admin-profile',
      arguments: {
        'admin_id': job.adminId ?? 1, // Menyediakan ID fallback agar tidak kosong
        'admin_name': job.adminName ?? 'Nama Tidak Diketahui',
        'company_name': job.companyName ?? 'Perusahaan Tidak Terdaftar',
        'admin_email': job.adminEmail ?? 'Email Tidak Tersedia',
        'admin_phone': job.adminPhone ?? '-',
        'office_address': job.officeAddress ?? 'Alamat Tidak Tersedia',
        'company_website': job.companyWebsite ?? '-',
        'industry_type': job.industryType ?? '-',
        'company_description': job.companyDescription ?? '-',
        'company_logo': job.companyLogo ?? '',
      },
    );
  }
}