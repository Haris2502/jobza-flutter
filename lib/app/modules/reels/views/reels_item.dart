import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:get/get.dart'; 
import '../../../data/models/reels_model.dart';
import '../controllers/reels_controller.dart'; 

class ReelsItem extends StatefulWidget {
  final ReelsModel reel;
  const ReelsItem({Key? key, required this.reel}) : super(key: key);

  @override
  _ReelsItemState createState() => _ReelsItemState();
}

class _ReelsItemState extends State<ReelsItem> {
  late VideoPlayerController _videoController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    if (widget.reel.videoUrl != null && widget.reel.videoUrl!.isNotEmpty) {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(widget.reel.videoUrl!))
        ..initialize().then((_) {
          if (mounted) {
            setState(() {
              _isInitialized = true;
              _videoController.setLooping(true);
              _videoController.play();
              _videoController.setVolume(1.0);  
            });
          }
        }).catchError((error) {
          debugPrint("Gagal memuat video: $error");
        });
    }
  }

  @override
  void dispose() {
    if (_isInitialized) {
      _videoController.pause(); 
      _videoController.dispose();
    }
    super.dispose();
  }

  Future<void> _launchWhatsApp() async {
    final phone = widget.reel.adminPhone?.replaceAll(RegExp(r'[^0-9]'), '') ?? "";
    final message = "Halo, saya tertarik dengan ${widget.reel.category}: ${widget.reel.title}";
    final url = "https://wa.me/$phone?text=${Uri.encodeComponent(message)}";
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar("Error", "Gagal membuka WhatsApp");
    }
  }

  bool _isLikelyUrl(String text) {
    return text.startsWith('http://') || 
           text.startsWith('https://') || 
           (!text.contains(' ') && text.contains('.'));
  }

  Future<void> _launchMaps(String? locationData) async {
    if (locationData == null || locationData.trim().isEmpty) {
      Get.snackbar(
        "Info",
        "Data lokasi tidak tersedia",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber,
        colorText: Colors.black,
      );
      return;
    }

    String cleanLocation = locationData.trim();
    Uri url;

    if (cleanLocation.startsWith('http://') || cleanLocation.startsWith('https://')) {
      url = Uri.parse(cleanLocation);
    } else if (!cleanLocation.contains(' ') && cleanLocation.contains('.')) {
      // Deteksi domain tanpa protocol (misal: maps.google.com/...)
      url = Uri.parse('https://$cleanLocation');
    } else {
      // Teks biasa → cari via Google Maps search
      final encodedLocation = Uri.encodeComponent(cleanLocation);
      url = Uri.parse("https://www.google.com/maps/search/?api=1&query=$encodedLocation");
    }

    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      try {
        await launchUrl(url, mode: LaunchMode.platformDefault);
      } catch (e2) {
        debugPrint("Error membuka maps: $e2");
        Get.snackbar(
          "Error",
          "Gagal membuka Google Maps",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    }
  }

  String _resolveLogoUrl(String raw) {
    if (raw.startsWith('http://') || raw.startsWith('https://')) return raw;
    final base = raw.startsWith('/') ? "http://jobza_app.test" : "http://jobza_app.test/";
    return "$base$raw";
  }

  @override
  Widget build(BuildContext context) {
    final ReelsController controller = Get.find<ReelsController>();
    final int reelId = widget.reel.id ?? 0; 

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Video Background
        _isInitialized
            ? FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController.value.size.width,
                  height: _videoController.value.size.height,
                  child: VideoPlayer(_videoController),
                ),
              )
            : Container( 
                color: Colors.black,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),

        // 2. Overlay Gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.2),
                Colors.black.withOpacity(0.8),
              ],
            ),
          ),
        ),

        // 3. Right Action Buttons (Like, Save, & Profile Admin)
        Positioned(
          right: 15,
          bottom: 120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // ── TOMBOL LIKE SINKRON ──
              Obx(() {
                final isLiked = controller.likedReelsIds.contains(reelId);
                // Mengambil data counter langsung dari list controller yang reaktif
                final index = controller.reelsList.indexWhere((r) => r.id == reelId);
                int totalLikes = (index != -1) 
                    ? (controller.reelsList[index].likesCount ?? 0) 
                    : (widget.reel.likesCount ?? 0);

                return _buildSideButton(
                  isLiked ? Icons.favorite : Icons.favorite_outline, 
                  "$totalLikes", 
                  iconColor: isLiked ? Colors.red : Colors.white,
                  onTap: () => controller.toggleLike(reelId),
                );
              }),
              const SizedBox(height: 20),
              
              // ── TOMBOL SAVE SINKRON ──
              Obx(() {
                final isSaved = controller.savedReelsIds.contains(reelId);
                // Mengambil data counter langsung dari list controller yang reaktif
                final index = controller.reelsList.indexWhere((r) => r.id == reelId);
                int totalSaves = (index != -1) 
                    ? (controller.reelsList[index].savesCount ?? 0) 
                    : (widget.reel.savesCount ?? 0);

                return _buildSideButton(
                  isSaved ? Icons.bookmark : Icons.bookmark_outline, 
                  "$totalSaves", 
                  iconColor: isSaved ? Colors.amber : Colors.white,
                  onTap: () => controller.toggleSave(reelId),
                );
              }),
              const SizedBox(height: 25),
              GestureDetector(
                onTap: () {
                  Get.toNamed(
                    '/admin-profile',
                    arguments: {
                      'admin_id': widget.reel.createdBy ?? widget.reel.id ?? 1, 
                      'admin_name': widget.reel.adminName ?? "Admin Jobza", 
                      'company_name': widget.reel.companyName ?? "Nama Perusahaan Tidak Tersedia", 
                      'admin_email': widget.reel.adminEmail ?? "Email Tidak Tersedia",
                      'admin_phone': widget.reel.adminPhone ?? "-",
                      'office_address': widget.reel.officeAddress ?? "Alamat Tidak Tersedia",
                      'company_website': widget.reel.companyWebsite ?? "-",
                      'industry_type': widget.reel.industryType ?? "Umum",
                      'company_description': widget.reel.companyDescription ?? "-",
                      'company_logo': widget.reel.companyLogo ?? '',
                    },
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: ClipOval(
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: widget.reel.companyLogo != null &&
                              widget.reel.companyLogo!.isNotEmpty
                          ? Image.network(
                              _resolveLogoUrl(widget.reel.companyLogo!),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                color: const Color(0xFF2D31FA),
                                child: const Icon(Icons.person,
                                    color: Colors.white, size: 24),
                              ),
                            )
                          : Container(
                              color: const Color(0xFF2D31FA),
                              child: const Icon(Icons.person,
                                  color: Colors.white, size: 24),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // 4. Job Description Info Block
        Positioned(
          bottom: 30,
          left: 15,
          right: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildBadge(widget.reel.category?.toUpperCase() ?? "JOB", Colors.white24),
                  const SizedBox(width: 8),
                  _buildBadge(
                    widget.reel.status?.toUpperCase() ?? "OPEN",
                    widget.reel.status?.toLowerCase() == 'open' ? const Color(0xFF2D31FA).withOpacity(0.8) : Colors.red.withOpacity(0.7),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.reel.title ?? "-",
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: () => _launchMaps(widget.reel.location), 
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      color: Colors.transparent, 
                      child: Row(
                        children: [
                          const Icon(Icons.location_on, color: Colors.redAccent, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            (widget.reel.location != null && 
                             _isLikelyUrl(widget.reel.location!))
                                ? "Alamat Lokasi" 
                                : (widget.reel.location ?? "Alamat Lokasi"), 
                            style: const TextStyle(
                              color: Color(0xFF6C70FF), 
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline, 
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 15), 
                  
                  const Icon(Icons.payments, color: Colors.greenAccent, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    widget.reel.salary ?? "Nego", 
                    style: const TextStyle(color: Colors.greenAccent, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                widget.reel.description ?? "",
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _launchWhatsApp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D31FA),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    widget.reel.category == 'lowongan' ? "APPLY NOW" : "CHAT ADMIN",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(5)),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSideButton(IconData icon, String label, {Color iconColor = Colors.white, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 5),
          Text(
            label, 
            style: const TextStyle(
              color: Colors.white, 
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}