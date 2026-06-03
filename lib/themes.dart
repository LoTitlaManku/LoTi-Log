
import 'package:flutter/material.dart';

class AppColors {
  // Static colour consts
  static const Color deepPurple = Color.fromARGB(255, 50, 20, 100);
  static const Color accentPurple = Color(0xFF4F378B);
  static const Color brightPurple = Color.fromARGB(255, 150, 20, 150);
  static const Color faintPurple = Color.fromARGB(255, 200, 170, 255);
  static const Color hintPurple = Color.fromARGB(255, 230, 210, 250);
}

class AppTextStyles {
  static const TextStyle _baseInter = TextStyle(
    fontFamily: 'Inter',
  );

  static TextStyle midHint({Color color = AppColors.hintPurple}) {
    return _baseInter.copyWith(
      fontSize: 16,
    ).copyWith(color: color);
  }

  static TextStyle subOne({Color color = Colors.white}) {
    return _baseInter.copyWith(
      fontSize: 15,
    ).copyWith(color: color);
  }

  static TextStyle dateOne({Color? color}) {
    final Color fcolor = color ?? Color.lerp(AppColors.faintPurple, Colors.white, 0.4)!;
    return _baseInter.copyWith(
      fontSize: 15,
    ).copyWith(color: fcolor);
  }
}