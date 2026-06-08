import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart'; 
import '../../../data/models/job_model.dart';
import '../controllers/home_controller.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final controller = Get.find<HomeController>();
  String _selectedTag = "All Jobs";

  void _launchWhatsApp(String? phone, String jobTitle) async {
    if (phone == null || phone.isEmpty) {
      Get.snackbar(
        "Info", 
        "Nomor WhatsApp admin tidak tersedia",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber,
        colorText: Colors.black,
      );
      return;
    }

    final cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final message = "Halo Admin, saya tertarik dengan lowongan: $jobTitle";
    final url = "https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}";

    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar("Error", "Gagal membuka WhatsApp");
    }
  }

  // 🌟 TITIK 1: FUNGSI BARU UNTUK MEMBUKA LINK GOOGLE MAPS
  void _launchMaps(String? locationUrl) async {
    if (locationUrl == null || locationUrl.isEmpty) {
      Get.snackbar(
        "Info", 
        "Link lokasi tidak tersedia untuk lowongan ini",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.amber,
        colorText: Colors.black,
      );
      return;
    }

    final Uri url = Uri.parse(locationUrl.trim());

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        // Fallback jika mode eksternal gagal, coba mode bawaan platform
        await launchUrl(url, mode: LaunchMode.platformDefault);
      }
    } catch (e) {
      Get.snackbar("Error", "Gagal membuka aplikasi Google Maps");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FF),
      body: Column(
        children: [
          _buildHeader(),
          _buildCategoryFilter(),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              final filteredJobs = controller.jobList.where((job) {
                if (_selectedTag == "All Jobs") return true;
                return job.category?.toLowerCase().trim() == _selectedTag.toLowerCase().trim();
              }).toList();

              if (filteredJobs.isEmpty) {
                return const Center(
                  child: Text(
                    "Tidak ada lowongan tersedia.",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.fetchJobs(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredJobs.length,
                  itemBuilder: (context, index) => _JobCardSlider(
                    job: filteredJobs[index],
                    onTapProfile: () {
                      controller.goToAdminProfile(filteredJobs[index]);
                    },
                    onApply: () => _launchWhatsApp(
                      filteredJobs[index].adminPhone, 
                      filteredJobs[index].title ?? ""
                    ),
                    // 🌟 TITIK 2: PASANG FUNGSI DI SINI AGAR BISA DI-TAP DARI DALAM KARD
                    onTapLocation: () => _launchMaps(filteredJobs[index].location),
                    statusBadge: _buildStatusBadge(filteredJobs[index].status),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) Get.offNamed('/reels');
          if (index == 2) Get.offNamed('/profile');
        },
        selectedItemColor: const Color(0xFF2D31FA),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.explore), label: "Jobs"),
          BottomNavigationBarItem(icon: Icon(Icons.play_circle_outline), label: "Reels"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: "Profile"),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: const Color(0xFF2D31FA),
            child: const Icon(Icons.business, color: Colors.white),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Halo,", style: TextStyle(color: Colors.grey, fontSize: 12)),
              Text("Jobza Explorer 🚀", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: () => controller.fetchJobs(),
            icon: const Icon(Icons.refresh, color: Colors.grey),
          )
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: ["All Jobs", "lowongan", "freelance"].map((tag) {
          bool isSelected = _selectedTag.toLowerCase() == tag.toLowerCase();
          return GestureDetector(
            onTap: () => setState(() => _selectedTag = tag),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF2D31FA) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  if (!isSelected)
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)
                ],
              ),
              child: Center(
                child: Text(
                  tag.toUpperCase(),
                  style: TextStyle(
                    color: isSelected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatusBadge(String? status) {
    bool isOpen = status?.toLowerCase() == 'open';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 4,
            backgroundColor: isOpen ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 6),
          Text(
            status?.toUpperCase() ?? "UNKNOWN",
            style: TextStyle(
              color: isOpen ? Colors.green[700] : Colors.red[700],
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// ─── WIDGET CARD KUSTOM DENGAN MULTI-IMAGE CAROUSEL & PROFIL ADMIN ───
class _JobCardSlider extends StatefulWidget {
  final JobModel job;
  final VoidCallback onApply;
  final VoidCallback onTapProfile; 
  final VoidCallback onTapLocation; // 🌟 TAMBAHAN CALLBACK LOKASI
  final Widget statusBadge;

  const _JobCardSlider({
    Key? key,
    required this.job,
    required this.onApply,
    required this.onTapProfile, 
    required this.onTapLocation, // 🌟 WAJIB DIKIRIMKAN DI CONSTRUCTOR
    required this.statusBadge,
  }) : super(key: key);

  @override
  State<_JobCardSlider> createState() => _JobCardSliderState();
}

class _JobCardSliderState extends State<_JobCardSlider> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> images = (widget.job.imageUrls != null && widget.job.imageUrls!.isNotEmpty)
        ? widget.job.imageUrls!
        : ["https://via.placeholder.com/400x200"];

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // 🛠️ SUDAH DIPERBAIKI
        children: [
          // ─── AREA IMAGE SLIDER ───
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: SizedBox(
                  height: 220, 
                  width: double.infinity,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: images.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    physics: const BouncingScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Image.network(
                        images[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: Icon(Icons.broken_image, color: Colors.grey, size: 40),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: widget.statusBadge,
              ),
              if (images.length > 1)
                Positioned(
                  bottom: 12,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      images.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 8,
                        width: _currentPage == index ? 20 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index 
                              ? const Color(0xFF2D31FA) 
                              : Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              if (images.length > 1)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "${_currentPage + 1}/${images.length}",
                      style: const TextStyle(
                        color: Colors.white, 
                        fontSize: 10, 
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                ),
            ],
          ),
          
          // ─── AREA DATA KONTEN KARD ───
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: widget.onTapProfile,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    children: [
                      ClipOval(
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: widget.job.companyLogo != null &&
                                  widget.job.companyLogo!.isNotEmpty
                              ? Image.network(
                                  widget.job.companyLogo!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    color: const Color(0xFF2D31FA)
                                        .withOpacity(0.1),
                                    child: const Icon(
                                        Icons.admin_panel_settings,
                                        size: 16,
                                        color: Color(0xFF2D31FA)),
                                  ),
                                )
                              : Container(
                                  color: const Color(0xFF2D31FA)
                                      .withOpacity(0.1),
                                  child: const Icon(
                                      Icons.admin_panel_settings,
                                      size: 16,
                                      color: Color(0xFF2D31FA)),
                                ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start, // 🛠️ SUDAH DIPERBAIKI
                        children: [
                          Text(
                            widget.job.adminName ?? "Posted by Admin",
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                          Text(
                            widget.job.adminPhone ?? "No Contact",
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D31FA).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          "#${widget.job.category?.toLowerCase() ?? 'job'}",
                          style: const TextStyle(
                            color: Color(0xFF2D31FA),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 24, thickness: 0.8, color: Color(0xFFECEFF1)),
                
              Text(
                widget.job.title ?? "-",
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
                
              // ─── AREA LOKASI & GAJI (SUDAH BISA DIKLIK) ───
              Row(
                children: [
                  // 🌟 TITIK 3: MEMBUNGKUS AREA BARIS LOKASI DENGAN GESTUREDTECTOR KUSTOM
                  GestureDetector(
                    onTap: widget.onTapLocation,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                      color: Colors.transparent, // Mengaktifkan area hit sentuh agar mudah di-tap
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.location_on, size: 16, color: Colors.red), // Diubah merah agar memikat
                          SizedBox(width: 4),
                          Text(
                            "Alamat Lokasi", 
                            style: TextStyle(
                              color: Color(0xFF2D31FA), // Diubah biru/indigo agar terlihat seperti link
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline, // Efek garis bawah link
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.payments_outlined, size: 16, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    widget.job.salary ?? "Negotiable",
                    style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
                
              const Text(
                "Deskripsi:",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 4),
              Text(
                widget.job.description ?? "Tidak ada deskripsi pekerjaan.",
                style: const TextStyle(fontSize: 13, color: Colors.black54, height: 1.4),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 20),
                
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: widget.onApply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D31FA),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                  ),
                  child: Text(
                    widget.job.category?.toLowerCase().trim() == 'freelance' 
                        ? "CHAT ADMIN" 
                        : "APPLY NOW",
                    style: const TextStyle(
                      color: Colors.white, 
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ],
    ),
  );
}
}