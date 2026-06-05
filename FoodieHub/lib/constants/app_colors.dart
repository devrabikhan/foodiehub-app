// lib/constants/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  static const primary     = Color(0xFFE91E8C);  // hot pink
  static const primaryDark = Color(0xFFC2185B);  // deep pink
  static const secondary   = Color(0xFFFF80AB);  // soft pink
  static const background  = Color(0xFFFFF0F6);  // blush white
  static const surface     = Colors.white;
  static const textDark    = Color(0xFF3D0026);  // dark berry
  static const textMedium  = Color(0xFF9C4070);  // muted pink
  static const textLight   = Color(0xFFBF7FA0);  // soft pink
  static const divider     = Color(0xFFFFD6EC);  // light pink divider
  static const success     = Color(0xFF10B981);
  static const error       = Color(0xFFEF4444);
  static const warning     = Color(0xFFFFB300);

  static const gradient = LinearGradient(
    colors: [primary, Color(0xFFFF6EC7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const cardShadow = [
    BoxShadow(color: Color(0x1FE91E8C), blurRadius: 10, offset: Offset(0, 4))
  ];
}