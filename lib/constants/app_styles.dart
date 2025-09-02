import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppStyles {
  // Heading styles
  static const TextStyle heading = TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // Text styles
  static const TextStyle bodyText = TextStyle(
    fontSize: 16.0,
    color: AppColors.textSecondary,
  );

  static const TextStyle linkText = TextStyle(
    fontSize: 14.0,
    color: AppColors.textLink,
    fontWeight: FontWeight.w500,
  );

  // Input styles
  static const InputDecoration inputDecoration = InputDecoration(
    filled: true,
    fillColor: AppColors.inputBackground,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(8.0)),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(8.0)),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(8.0)),
      borderSide: BorderSide(color: AppColors.primary, width: 1.0),
    ),
    contentPadding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
  );

  // Button styles
  static final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8.0),
    ),
    textStyle: const TextStyle(
      fontSize: 16.0,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    ),
  );
}
