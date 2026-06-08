import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/profile_controller.dart';
import '../../reels/controllers/reels_controller.dart';
import '../../../data/models/reels_model.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. SESUAIKAN BASE URL BACKEND ANDA DI SINI
    // Contoh jika menggunakan localhost Laravel/Express, sesuaikan port-nya.
    const String baseUrl = "http://localhost:8000"; 

    final controller = Get.put(ProfileController());

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FD),
        appBar: AppBar(
          title: const Text('Profile', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          backgroundColor: Colors.white,
          elevation: 0,
          automaticallyImplyLeading: false, 
          actions: [
            IconButton(
              onPressed: () => _showLogoutDialog(context, controller),
              icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              tooltip: "Logout",
            ),
          ],
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF2D31FA)));
          }

          final user = controller.userData;
          final profile = user['user_profile'] ?? {};

          return Column(
            children: [
              Expanded(
                child: NestedScrollView(
                  headerSliverBuilder: (context, innerBoxIsScrolled) {
                    return [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 35,
                                    backgroundColor: Colors.grey[200],
                                    backgroundImage: controller.fullAvatarUrl.isNotEmpty
                                        ? NetworkImage(controller.fullAvatarUrl)
                                        : null,
                                    child: controller.fullAvatarUrl.isEmpty
                                        ? const Icon(Icons.person, size: 35, color: Colors.grey)
                                        : null,
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(user['name'] ?? '-', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 3),
                                        Text(user['email'] ?? '-', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                                        const SizedBox(height: 3),
                                        Text(profile['phone_number'] ?? '-', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 25),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _showEditBottomSheet(context, controller), 
                                      icon: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF2D31FA)),
                                      label: const Text("Edit Profile", style: TextStyle(color: Color(0xFF2D31FA), fontWeight: FontWeight.bold)),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(color: Color(0xFF2D31FA), width: 1.5),
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => controller.bukaResumePdf(), 
                                      icon: const Icon(Icons.file_present_rounded, size: 18, color: Colors.white),
                                      label: const Text("My Resume", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF2D31FA),
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                        elevation: 0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _SliverAppBarDelegate(
                          TabBar(
                            labelColor: const Color(0xFF2D31FA),
                            unselectedLabelColor: Colors.grey,
                            indicatorColor: const Color(0xFF2D31FA),
                            indicatorWeight: 3,
                            tabs: const [
                              Tab(child: Text("About Me", style: TextStyle(fontWeight: FontWeight.bold))),
                              Tab(child: Text("Saved Reels", style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                          ),
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    children: [
                      // ─── TAB 1: ABOUT ME ───
                      SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Bio Singkat", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text(profile['bio'] ?? 'Belum ada bio singkat.', style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.4)),
                            const SizedBox(height: 25),
                            const Text("Education", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(10)),
                                  child: const Icon(Icons.school, color: Color(0xFF2D31FA)),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(profile['education'] ?? '-', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                                      const Text("Pendidikan Terakhir", style: TextStyle(fontSize: 13, color: Colors.grey)),
                                    ],
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 25),
                            const Text("Resume", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),
                            InkWell(
                              onTap: () => controller.bukaResumePdf(),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(15),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 30),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            profile['resume_url'] != null && profile['resume_url'].toString().isNotEmpty 
                                                ? profile['resume_url'].toString().split('/').last 
                                                : "Belum unggah resume.pdf", 
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const Text("CV / Resume Terlampir", style: TextStyle(fontSize: 12, color: Colors.grey)),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // ─── TAB 2: SAVED REELS ───
                      Obx(() {
                        final reelsCtrl = Get.find<ReelsController>();

                        if (reelsCtrl.isSavedLoading.value) {
                          return const Center(
                            child: CircularProgressIndicator(color: Color(0xFF2D31FA)),
                          );
                        }

                        final savedList = reelsCtrl.displaySavedReels;

                        if (savedList.isEmpty && reelsCtrl.isSavedEmpty) {
                          return const Center(
                            child: Text(
                              "Belum ada reels yang disimpan", 
                              style: TextStyle(color: Colors.grey),
                            ),
                          );
                        }

                        if (savedList.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(color: Color(0xFF2D31FA)),
                          );
                        }

                        return GridView.builder(
                          padding: const EdgeInsets.all(4),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,         
                            crossAxisSpacing: 4,       
                            mainAxisSpacing: 4,        
                            childAspectRatio: 9 / 14,  
                          ),
                          itemCount: savedList.length,
                          itemBuilder: (context, index) {
                            final ReelsModel reel = savedList[index];
                            String rawThumbnail = reel.thumbnailUrl ?? '';
                            String fullThumbnailUrl = '';

                            if (rawThumbnail.isNotEmpty) {
                              if (rawThumbnail.startsWith('http://') || rawThumbnail.startsWith('https://')) {
                                fullThumbnailUrl = rawThumbnail;
                              } else {
                                String cleanPath = rawThumbnail.startsWith('/') ? rawThumbnail : '/$rawThumbnail';
                                fullThumbnailUrl = '$baseUrl$cleanPath';
                              }
                            }

                            return InkWell(
                              onTap: () => Get.toNamed('/reels', arguments: {'reelId': reel.id}),
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: Container(
                                      color: Colors.grey[200],
                                      child: fullThumbnailUrl.isNotEmpty
                                          ? Image.network(
                                              fullThumbnailUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) {
                                                return Container(
                                                  color: Colors.grey[300],
                                                  child: const Icon(Icons.broken_image, color: Colors.grey),
                                                );
                                              },
                                            )
                                          : const Icon(Icons.video_collection_rounded, color: Colors.grey),
                                    ),
                                  ),
                                  const Positioned(
                                    top: 6,
                                    right: 6,
                                    child: Icon(
                                      Icons.play_circle_outline_rounded,
                                      color: Colors.white,
                                      size: 18,
                                      shadows: [
                                        Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(1, 1))
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          colors: [Colors.black, Colors.transparent],
                                        ),
                                      ),
                                      padding: const EdgeInsets.fromLTRB(6, 12, 6, 6),
                                      child: Text(
                                        reel.title ?? '',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
        
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.15),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: 2, 
            backgroundColor: Colors.white, 
            selectedItemColor: const Color(0xFF2D31FA), 
            unselectedItemColor: Colors.grey.shade600, 
            type: BottomNavigationBarType.fixed, 
            elevation: 0, 
            onTap: (index) {
              if (index == 0) Get.offNamed('/home');
              if (index == 1) Get.offNamed('/reels'); 
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.explore_outlined), 
                activeIcon: Icon(Icons.explore),
                label: "Jobs",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.play_circle_outline), 
                activeIcon: Icon(Icons.play_circle_fill),
                label: "Reels",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline), 
                activeIcon: Icon(Icons.person),
                label: "Profile",
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── LOGOUT DIALOG ───
  void _showLogoutDialog(BuildContext context, ProfileController controller) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Logout"),
        content: const Text("Apakah kamu yakin ingin keluar?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Batal", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // ─── BOTTOM SHEET EDIT ───
  void _showEditBottomSheet(BuildContext context, ProfileController controller) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF8F9FD),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            top: 20, left: 20, right: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Edit Data Profil & Resume",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F2942)),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close, size: 18, color: Color(0xFF0F2942)),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFE8EEF8),
                        padding: const EdgeInsets.all(8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF4FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Obx(() => CircleAvatar(
                        radius: 32,
                        backgroundColor: const Color(0xFF1E212A),
                        backgroundImage: controller.fullAvatarUrl.isNotEmpty
                            ? NetworkImage(controller.fullAvatarUrl)
                            : null,
                        child: controller.fullAvatarUrl.isEmpty
                            ? const Icon(Icons.person, size: 30, color: Colors.white)
                            : null,
                      )),
                      const SizedBox(width: 15),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Profile Photo",
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF4A5F73)),
                            ),
                            SizedBox(height: 2),
                            Text(
                              "Recommended\nsize: 200×200px",
                              style: TextStyle(fontSize: 13, color: Color(0xFF7A8F9E), height: 1.2),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () => controller.pickAvatarFile(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0002D9),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                          elevation: 0,
                        ),
                        child: const Text("Update", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
                
                Obx(() => controller.selectedAvatarName.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.only(top: 6, left: 10),
                        child: Text(
                          "Terpilih: ${controller.selectedAvatarName.value}",
                          style: const TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.w500),
                        ),
                      )
                    : const SizedBox()),
                const SizedBox(height: 20),

                _buildFormInput("Name", controller.nameController, Icons.person_outline_rounded),
                _buildFormInput("Phone", controller.phoneController, Icons.phone_outlined, keyboardType: TextInputType.phone),
                _buildFormInput("Education", controller.educationController, Icons.school_outlined),
                _buildFormInput("Bio", controller.bioController, null, maxLines: 3),

                const Text("Resume", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF5E7185))),
                const SizedBox(height: 6),
                InkWell(
                  onTap: () => controller.pickResumeFile(),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F6FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFC4D1EB), width: 1.5),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0002D9).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.upload_file_rounded, color: Color(0xFF0002D9), size: 24),
                        ),
                        const SizedBox(height: 12),
                        Obx(() => Text(
                          controller.selectedResumeName.value.isNotEmpty
                              ? controller.selectedResumeName.value
                              : "Upload Resume PDF",
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A334E)),
                          textAlign: TextAlign.center,
                        )),
                        const SizedBox(height: 4),
                        const Text("Maximum file size 5MB", style: TextStyle(fontSize: 12, color: Color(0xFF7A8F9E))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                
                Obx(() => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: controller.isSaving.value ? null : () => controller.updateProfileData(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0002D9),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: controller.isSaving.value 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("Simpan Perubahan", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                )),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFormInput(
    String label, 
    TextEditingController txtController, 
    IconData? prefixIcon, 
    {TextInputType keyboardType = TextInputType.text, int maxLines = 1}
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF5E7185))),
          const SizedBox(height: 6),
          TextField(
            controller: txtController,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: const TextStyle(color: Color(0xFF1A334E), fontSize: 14, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: const Color(0xFF7A8F9E), size: 20) : null,
              filled: true,
              fillColor: Colors.white,
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFF0002D9), width: 1.5),
                borderRadius: BorderRadius.circular(14),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1.5),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  _SliverAppBarDelegate(this._tabBar);
  @override double get minExtent => _tabBar.preferredSize.height;
  @override double get maxExtent => _tabBar.preferredSize.height;
  @override Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(color: Colors.white, child: _tabBar);
  }
  @override bool shouldRebuild(_SliverAppBarDelegate oldDelegate) => false;
}