// lib/constants/api_constants.dart
class ApiConstants {
  // Change to your server IP / domain in production
  //static const baseUrl = 'http://10.0.2.2:3000/api'; // Android emulator → localhost
  // static const baseUrl = 'http://192.168.100.13:3000/api';
  static const baseUrl = 'http://localhost:3000/api';
  // Auth
  static const register       = '$baseUrl/auth/register';
  static const login          = '$baseUrl/auth/login';
  static const profile        = '$baseUrl/auth/profile';
  static const changePassword = '$baseUrl/auth/change-password';
  static const deleteAccount  = '$baseUrl/auth/account';
  static const forgotPassword = '$baseUrl/auth/forgot-password';
  static const resetPassword  = '$baseUrl/auth/reset-password';

  // Food
  static const categories = '$baseUrl/categories';
  static const food       = '$baseUrl/food';

  // Cart
  static const cart      = '$baseUrl/cart';
  static const cartAdd   = '$baseUrl/cart/add';
  static const cartClear = '$baseUrl/cart/clear';

  // Orders
  static const orders   = '$baseUrl/orders';
  static const checkout = '$baseUrl/orders/checkout';

  // Favourites
  static const favourites = '$baseUrl/favourites';
}
