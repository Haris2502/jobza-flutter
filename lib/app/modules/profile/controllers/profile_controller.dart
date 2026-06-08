import 'dart:convert';
import 'dart:html' as html; 
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../routes/app_pages.dart';
import '../../../routes/auth_middleware.dart';

class ProfileController extends GetxController {
  var isLoading = true.obs;
  var isSaving = false.obs;

  // State untuk Resume PDF
  var selectedResumeName = ''.obs;
  Uint8List? webSelectedBytes; 

  // State untuk Avatar Gambar
  var selectedAvatarName = ''.obs;
  Uint8List? webAvatarBytes; 

  var userData = <String, dynamic>{}.obs;

  // Sesuaikan domain backend Laravel Anda
  final String baseUrl = 'http://127.0.0.1:8000/api';
  final String storageUrl = 'http://127.0.0.1:8000/storage';

  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController bioController;
  late TextEditingController educationController;

  @override
  void onInit() {
    super.onInit();
    nameController = TextEditingController();
    phoneController = TextEditingController();
    bioController = TextEditingController();
    educationController = TextEditingController();
    fetchUserProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    bioController.dispose();
    educationController.dispose();
    super.onClose();
  }

  /// ─── AMBIL DATA PROFIL DARI API ───
  Future<void> fetchUserProfile() async {
    try {
      isLoading(true);
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      int userId = prefs.getInt('user_id') ?? 1;

      final response = await http.get(
        Uri.parse('$baseUrl/profiles/$userId'),
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);
        if (jsonResponse['data'] != null) {
          userData.value = jsonResponse['data'];
          
          nameController.text = userData['name'] ?? '';
          var profileMap = userData['user_profile'];
          if (profileMap != null) {
            phoneController.text = profileMap['phone_number'] ?? '';
            bioController.text = profileMap['bio'] ?? '';
            educationController.text = profileMap['education'] ?? '';
          }        }
      } else if (response.statusCode == 401) {
        Get.snackbar("Sesi Berakhir", "Silakan login kembali.", 
            backgroundColor: Colors.orange, colorText: Colors.white);
      }
    } catch (e) {
      debugPrint("❌ Error Fetch Profile: $e");
    } finally {
      isLoading(false);
    }
  }

  /// ─── AMBIL BERKAS AVATAR (DART:HTML WEB) ───
  Future<void> pickAvatarFile() async {
    try {
      html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
      uploadInput.accept = 'image/png, image/jpeg, image/jpg';
      uploadInput.click();

      uploadInput.onChange.listen((e) {
        final files = uploadInput.files;
        if (files != null && files.isNotEmpty) {
          final file = files[0];
          selectedAvatarName.value = file.name;

          final reader = html.FileReader();
          reader.readAsArrayBuffer(file);
          reader.onLoadEnd.listen((e) {
            webAvatarBytes = reader.result as Uint8List?;
            debugPrint("📸 Gambar Avatar berhasil dimuat ke memori browser.");
          });
        }
      });
    } catch (e) {
      debugPrint("❌ Gagal memuat gambar: $e");
    }
  }

  /// ─── AMBIL BERKAS PDF (DART:HTML WEB) ───
  Future<void> pickResumeFile() async {
    try {
      html.FileUploadInputElement uploadInput = html.FileUploadInputElement();
      uploadInput.accept = '.pdf';
      uploadInput.click();

      uploadInput.onChange.listen((e) {
        final files = uploadInput.files;
        if (files != null && files.isNotEmpty) {
          final file = files[0];
          selectedResumeName.value = file.name;

          final reader = html.FileReader();
          reader.readAsArrayBuffer(file);
          reader.onLoadEnd.listen((e) {
            webSelectedBytes = reader.result as Uint8List?;
            debugPrint("📄 File PDF berhasil dimuat ke memori browser.");
          });
        }
      });
    } catch (e) {
      debugPrint("❌ Gagal memuat berkas: $e");
    }
  }

  /// ─── UPDATE DATA & MULTIPART DATA ───
  Future<void> updateProfileData() async {
    try {
      isSaving(true);
      final prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      int userId = userData['id'] ?? prefs.getInt('user_id') ?? 1;

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/profiles/$userId'),
      );

      request.headers.addAll({
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      });

      request.fields['_method'] = 'PUT';
      request.fields['name'] = nameController.text.trim();
      request.fields['phone_number'] = phoneController.text.trim();
      request.fields['bio'] = bioController.text.trim();
      request.fields['education'] = educationController.text.trim();

      if (webAvatarBytes != null && selectedAvatarName.value.isNotEmpty) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'avatar', 
            webAvatarBytes!,
            filename: selectedAvatarName.value,
          ),
        );
      }

      if (webSelectedBytes != null && selectedResumeName.value.isNotEmpty) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'resume', 
            webSelectedBytes!,
            filename: selectedResumeName.value,
          ),
        );
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        selectedResumeName.value = '';
        selectedAvatarName.value = '';
        webSelectedBytes = null;
        webAvatarBytes = null;

        Get.back(); 
        await fetchUserProfile(); 
        
        Get.snackbar("Sukses", "Profil & Berkas berhasil diperbarui!", 
            backgroundColor: Colors.green, colorText: Colors.white);
      } else {
        Get.snackbar("Gagal", "Server merespon dengan kode: ${response.statusCode}", 
            backgroundColor: Colors.red, colorText: Colors.white);
      }
    } catch (e) {
      debugPrint("❌ Error Update Profile: $e");
    } finally {
      isSaving(false);
    }
  }

  /// ─── GETTER URL AVATAR ───
  String get fullAvatarUrl {
    var profileMap = userData['user_profile'];
    if (profileMap == null || profileMap['avatar'] == null || profileMap['avatar'].toString().isEmpty) {
      return '';
    }
    String rawAvatar = profileMap['avatar'].toString();
    return rawAvatar.startsWith('http') ? rawAvatar : '$storageUrl/$rawAvatar';
  }

  /// ─── GETTER URL RESUME UTUH ───
  String get fullResumeUrl {
    var profileMap = userData['user_profile'];
    if (profileMap == null || profileMap['resume_url'] == null || profileMap['resume_url'].toString().isEmpty) {
      return '';
    }
    String rawResume = profileMap['resume_url'].toString();
    return rawResume.startsWith('http') ? rawResume : '$storageUrl/$rawResume';
  }

  /// ─── FUNGSI UNTUK MEMBUKA/DOWNLOAD PDF ───
  Future<void> bukaResumePdf() async {
    String url = fullResumeUrl;
    if (url.isEmpty) {
      Get.snackbar("Error", "Kamu belum mengunggah file resume apa pun.", 
          backgroundColor: Colors.red, colorText: Colors.white);
      return;
    }

    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback buka di browser/platform default
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      Get.snackbar("Error", "Gagal membuka PDF: $e", 
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('token');
      await prefs.remove('access_token');
      await prefs.remove('user_id');
    } catch (_) {}
    AuthState.logout();
    Get.offAllNamed(Routes.LOGIN);
  }
}