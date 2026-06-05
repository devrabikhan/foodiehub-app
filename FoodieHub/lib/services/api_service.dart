import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class ApiService {
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
  }

  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  static Future<Map<String, dynamic>> register(
      String name, String email, String password, {String? phone}) async {
    final res = await http.post(Uri.parse(ApiConstants.register),
        headers: await _headers(),
        body: jsonEncode({'name': name, 'email': email, 'password': password, 'phone': phone}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(Uri.parse(ApiConstants.login),
        headers: await _headers(),
        body: jsonEncode({'email': email, 'password': password}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> forgotPassword(String email) async {
    final res = await http.post(Uri.parse(ApiConstants.forgotPassword),
        headers: await _headers(),
        body: jsonEncode({'email': email}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getProfile() async {
    final res = await http.get(Uri.parse(ApiConstants.profile),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final res = await http.put(Uri.parse(ApiConstants.profile),
        headers: await _headers(auth: true), body: jsonEncode(data));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> changePassword(
      String currentPassword, String newPassword) async {
    final res = await http.put(Uri.parse(ApiConstants.changePassword),
        headers: await _headers(auth: true),
        body: jsonEncode({'currentPassword': currentPassword, 'newPassword': newPassword}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> deleteAccount() async {
    final res = await http.delete(Uri.parse(ApiConstants.deleteAccount),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getCategories() async {
    final res = await http.get(Uri.parse(ApiConstants.categories),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getFoodItems({
    int? categoryId, String? search, bool featured = false}) async {
    final params = <String, String>{};
    if (categoryId != null) params['category_id'] = categoryId.toString();
    if (search != null && search.isNotEmpty) params['search'] = search;
    if (featured) params['featured'] = '1';
    final uri = Uri.parse(ApiConstants.food).replace(queryParameters: params);
    final res = await http.get(uri, headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getCart() async {
    final res = await http.get(Uri.parse(ApiConstants.cart),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> addToCart(
      int foodItemId, int quantity, {String? specialInstructions}) async {
    final res = await http.post(Uri.parse(ApiConstants.cartAdd),
        headers: await _headers(auth: true),
        body: jsonEncode({'food_item_id': foodItemId, 'quantity': quantity,
          'special_instructions': specialInstructions}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> updateCartItem(
      int cartItemId, int quantity) async {
    final res = await http.put(
        Uri.parse('${ApiConstants.cart}/item/$cartItemId'),
        headers: await _headers(auth: true),
        body: jsonEncode({'quantity': quantity}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> removeCartItem(int cartItemId) async {
    final res = await http.delete(
        Uri.parse('${ApiConstants.cart}/item/$cartItemId'),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> clearCart() async {
    final res = await http.delete(Uri.parse(ApiConstants.cartClear),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> checkout(
      String deliveryAddress, String paymentMethod, {String? notes}) async {
    final res = await http.post(Uri.parse(ApiConstants.checkout),
        headers: await _headers(auth: true),
        body: jsonEncode({'delivery_address': deliveryAddress,
          'payment_method': paymentMethod, 'notes': notes}));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getOrders() async {
    final res = await http.get(Uri.parse(ApiConstants.orders),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> getFavourites() async {
    final res = await http.get(Uri.parse(ApiConstants.favourites),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> addFavourite(int foodItemId) async {
    final res = await http.post(
        Uri.parse('${ApiConstants.favourites}/$foodItemId'),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> removeFavourite(int foodItemId) async {
    final res = await http.delete(
        Uri.parse('${ApiConstants.favourites}/$foodItemId'),
        headers: await _headers(auth: true));
    return jsonDecode(res.body);
  }
}
