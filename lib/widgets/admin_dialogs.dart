// screens/admin/widgets/admin_dialogs.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../models/article_model.dart';

class AdminDialogs {
  // Delete article dialog
  static void showDeleteDialog({
    required BuildContext context,
    required Article article,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ຢືນຢັນການລົບ'),
        content: Text(
          'ເຈົ້າຕ້ອງການລົບບົດຄວາມ "${article.title}" ຫຼືບໍ່?\n\nການເຮັດແບບນີ້ຈະບໍ່ສາມາດຍ້ອນກັບໄດ້',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ຍົກເລີກ'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('ລົບ'),
          ),
        ],
      ),
    );
  }

  // Logout dialog
  static void showLogoutDialog({
    required BuildContext context,
    required Future<void> Function() onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Do you want to log out??'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // ปิด dialog ก่อน

              try {
                // ทำการ logout
                await FirebaseAuth.instance.signOut();

                // นำทางไปหน้า login และล้าง navigation stack ทั้งหมด
                Navigator.pushNamedAndRemoveUntil(
                  // ignore: use_build_context_synchronously
                  context,
                  '/login',
                  (Route<dynamic> route) => false, // ลบ route ทั้งหมด
                );
              } catch (e) {
                // แสดง error ถ้า logout ไม่สำเร็จ
                showErrorSnackBar(
                  // ignore: use_build_context_synchronously
                  context: context,
                  message: 'ເກີດຂໍ້ຜິດພາດໃນການອອກຈາກລະບົບ',
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }

  // Success snackbar
  static void showSuccessSnackBar({
    required BuildContext context,
    required String message,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  // Error snackbar
  static void showErrorSnackBar({
    required BuildContext context,
    required String message,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
}
