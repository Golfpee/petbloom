import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Helpers {
  // Date formatting
  static String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('dd MMM yyyy HH:mm').format(date);
  }

  static String timeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays} ມື້ກ່ອນ';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ຊົ່ວໂມງກ່ອນ';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ນາທີກ່ອນ';
    } else {
      return 'ລ່າສຸດ';
    }
  }

  // Text utilities
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  static String generateSlug(String title) {
    return title
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .replaceAll(RegExp(r'\s+'), '-');
  }

  // Validation
  static String? validateTitle(String? value) {
    if (value == null || value.isEmpty) {
      return 'ກະລຸນາໃສ່ຫົວຂໍ້ບົດຄວາມ';
    }
    if (value.length < 5) {
      return 'ຫົວຂໍ້ຕ້ອງມີຢ່າງໜ້ອຍ 5 ຕົວອັກສອນ';
    }
    if (value.length > 100) {
      return 'ຫົວຂໍ້ຕ້ອງບໍ່ເກີນ 100 ຕົວອັກສອນ';
    }
    return null;
  }

  static String? validateContent(String? value) {
    if (value == null || value.isEmpty) {
      return 'ກະລຸນາໃສ່ເນື້ອຫາບົດຄວາມ';
    }
    if (value.length < 50) {
      return 'ເນື້ອຫາຕ້ອງມີຢ່າງໜ້ອຍ 50 ຕົວອັກສອນ';
    }
    if (value.length > 10000) {
      return 'ເນື້ອຫາຕ້ອງບໍ່ເກີນ 10,000 ອັກສອນ';
    }
    return null;
  }

  static String? validateSummary(String? value) {
    if (value == null || value.isEmpty) {
      return 'ກະລຸນາໃສ່ຮູບບົດຄວາມ';
    }
    if (value.length < 10) {
      return 'ຮູບຕ້ອງມີຢ່າງໜ້ອຍ 10 ຕົວອັກສອນ';
    }
    if (value.length > 500) {
      return 'ສະຫຼຸບຕ້ອງບໍ່ເກີນ 500 ຕົວອັກສອນ';
    }
    return null;
  }

  static String? validateCategory(String? value) {
    if (value == null || value.isEmpty) {
      return 'ກະລຸນາເລືອກໝວດໝູ່';
    }
    return null;
  }

  // Show messages
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  static Future<bool?> showConfirmDialog(
    BuildContext context,
    String title,
    String content,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('ຍົກເລີກ'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ຢືນຢັນ'),
          ),
        ],
      ),
    );
  }

  // Loading dialog
  static void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Text('ກຳລັງດຳເນີນການ...'),
          ],
        ),
      ),
    );
  }

  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context).pop();
  }
}
