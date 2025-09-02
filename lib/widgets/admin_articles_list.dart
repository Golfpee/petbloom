// screens/admin/widgets/admin_articles_list.dart
import 'package:flutter/material.dart';
import 'package:petbloom_app/screen/Admin/article_View_Screen.dart';
import '../../../models/article_model.dart';
import 'admin_article_card.dart';

class AdminArticlesList extends StatelessWidget {
  final bool isLoading;
  final List<Article> articles;
  final String? errorMessage;
  final VoidCallback onRetry;
  final VoidCallback onAddArticle;
  final Function(Article) onEditArticle;
  final Function(Article) onDeleteArticle;
  final Function(Article)? onTogglePublish;
  final Function(Article)? onViewArticle;

  const AdminArticlesList({
    Key? key,
    required this.isLoading,
    required this.articles,
    required this.errorMessage,
    required this.onRetry,
    required this.onAddArticle,
    required this.onViewArticle,
    required this.onEditArticle,
    required this.onDeleteArticle,
    this.onTogglePublish,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingState();
    }

    if (errorMessage != null) {
      return _buildErrorState();
    }

    if (articles.isEmpty) {
      return _buildEmptyState();
    }

    return _buildArticlesList(context);
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('ກຳລັງໂຫລດບົດຄວາມ...'),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[300],
          ),
          const SizedBox(height: 16),
          Text(
            'ເກີດຂໍ້ຜິດພາດ',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('ລອງໃຫມ່'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.article_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'ຍັງບໍ່ມີບົດຄວາມ',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'ເລີ່ມຕົ້ນສ້າງບົດຄວາມ',
            style: TextStyle(color: Colors.grey[500]),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: onAddArticle,
            icon: const Icon(Icons.add),
            label: const Text('ເພີ່ມບົດຄວາມ'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArticlesList(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: articles.length,
      itemBuilder: (context, index) {
        final article = articles[index];

        return AdminArticleCard(
          article: article,
          onTap: () {
            // ✅ ตรวจสอบสถานะการเผยแพร่ก่อน navigate
            if (article.isPublished) {
              // บทความที่เผยแพร่แล้ว - สามารถดูได้
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ArticleViewScreen(
                    article: article,
                  ),
                ),
              );
            } else {
              // บทความที่ยังไม่เผยแพร่ - แสดง dialog แจ้งเตือน
              _showUnpublishedArticleDialog(context, article);
            }
          },
          onEdit: () => onEditArticle(article),
          onDelete: () => onDeleteArticle(article),
          onTogglePublish:
              onTogglePublish != null ? () => onTogglePublish!(article) : null,
        );
      },
    );
  }

  // ✅ เพิ่ม method สำหรับแสดง dialog เมื่อคลิกบทความที่ยังไม่เผยแพร่
  void _showUnpublishedArticleDialog(BuildContext context, Article article) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.visibility_off,
              color: Colors.red[600],
              size: 24,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'ບົດຄວາມຍັງບໍ່ໄດ້ເຜີຍແຜ່',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ຫົວຂໍ້: ${article.title}',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[200]!),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.red[600],
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'ບົດຄວາມນີ້ຍັງບໍ່ໄດ້ເຝີຍແຜ່ ຜູ້ໃຊ້ທົ່ວໄປຈະບໍ່ສາມາດເຫັນໄດ້',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'ທ່ານສາມາດ:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            _buildActionItem(
              Icons.edit,
              'ແກ້ໄຂບົດຄວາມ',
              Colors.blue,
            ),
            _buildActionItem(
              Icons.visibility,
              'ເຜີຍແຜ່ບົດຄວາມ',
              Colors.green,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('ປິດ'),
          ),
          if (onTogglePublish != null)
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                onTogglePublish!(article);
              },
              icon: const Icon(Icons.visibility, size: 18),
              label: const Text('ເຜີຍແຜ່'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              onEditArticle(article);
            },
            icon: const Icon(Icons.edit, size: 18),
            label: const Text('ແກ້ໄຂ'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
