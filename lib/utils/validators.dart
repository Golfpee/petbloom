import '../constants/app_constants.dart';

class Validators {
  // Validate Lao phone number
  static String? validateLaoPhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    // Extract just the digits for validation
    final cleanPhone = value.replaceAll(RegExp(r'\D'), '');

    // Check if phone starts with correct prefix and has correct length
    RegExp regex = RegExp(AppConstants.phonePattern);
    if (!regex.hasMatch(AppConstants.laoPhonePrefix + cleanPhone)) {
      return AppConstants.invalidPhoneError;
    }

    return null;
  }

  // Validate password
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return AppConstants.invalidPasswordError;
    }

    return null;
  }

  // Validate OTP code
  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'OTP code is required';
    }

    if (value.length != 6 || !RegExp(r'^[0-9]{6}$').hasMatch(value)) {
      return 'Please enter a valid 6-digit OTP code';
    }

    return null;
  }
}
