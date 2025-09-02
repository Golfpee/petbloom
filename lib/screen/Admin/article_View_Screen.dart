// ignore_for_file: file_names
import 'package:flutter/material.dart';
import 'package:petbloom_app/models/article_model.dart';
import 'package:petbloom_app/utils/constants.dart';
import 'package:petbloom_app/widgets/custom_widgets.dart';

class ArticleViewScreen extends StatelessWidget {
  final Article article;

  const ArticleViewScreen({
    Key? key,
    required this.article,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: 'ອ່ານບົດຄວາມ',
        showBackButton: true,
        actions: [
          // ปุ่มแก้ไข (สำหรับ admin)
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/edit-article',
                arguments: article,
              );
            },
            tooltip: 'ແກ້ໄຂບົດຄວາມ',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // รูปภาพหลัก (ถ้ามี)
            if (article.imageUrl.isNotEmpty) _buildArticleImage(),

            // เนื้อหาบทความ
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // หัวข้อบทความ
                  _buildArticleTitle(),

                  const SizedBox(height: 16),

                  // ข้อมูลบทความ (ผู้เขียน, วันที่, หมวดหมู่)
                  _buildArticleInfo(),

                  const SizedBox(height: 20),

                  // เนื้อหาบทความ
                  _buildArticleContent(),

                  const SizedBox(height: 30),

                  // ข้อมูลเพิ่มเติม
                  _buildAdditionalInfo(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArticleImage() {
    return Container(
      width: double.infinity,
      height: 250,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        image: article.imageUrl.isNotEmpty
            ? DecorationImage(
                image: NetworkImage(article.imageUrl),
                fit: BoxFit.cover,
                onError: (exception, stackTrace) {
                  // Handle error
                },
              )
            : null,
      ),
      child: article.imageUrl.isEmpty
          ? const Center(
              child: Icon(
                Icons.image,
                size: 64,
                color: Colors.grey,
              ),
            )
          : null,
    );
  }

  Widget _buildArticleTitle() {
    return Text(
      article.title,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
        height: 1.3,
      ),
    );
  }

  Widget _buildArticleInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          // ผู้เขียน
          Row(
            children: [
              const Icon(
                Icons.person,
                size: 18,
                color: AppConstants.primaryColor,
              ),
              const SizedBox(width: 8),
              const Text(
                'ຜູ້ຂຽນ: ',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              Expanded(
                child: Text(
                  article.authorName,
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // วันที่สร้าง
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 18,
                color: AppConstants.primaryColor,
              ),
              const SizedBox(width: 8),
              const Text(
                'ວັນທີ: ',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              Expanded(
                child: Text(
                  _formatDate(article.createdAt),
                  style: const TextStyle(color: Colors.black54),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // หมวดหมู่
          Row(
            children: [
              const Icon(
                Icons.category,
                size: 18,
                color: AppConstants.primaryColor,
              ),
              const SizedBox(width: 8),
              const Text(
                'ໝວດໝູ່: ',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    article.category,
                    style: const TextStyle(
                      color: AppConstants.primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildArticleContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ເນື້ອຫາບົດຄວາມ',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppConstants.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            article.content,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black87,
              height: 1.6,
            ),
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalInfo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Icon(
              //   article.isPublished ? Icons.visibility : Icons.visibility_off,
              //   size: 20,
              //   color: article.isPublished ? Colors.green : Colors.orange,
              // ),
              const SizedBox(width: 8),
              Text(
                article.isPublished ? 'ເຜີຍແຜ່ແລ້ວ' : 'ร่าง',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  color: article.isPublished ? Colors.green : Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'ອັບເດດລ່າສຸດ: ${_formatDate(article.updatedAt)}',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[600],
            ),
          ),
          if (article.views > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.visibility, size: 16, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  'ຄົນເບິ່ງ: ${article.views} ຄັ້ງ',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
