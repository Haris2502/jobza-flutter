import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final isAuth = AuthState.isLoggedIn;
    final isAuthPage = route == '/login' || route == '/register';
    final isProtected = route == '/home' || route == '/reels' || route == '/profile' || route == '/admin-profile';

    if (!isAuth && isProtected) {
      return const RouteSettings(name: '/login');
    }

    if (isAuth && isAuthPage) {
      return const RouteSettings(name: '/home');
    }

    return null;
  }
}

class AuthState {
  static bool _isLoggedIn = false;
  static bool get isLoggedIn => _isLoggedIn;

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    _isLoggedIn = token != null && token.isNotEmpty;
  }

  static void login() => _isLoggedIn = true;
  static void logout() => _isLoggedIn = false;
}
