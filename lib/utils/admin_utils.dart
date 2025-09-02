// screens/admin/utils/admin_utils.dart

class AdminUtils {
  // Format date method
  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays} ມື້ກ່ອນ';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} ຊົ່ວໂມງກ່ອນ';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} ນາທີ່ກ່ອນ';
    } else {
      return 'ລ່າສຸດ';
    }
  }

  // Validate article title
  static String? validateTitle(String? title) {
    if (title == null || title.trim().isEmpty) {
      return 'ກະລຸນາໃສ່ຫົວຂໍ້ບົດຄວາມ';
    }
    if (title.trim().length < 5) {
      return 'ຫົວຂໍ້ບົດຄວາມຢ່າງໜ້ອຍຕ້ອງມີ 5 ຕົວອັກສອນ';
    }
    return null;
  }

  // Validate article content
  static String? validateContent(String? content) {
    if (content == null || content.trim().isEmpty) {
      return 'ກະລຸນາໃສ່ເນື້ອຫາບົດຄວາມ';
    }
    if (content.trim().length < 10) {
      return 'ເນື້ອຫາບົດຄວາມຕ້ອງມີຢ່າງໜ້ອຍ 10 ຕົວອັກສອນ';
    }
    return null;
  }

  // Truncate text
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) {
      return text;
    }
    return '${text.substring(0, maxLength)}...';
  }

  // Get article status text
  static String getStatusText(bool isPublished) {
    return isPublished ? 'ເຜີຍແຜ່ແລ້ວ' : 'ร่าง';
  }

  // Get reading time estimate (words per minute = 200)
  static String getReadingTime(String content) {
    final wordCount = content.split(' ').length;
    final minutes = (wordCount / 200).ceil();
    return '$minutes ນາທີໃນການອ່ານ';
  }
}
