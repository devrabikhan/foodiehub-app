import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _loading = false;
  String? _error;

  UserModel? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;

  Future<void> loadFromStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userData = prefs.getString('user_data');
    if (token != null && userData != null) {
      _user = UserModel.fromJson(jsonDecode(userData));
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await ApiService.login(email, password);
      if (res['success'] == true) {
        _user = UserModel.fromJson(res['user']);
        await ApiService.saveToken(res['token']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(res['user']));
        _loading = false; notifyListeners(); return true;
      } else {
        _error = res['message'] ?? 'Login failed';
        _loading = false; notifyListeners(); return false;
      }
    } catch (e) {
      _error = 'Connection error. Check your network.';
      _loading = false; notifyListeners(); return false;
    }
  }

  Future<bool> register(String name, String email, String password, {String? phone}) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await ApiService.register(name, email, password, phone: phone);
      if (res['success'] == true) {
        _user = UserModel.fromJson(res['user']);
        await ApiService.saveToken(res['token']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(res['user']));
        _loading = false; notifyListeners(); return true;
      } else {
        _error = res['message'] ?? 'Registration failed';
        _loading = false; notifyListeners(); return false;
      }
    } catch (e) {
      _error = 'Connection error. Check your network.';
      _loading = false; notifyListeners(); return false;
    }
  }

  Future<void> logout() async {
    await ApiService.clearToken();
    _user = null; notifyListeners();
  }

  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await ApiService.updateProfile(data);
      if (res['success'] == true) {
        _user = UserModel.fromJson(res['user']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(res['user']));
        _loading = false; notifyListeners(); return true;
      } else {
        _error = res['message']; _loading = false; notifyListeners(); return false;
      }
    } catch (e) {
      _error = e.toString(); _loading = false; notifyListeners(); return false;
    }
  }

  Future<bool> changePassword(String current, String newPass) async {
    _loading = true; _error = null; notifyListeners();
    try {
      final res = await ApiService.changePassword(current, newPass);
      _loading = false; notifyListeners();
      if (res['success'] == true) return true;
      _error = res['message']; return false;
    } catch (e) {
      _error = e.toString(); _loading = false; notifyListeners(); return false;
    }
  }

  Future<bool> deleteAccount() async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiService.deleteAccount();
      if (res['success'] == true) { await logout(); return true; }
      _loading = false; notifyListeners(); return false;
    } catch (e) {
      _loading = false; notifyListeners(); return false;
    }
  }

  void clearError() { _error = null; notifyListeners(); }
}
