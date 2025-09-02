import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:petbloom_app/widgets/admin_action_buttons.dart';
import 'package:petbloom_app/widgets/admin_app_bar.dart';
import 'package:petbloom_app/widgets/admin_articles_list.dart';
import 'package:petbloom_app/widgets/admin_dialogs.dart';
import 'package:petbloom_app/widgets/admin_header_card.dart';
import 'package:petbloom_app/services/article_service.dart';
import 'package:petbloom_app/models/article_model.dart';
import 'package:petbloom_app/screen/Admin/article_View_Screen.dart';
import 'package:petbloom_app/screen/Admin/user_information_screen.dart'; // ✅ เพิ่ม import นี้
import 'edit_article_screen.dart';
import 'add_article_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({Key? key}) : super(key: key);

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // State variables
  bool _isLoading = false;
  List<Article> _articles = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  // Load articles method
  Future<void> _loadArticles() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final articles =
          await ArticleService.getArticlesByUser(_auth.currentUser!.uid);
      setState(() {
        _articles = articles;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // Delete article method
  Future<void> _deleteArticle(String articleId) async {
    try {
      await ArticleService.deleteArticle(articleId);
      await _loadArticles();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ລົບບົດຄວາມສຳເລັດ'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ເກີດຂໍ້ຜິດພາດໃນການລົບ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Method สำหรับเปลี่ยนสថานะการเผยแพร่
  Future<void> _togglePublishStatus(Article article) async {
    try {
      await ArticleService.updatePublishStatus(
          article.id, !article.isPublished);
      await _loadArticles(); // รีเฟรชรายการ

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(article.isPublished
                ? 'ຖອນການເຜີຍແຜ່ບົດຄວາມສຳເລັດ'
                : 'ເຜີຍແຜ່ບົດຄວາມສຳເລັດ'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ເກີດຂໍ້ຜິດພາດ: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // Navigation methods
  void _navigateToAddArticle() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddArticleScreen(),
      ),
    ).then((result) {
      // รีเฟรชเมื่อกลับมา (ไม่ว่าจะสำเร็จหรือไม่)
      if (result == true) {
        _loadArticles();
      }
    });
  }

  void _navigateToEditArticle(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditArticleScreen(article: article),
      ),
    ).then((_) => _loadArticles());
  }

  // ✅ เพิ่ม method สำหรับไปหน้าจัดการผู้ใช้
  void _navigateToUserManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const UserManagementScreen(),
      ),
    );
  }

  // เพิ่ม method สำหรับดูบทความ
  void _navigateToViewArticle(Article article) {
    if (article.isPublished) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ArticleViewScreen(
            article: article,
          ),
        ),
      );
    } else {
      // แสดง dialog แจ้งเตือนว่าบทความยังไม่เผยแพร่
      _showUnpublishedDialog(article);
    }
  }

  // Dialog methods
  void _showDeleteDialog(Article article) {
    AdminDialogs.showDeleteDialog(
      context: context,
      article: article,
      onConfirm: () => _deleteArticle(article.id),
    );
  }

  // Dialog สำหรับยืนยันการเปลี่ยนสถานะเผยแพร่
  void _showPublishDialog(Article article) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              article.isPublished ? Icons.visibility_off : Icons.visibility,
              color: article.isPublished ? Colors.orange : Colors.green,
            ),
            const SizedBox(width: 8),
            Text(
              article.isPublished ? 'ຖອນການເຜີຍແຜ່' : 'ເຜີຍແຜ່ບົດຄວາມ',
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ຫົວຂໍ້: ${article.title}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              article.isPublished
                  ? 'ທ່ານຕ້ອງການຖອນການເຜີຍແຜ່ບົດຄວາມນີ້ບໍ? ບົດຄວາມຈະບໍ່ສາມາດເຫັນໄດ້ຈາກຜູ້ໃຊ້ທົ່ວໄປ'
                  : 'ທ່ານຕ້ອງການເຜີຍແຜ່ບົດຄວາມນີ້ບໍ? ຜູ້ໃຊ້ທົ່ວໄປຈະສາມາດເຫັນບົດຄວາມນີ້ໄດ້',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ຍົກເລີກ'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _togglePublishStatus(article);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  article.isPublished ? Colors.orange : Colors.green,
              foregroundColor: Colors.white,
            ),
            child: Text(
              article.isPublished ? 'ຖອນການເຜີຍແຜ່' : 'ເຜີຍແຜ່',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  // เพิ่ม dialog สำหรับบทความที่ยังไม่เผยแพร่
  void _showUnpublishedDialog(Article article) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.visibility_off,
              color: Colors.red[600],
            ),
            const SizedBox(width: 8),
            const Text('ບົດຄວາມຍັງບໍ່ໄດ້ເຜີຍແຜ່'),
          ],
        ),
        content: Text(
          'ບົດຄວາມ "${article.title}" ຍັງບໍ່ໄດ້ເຜີຍແຜ່ ຜູ້ໃຊ້ທົ່ວໄປຈະບໍ່ສາມາດເຫັນໄດ້',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ປິດ'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showPublishDialog(article);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('ເຜີຍແຜ່ທັນທີ'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    AdminDialogs.showLogoutDialog(
      context: context,
      onConfirm: () async {
        await _auth.signOut();
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AdminAppBar(
        onLogout: _showLogoutDialog,
      ),
      body: Column(
        children: [
          AdminHeaderCard(
            userName: _auth.currentUser?.displayName ?? 'Admin',
          ),
          AdminActionButtons(
            isLoading: _isLoading,
            onAddArticle: _navigateToAddArticle,
            onRefresh: _loadArticles,
            onManageUsers: _navigateToUserManagement, // ✅ เพิ่มบรรทัดนี้
          ),
          const SizedBox(height: 16),
          Expanded(
            child: AdminArticlesList(
              isLoading: _isLoading,
              articles: _articles,
              errorMessage: _errorMessage,
              onRetry: _loadArticles,
              onAddArticle: _navigateToAddArticle,
              onEditArticle: _navigateToEditArticle,
              onDeleteArticle: _showDeleteDialog,
              onViewArticle: _navigateToViewArticle,
              onTogglePublish: _showPublishDialog,
            ),
          ),
        ],
      ),
    );
  }
}
