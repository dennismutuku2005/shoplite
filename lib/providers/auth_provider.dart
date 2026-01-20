import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shop_config.dart';
import '../services/database_service.dart';

class AuthProvider extends ChangeNotifier {
  ShopConfig? _config;
  bool _isAuthenticated = false;
  bool _isLoading = true;

  ShopConfig? get config => _config;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  AuthProvider() {
    init();
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _config = await DatabaseService.instance.getConfig();
    final prefs = await SharedPreferences.getInstance();
    _isAuthenticated = prefs.getBool('is_authenticated') ?? false;

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> register(ShopConfig config) async {
    await DatabaseService.instance.saveConfig(config);
    _config = config;
    _isAuthenticated = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_authenticated', true);
    notifyListeners();
    return true;
  }

  Future<bool> login(String phoneNumber, String pin) async {
    if (_config != null &&
        _config!.phoneNumber == phoneNumber &&
        _config!.pin == pin) {
      _isAuthenticated = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_authenticated', true);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_authenticated', false);
    notifyListeners();
  }
}
