import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/reels_controller.dart';
import 'reels_item.dart'; 

class ReelsView extends StatefulWidget {
  const ReelsView({Key? key}) : super(key: key);

  @override
  State<ReelsView> createState() => _ReelsViewState();
}

class _ReelsViewState extends State<ReelsView> {
  late final ReelsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<ReelsController>();
    controller.startPolling();

    // Handle argumen dari profile: scroll ke reel tertentu
    final args = Get.arguments;
    if (args is Map && args.containsKey('reelId')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.scrollToReel(args['reelId']);
      });
    }
  }

  @override
  void dispose() {
    controller.stopPolling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        if (controller.reelsList.isEmpty) {
          return const Center(
            child: Text(
              "Tidak ada video ditemukan.", 
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          );
        }

        return PageView.builder(
          scrollDirection: Axis.vertical,
          controller: controller.pageController,
          itemCount: controller.reelsList.length,
          itemBuilder: (context, index) {
            final singleReel = controller.reelsList[index];
            return ReelsItem(reel: singleReel); 
          },
        );
      }),
      
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        backgroundColor: Colors.black,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed, 
        onTap: (index) {
          if (index == 0) Get.offNamed('/home');
          if (index == 2) Get.offNamed('/profile');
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
    );
  }
}