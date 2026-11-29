import 'package:flutter/material.dart';

/// Brand palette: vibrant purple to pink.
abstract final class AppColors {
  static const purple = Color(0xFF7C3AED);
  static const pink = Color(0xFFEC4899);
  static const violet = Color(0xFFA855F7);

  static const brandGradient = LinearGradient(
    colors: [purple, pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
