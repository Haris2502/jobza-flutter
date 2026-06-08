import 'dart:async';
import 'package:get/get.dart';

class SplashController extends GetxController {
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _timer = Timer(const Duration(seconds: 5), () {
      Get.offAllNamed('/login');
    });
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
