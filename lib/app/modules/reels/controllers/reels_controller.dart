import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../data/models/reels_model.dart';

class ReelsController extends GetxController {
  var reelsList = <ReelsModel>[].obs;
  var savedReelsList = <ReelsModel>[].obs; // Penampung khusus reels yang disimpan user (untuk halaman profil)
  
  var isLoading = true.obs;
  var isSavedLoading = true.obs; // Loading khusus halaman profil

  var likedReelsIds = <int>{}.obs;
  var savedReelsIds = <int>{}.obs;

  /// Menggabungkan savedReelsList (dari API khusus) dengan filter dari reelsList (berdasarkan savedReelsIds)
  List<ReelsModel> get displaySavedReels {
    // 1. Ambil dari reelsList utama yang sesuai dengan savedReelsIds
    final fromMain = reelsList.where((r) => r.id != null && savedReelsIds.contains(r.id)).toList();
    // 2. Tambah dari savedReelsList yang belum tercakup di atas
    final existingIds = fromMain.map((r) => r.id).toSet();
    final extras = savedReelsList.where((r) => r.id != null && !existingIds.contains(r.id)).toList();
    return [...fromMain, ...extras];
  }

  bool get isSavedEmpty => savedReelsList.isEmpty && savedReelsIds.isEmpty;

  final Map<int, DateTime> _lockedLikeIds = {};
  final Map<int, DateTime> _lockedSaveIds = {};

  final String baseUrl = 'http://127.0.0.1:8000/api';
  var currentUserId = 0.obs; 
  String? _authToken;

  Timer? _refreshTimer;
  final PageController pageController = PageController();

  @override
  void onInit() {
    initUserController();
    super.onInit();
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    pageController.dispose();
    super.onClose();
  }

  void scrollToReel(int reelId) {
    final index = reelsList.indexWhere((r) => r.id == reelId);
    if (index != -1 && pageController.hasClients) {
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> initUserController() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      _authToken = prefs.getString('token') ?? prefs.getString('auth_token') ?? prefs.getString('access_token');

      int savedId = prefs.getInt('user_id') ?? 0;
      if (savedId == 0) {
        String? stringId = prefs.getString('user_id');
        if (stringId != null) savedId = int.tryParse(stringId) ?? 0;
      }

      currentUserId.value = savedId;
      print("User Terdeteksi Aktif ID: ${currentUserId.value}");

      await fetchReels(isFirstLoad: true);
      await fetchSavedReels(); // Ambil data simpanan pertama kali
    } catch (e) {
      print("Error mengambil session user: $e");
    }
  }

