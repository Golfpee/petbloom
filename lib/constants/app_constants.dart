class AppConstants {
  // Validation constants
  static const String laoPhonePrefix = '+856';
  static const int laoPhoneLength = 8; // Without country code

  // Regex patterns
  static const String phonePattern = r'^\+856[0-9]{8}$';
  static const String passwordPattern = r'^.{6,}$'; // At least 6 characters

  // Error messages
  static const String invalidPhoneError =
      'Please enter a valid Lao phone number';
  static const String invalidPasswordError =
      'Password must be at least 6 characters';

  // Routes
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String forgotPasswordRoute = '/forgot-password';
  static const String homeRoute = '/home';
}
