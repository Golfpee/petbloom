import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';
import '../constants/app_styles.dart';

class PhoneInputField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final FocusNode? focusNode;
  final String label;
  final String? hintText;

  const PhoneInputField({
    Key? key,
    required this.controller,
    this.validator,
    this.focusNode,
    required this.label,
    this.hintText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF757575),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: TextInputType.phone,
          focusNode: focusNode,
          maxLength: AppConstants.laoPhoneLength,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],
          decoration: AppStyles.inputDecoration.copyWith(
            hintText: hintText ?? 'XXXXXXXX',
            counterText: '',
            prefixIcon: Container(
              width: 80,
              alignment: Alignment.center,
              margin: const EdgeInsets.only(right: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFEEEEEE),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
              ),
              child: const Text(
                AppConstants.laoPhonePrefix,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