  /// Mulai polling reels — hanya dipanggil saat ReelsView aktif
  void startPolling() {
    _refreshTimer?.cancel();
    _refreshTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      fetchReels(isFirstLoad: false);
    });
  }

  /// Hentikan polling — dipanggil saat ReelsView tidak aktif
  void stopPolling() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }

  Map<String, String> _getHeaders() {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-Requested-With': 'XMLHttpRequest',
    };
    if (_authToken != null && _authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  List<int> _parseRawIdList(List<dynamic>? rawList) {
    if (rawList == null) return [];
    return rawList.map((e) => int.tryParse(e.toString()) ?? 0).where((id) => id != 0).toList();
  }

  /// Fungsi Mengambil Semua Reels (Berjalan otomatis di Background Polling)
  Future<void> fetchReels({bool isFirstLoad = false}) async {
    try {
      if (isFirstLoad) isLoading(true);
      final response = await http.get(Uri.parse('$baseUrl/reels'), headers: _getHeaders());
      
      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);
        List rawData = jsonResponse['data'] ?? []; 
        var fetchedData = rawData.map((data) => ReelsModel.fromJson(data)).toList();

        final now = DateTime.now();

        if (isFirstLoad || reelsList.isEmpty) {
          reelsList.assignAll(fetchedData);
          likedReelsIds.clear();
          savedReelsIds.clear();
          
          for (var reel in fetchedData) {
            if (reel.id == null) continue;
            List<int> cleanLikedBy = _parseRawIdList(reel.likedBy);
            List<int> cleanSavedBy = _parseRawIdList(reel.savedBy);
            
            if (cleanLikedBy.contains(currentUserId.value)) likedReelsIds.add(reel.id!);
            if (cleanSavedBy.contains(currentUserId.value)) savedReelsIds.add(reel.id!);
          }
        } else {
          for (var newData in fetchedData) {
            int idx = reelsList.indexWhere((element) => element.id == newData.id);
            if (idx != -1) {
              bool isLikeLocked = _lockedLikeIds.containsKey(newData.id) && 
                  now.difference(_lockedLikeIds[newData.id]!).inSeconds < 8;
                  
              bool isSaveLocked = _lockedSaveIds.containsKey(newData.id) && 
                  now.difference(_lockedSaveIds[newData.id]!).inSeconds < 8;

              if (!isLikeLocked) {
                reelsList[idx].likesCount = newData.likesCount;
                if (newData.likedBy != null) {
                  reelsList[idx].likedBy = newData.likedBy;
                  List<int> cleanNewLikedBy = _parseRawIdList(newData.likedBy);
                  if (cleanNewLikedBy.contains(currentUserId.value)) {
                    likedReelsIds.add(newData.id!);
                  } else {
                    likedReelsIds.remove(newData.id!);
                  }
                }
              }
              
              if (!isSaveLocked) {
                reelsList[idx].savesCount = newData.savesCount;
                if (newData.savedBy != null) {
                  reelsList[idx].savedBy = newData.savedBy;
                  List<int> cleanNewSavedBy = _parseRawIdList(newData.savedBy);
                  if (cleanNewSavedBy.contains(currentUserId.value)) {
                    savedReelsIds.add(newData.id!);
                  } else {
                    savedReelsIds.remove(newData.id!);
                  }
                }
              }

              reelsList[idx].title = newData.title;
              reelsList[idx].description = newData.description;
              reelsList[idx].status = newData.status;
              reelsList[idx].location = newData.location;
              reelsList[idx].salary = newData.salary;
            } else {
              reelsList.add(newData);
            }
          }
        }

        likedReelsIds.refresh();
        savedReelsIds.refresh();
        reelsList.refresh();
      }
    } catch (e) {
      print("Error Fetch All: $e");
    } finally {
      if (isFirstLoad) isLoading(false);
    }
  }

  /// Fungsi Khusus Mengambil Daftar Reels yang disimpan User (Dipanggil di halaman Profil)
  Future<void> fetchSavedReels() async {
    if (currentUserId.value == 0) {
      isSavedLoading(false);
      return;
    }
    try {
      isSavedLoading(true);
      final response = await http.post(
        Uri.parse('$baseUrl/reels/saved'),
        headers: _getHeaders(),
        body: json.encode({'user_id': currentUserId.value}),
      );

      if (response.statusCode == 200) {
        var jsonResponse = json.decode(response.body);
        List rawData = jsonResponse['data'] ?? [];
        var fetchedSaved = rawData.map((data) => ReelsModel.fromJson(data)).toList();
        
        savedReelsList.assignAll(fetchedSaved);
        
        for (var reel in fetchedSaved) {
          if (reel.id != null) savedReelsIds.add(reel.id!);
        }
        savedReelsIds.refresh();
        savedReelsList.refresh();
      }
    } catch (e) {
      print("Error Fetch Saved Reels: $e");
    } finally {
      isSavedLoading(false);
    }
  }

  Future<void> toggleLike(int reelId) async {
    if (currentUserId.value == 0) return;

    _lockedLikeIds[reelId] = DateTime.now();
    int index = reelsList.indexWhere((r) => r.id == reelId);
    if (index == -1) return;

    bool isCurrentlyLiked = likedReelsIds.contains(reelId);
    if (isCurrentlyLiked) {
      likedReelsIds.remove(reelId);
      if (reelsList[index].likesCount != null && reelsList[index].likesCount! > 0) {
        reelsList[index].likesCount = reelsList[index].likesCount! - 1;
      }
    } else {
      likedReelsIds.add(reelId);
      reelsList[index].likesCount = (reelsList[index].likesCount ?? 0) + 1;
    }
    likedReelsIds.refresh();
    reelsList.refresh();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reels/$reelId/like'),
        headers: _getHeaders(),
        body: json.encode({'user_id': currentUserId.value}), 
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        var jsonResponse = json.decode(response.body);
        reelsList[index].likesCount = jsonResponse['likes_count'];
        if (jsonResponse['liked_by'] != null) {
          List<dynamic> resLiked = jsonResponse['liked_by'];
          reelsList[index].likedBy = resLiked.map((e) => int.tryParse(e.toString()) ?? 0).toList();
        }
        reelsList.refresh();
      } else {
        _rollbackLike(reelId, index, isCurrentlyLiked);
      }
    } catch (e) {
      _rollbackLike(reelId, index, isCurrentlyLiked);
    } finally {
      Future.delayed(const Duration(seconds: 5), () {
        _lockedLikeIds.remove(reelId);
      });
    }
  }

  Future<void> toggleSave(int reelId) async {
    if (currentUserId.value == 0) return;

    _lockedSaveIds[reelId] = DateTime.now();
    int index = reelsList.indexWhere((r) => r.id == reelId);
    if (index == -1) return;

    final targetReel = reelsList[index];
    bool isCurrentlySaved = savedReelsIds.contains(reelId);

    // ── PROSES MENYALIN DATA SECARA INSTAN KE PROFILE (OPTIMISTIC UPDATE) ──
    if (isCurrentlySaved) {
      // Hapus dari list profil & marker ID di UI duluan
      savedReelsIds.remove(reelId);
      savedReelsList.removeWhere((reel) => reel.id == reelId);
      
      if (targetReel.savesCount != null && targetReel.savesCount! > 0) {
        targetReel.savesCount = targetReel.savesCount! - 1;
      }
    } else {
      // Masukkan / Copy langsung objek Reels ke list profil di UI detik ini juga
      savedReelsIds.add(reelId);
      
      bool alreadyInList = savedReelsList.any((reel) => reel.id == reelId);
      if (!alreadyInList) {
        savedReelsList.add(targetReel); 
      }
      
      targetReel.savesCount = (targetReel.savesCount ?? 0) + 1;
    }

    // Refresh state RX GetX agar tampilan profile_view otomatis berubah secara realtime
    savedReelsIds.refresh();
    savedReelsList.refresh();
    reelsList.refresh();

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/reels/$reelId/save'),
        headers: _getHeaders(),
        body: json.encode({'user_id': currentUserId.value}), 
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        var jsonResponse = json.decode(response.body);
        reelsList[index].savesCount = jsonResponse['saves_count'];
        if (jsonResponse['saved_by'] != null) {
          List<dynamic> resSaved = jsonResponse['saved_by'];
          reelsList[index].savedBy = resSaved.map((e) => int.tryParse(e.toString()) ?? 0).toList();
        }
        reelsList.refresh();
        
        // Tetap fetch ulang untuk menyelaraskan data final dengan database
        fetchSavedReels();
      } else {
        // Jika server menolak/error, batalkan salinan data (Rollback)
        _rollbackSave(reelId, index, isCurrentlySaved);
      }
    } catch (e) {
      // Jika koneksi internet bermasalah, batalkan salinan data (Rollback)
      _rollbackSave(reelId, index, isCurrentlySaved);
    } finally {
      Future.delayed(const Duration(seconds: 5), () {
        _lockedSaveIds.remove(reelId);
      });
    }
  }

  void _rollbackLike(int reelId, int index, bool wasLikedBefore) {
    if (wasLikedBefore) {
      likedReelsIds.add(reelId);
      reelsList[index].likesCount = (reelsList[index].likesCount ?? 0) + 1;
    } else {
      likedReelsIds.remove(reelId);
      if (reelsList[index].likesCount != null && reelsList[index].likesCount! > 0) {
        reelsList[index].likesCount = reelsList[index].likesCount! - 1;
      }
    }
    likedReelsIds.refresh();
    reelsList.refresh();
  }

  void _rollbackSave(int reelId, int index, bool wasSavedBefore) {
    int targetIdx = reelsList.indexWhere((r) => r.id == reelId);
    if (targetIdx == -1) return;

    if (wasSavedBefore) {
      // Kembalikan objek ke daftar simpanan jika aksi unsave ternyata gagal di backend
      savedReelsIds.add(reelId);
      bool alreadyInList = savedReelsList.any((reel) => reel.id == reelId);
      if (!alreadyInList) {
        savedReelsList.add(reelsList[targetIdx]);
      }
      reelsList[targetIdx].savesCount = (reelsList[targetIdx].savesCount ?? 0) + 1;
    } else {
      // Buang objek dari daftar simpanan jika aksi save ternyata gagal di backend
      savedReelsIds.remove(reelId);
      savedReelsList.removeWhere((reel) => reel.id == reelId);
      if (reelsList[targetIdx].savesCount != null && reelsList[targetIdx].savesCount! > 0) {
        reelsList[targetIdx].savesCount = reelsList[targetIdx].savesCount! - 1;
      }
    }
    savedReelsIds.refresh();
    savedReelsList.refresh();
    reelsList.refresh();
  }
}