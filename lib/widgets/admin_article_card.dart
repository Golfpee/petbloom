// screens/admin/widgets/admin_article_card.dart
import 'package:flutter/material.dart';
import '../../../models/article_model.dart';
import '../utils/admin_utils.dart';

class AdminArticleCard extends StatelessWidget {
  final Article article;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onTogglePublish;

  const AdminArticleCard({
    Key? key,
    required this.article,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    this.onTogglePublish,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        // ✅ เพิ่มเส้นขอบสีแดงสำหรับบทความที่ยังไม่เผยแพร่
        side: !article.isPublished
            ? const BorderSide(color: Colors.red, width: 2)
            : BorderSide.none,
      ),
      // ✅ เพิ่มสีพื้นหลังเบาๆ สำหรับบทความที่ยังไม่เผยแพร่
      color: !article.isPublished ? Colors.red[50] : Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildArticleHeader(context),
              const SizedBox(height: 8),
              _buildArticleContent(),
              const SizedBox(height: 12),
              _buildArticleFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildArticleHeader(BuildContext context) {
    return Row(
      children: [
        // ✅ แสดง icon สถานะการเผยแพร่
        Icon(
          article.isPublished ? Icons.visibility : Icons.visibility_off,
          size: 20,
          color: article.isPublished ? Colors.green : Colors.red,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            article.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              // ✅ เปลี่ยนสีข้อความสำหรับบทความที่ยังไม่เผยแพร่
              color: article.isPublished ? Colors.black87 : Colors.red[700],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _buildPopupMenu(context),
      ],
    );
  }

  Widget _buildPopupMenu(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (value) => _handleMenuAction(value),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, size: 20),
              SizedBox(width: 8),
              Text('ແກ້ໄຂ'),
            ],
          ),
        ),
        // ✅ เพิ่มตัวเลือกเผยแพร่/ถอนการเผยแพร่
        if (onTogglePublish != null)
          PopupMenuItem(
            value: 'toggle_publish',
            child: Row(
              children: [
                Icon(
                  article.isPublished ? Icons.visibility_off : Icons.visibility,
                  size: 20,
                  color: article.isPublished ? Colors.orange : Colors.green,
                ),
                const SizedBox(width: 8),
                Text(
                  article.isPublished ? 'ຖອນການເຜີຍແຜ່' : 'ເຜີຍແຜ່',
                  style: TextStyle(
                    color: article.isPublished ? Colors.orange : Colors.green,
                  ),
                ),
              ],
            ),
          ),
        const PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, size: 20, color: Colors.red),
              SizedBox(width: 8),
              Text('ລົບ', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildArticleContent() {
    return Text(
      article.content,
      style: TextStyle(
        // ✅ เปลี่ยนสีเนื้อหาสำหรับบทความที่ยังไม่เผยแพร่
        color: article.isPublished ? Colors.grey[600] : Colors.red[400],
        fontSize: 14,
      ),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildArticleFooter() {
    return Row(
      children: [
        _buildStatusChip(),
        const Spacer(),
        Text(
          'ອັບເດດ: ${AdminUtils.formatDate(article.updatedAt)}',
          style: TextStyle(
            color: Colors.grey[500],
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        // ✅ เปลี่ยนสีพื้นหลังตามสถานะ
        color: article.isPublished ? Colors.green[100] : Colors.red[100],
        borderRadius: BorderRadius.circular(12),
        // ✅ เพิ่มเส้นขอบสำหรับความชัดเจน
        border: Border.all(
          color: article.isPublished ? Colors.green : Colors.red,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            article.isPublished ? Icons.check_circle : Icons.schedule,
            size: 14,
            color: article.isPublished ? Colors.green[800] : Colors.red[800],
          ),
          const SizedBox(width: 4),
          Text(
            article.isPublished ? 'ເຜີຍແຜ່ແລ້ວ' : 'ຍັງບໍ່ໄດ້ເຜີຍແຜ່',
            style: TextStyle(
              color: article.isPublished ? Colors.green[800] : Colors.red[800],
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'edit':
        onEdit();
        break;
      case 'toggle_publish':
        if (onTogglePublish != null) {
          onTogglePublish!();
        }
        break;
      case 'delete':
        onDelete();
        break;
    }
  }
}
