import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Article Management System';
  static const String appVersion = '1.0.0';

  // Collections
  static const String articlesCollection = 'articles';
  static const String adminsCollection = 'admins';
  static const String usersCollection = 'users';

  // Categories
  static const List<String> articleCategories = [
    'ສຸຂະພາບ',
    'ອາຫານ',
    'ການຝຶກ',
    'ພຶດຕິກຳ',
    'ອື່ນໆ',
  ];

  // Animal Types - เพิ่มส่วนนี้
  static const List<String> animalTypes = [
    'ໝາ',
    'ແມວ',
    'ນົກ',
    'ປາ',
    'ກະຕ່າຍ',
    'ໜູແຮມເຕີ້',
    'ງູ',
    'ມ້າ',
  ];

  // Mapping between English and Lao names
  static const Map<String, String> animalNameMapping = {
    'Dog': 'ສຸນັກ',
    'Cat': 'ແມວ',
    'Bird': 'ນົກ',
    'Fish': 'ປາ',
    'Rabbit': 'ກະຕ່າຍ',
    'Hamster': 'ໜຼ', // หรือ ແຮມສເຕີ
    'snake': 'ງູ',
    'Horses': 'ມ້າ',
  };

  // Colors
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color errorColor = Color(0xFFB00020);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color textPrimaryColor = Color(0xFF333333);

  // Text Styles
  static const TextStyle headingStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle subHeadingStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
  );

  static const TextStyle captionStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: Colors.grey,
  );

  // Spacing
  static const double smallSpacing = 8.0;
  static const double mediumSpacing = 16.0;
  static const double largeSpacing = 24.0;
  static const double extraLargeSpacing = 32.0;

  // Border Radius
  static const double smallRadius = 4.0;
  static const double mediumRadius = 8.0;
  static const double borderRadiusMedium = 8.0;
  static const double largeRadius = 12.0;
  static const double extraLargeRadius = 16.0;

  // Validation
  static const int minTitleLength = 5;
  static const int maxTitleLength = 100;
  static const int minContentLength = 50;
  static const int maxContentLength = 10000;
  static const int minSummaryLength = 10;
  static const int maxSummaryLength = 500;

  // Image
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png', 'gif'];
  static const int maxImageSizeInMB = 5;
}
