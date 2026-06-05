import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class CartProvider extends ChangeNotifier {
  List<CartItemModel> _items = [];
  double _subtotal = 0;
  double _deliveryFee = 0;
  double _total = 0;
  bool _loading = false;
  String? _error;

  List<CartItemModel> get items => _items;
  double get subtotal => _subtotal;
  double get deliveryFee => _deliveryFee;
  double get total => _total;
  bool get loading => _loading;
  String? get error => _error;
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  void _applyResponse(Map<String, dynamic> res) {
    _items = (res['items'] as List).map((i) => CartItemModel.fromJson(i)).toList();
    _subtotal = double.parse((res['subtotal'] ?? 0).toString());
    _deliveryFee = double.parse((res['delivery_fee'] ?? 0).toString());
    _total = double.parse((res['total'] ?? 0).toString());
  }

  Future<void> loadCart() async {
    _loading = true; notifyListeners();
    try {
      final res = await ApiService.getCart();
      if (res['success'] == true) _applyResponse(res);
    } catch (e) {
      _error = e.toString();
    }
    _loading = false; notifyListeners();
  }

  Future<bool> addItem(int foodItemId, int quantity) async {
    try {
      final res = await ApiService.addToCart(foodItemId, quantity);
      if (res['success'] == true) { _applyResponse(res); notifyListeners(); return true; }
      _error = res['message']; return false;
    } catch (e) {
      _error = e.toString(); return false;
    }
  }

  Future<bool> updateItem(int cartItemId, int quantity) async {
    try {
      final res = await ApiService.updateCartItem(cartItemId, quantity);
      if (res['success'] == true) { _applyResponse(res); notifyListeners(); return true; }
      _error = res['message']; return false;
    } catch (e) {
      _error = e.toString(); return false;
    }
  }

  Future<bool> removeItem(int cartItemId) async {
    try {
      final res = await ApiService.removeCartItem(cartItemId);
      if (res['success'] == true) { _applyResponse(res); notifyListeners(); return true; }
      _error = res['message']; return false;
    } catch (e) {
      _error = e.toString(); return false;
    }
  }

  Future<bool> clearCart() async {
    try {
      final res = await ApiService.clearCart();
      if (res['success'] == true) { _applyResponse(res); notifyListeners(); return true; }
      return false;
    } catch (e) {
      _error = e.toString(); return false;
    }
  }

  void reset() { _items = []; _subtotal = _deliveryFee = _total = 0; notifyListeners(); }
  void clearError() { _error = null; }
}
