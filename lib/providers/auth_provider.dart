import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService.instance;
  User? _user;
  bool _loading = true;

  User? get user => _user;
  bool get loading => _loading;
  bool get isAuthenticated => _user != null;
  bool get isChief => _user?.isChief ?? false;
  bool get isClient => _user?.isClient ?? false;
  bool get isEmployee => _user?.isEmployee ?? false;

  AuthProvider() {
    _loadUser();
    checkAuth();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('user');
    if (userJson != null) {
      try {
        _user = User.fromJson(jsonDecode(userJson));
        notifyListeners();
      } catch (e) {
        await prefs.remove('user');
      }
    }
  }

  Future<void> _saveUser(User? user) async {
    final prefs = await SharedPreferences.getInstance();
    if (user != null) {
      await prefs.setString('user', jsonEncode(user.toJson()));
    } else {
      await prefs.remove('user');
    }
  }

  Future<void> checkAuth() async {
    _loading = true;
    notifyListeners();

    try {
      final response = await _apiService.getCurrentUser();
      if (response.success && response.data != null) {
        _user = response.data;
        await _saveUser(_user);
      } else {
        _user = null;
        await _saveUser(null);
      }
    } catch (e) {
      _user = null;
      await _saveUser(null);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final response = await _apiService.login(username, password);
      if (response.success && response.data != null) {
        final userData = response.data!;
        _user = User.fromJson(userData);
        await _saveUser(_user);
        notifyListeners();
        return {'success': true};
      }
      return {
        'success': false,
        'message': response.message ?? 'Ошибка входа',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Ошибка подключения к серверу',
      };
    }
  }

  Future<void> logout() async {
    try {
      await _apiService.logout();
    } catch (e) {
      // Ignore errors
    } finally {
      _user = null;
      await _saveUser(null);
      notifyListeners();
    }
  }
}

