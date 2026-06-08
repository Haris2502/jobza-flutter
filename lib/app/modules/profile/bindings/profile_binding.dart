import 'package:get/get.dart';

import '../../reels/controllers/reels_controller.dart';
import '../controllers/profile_controller.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ReelsController>(() => ReelsController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
