// screens/article_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:petbloom_app/models/article_model.dart';
import 'package:petbloom_app/services/article_service.dart';
import 'package:petbloom_app/services/firebase_service.dart';

class ArticleDetailScreen extends StatefulWidget {
  final Article article;

  const ArticleDetailScreen({
    super.key,
    required this.article,
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  // ⭐ เพิ่ม state variables
  late Article currentArticle;
  bool isLiking = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    currentArticle = widget.article;
    _initializeScreen();
  }

  // ⭐ เพิ่ม method สำหรับ initialize
  Future<void> _initializeScreen() async {
    // เพิ่ม view count
    ArticleService.incrementViews(currentArticle.id);

    // โหลดข้อมูลล่าสุด
    await _refreshArticleData();

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  // ⭐ เพิ่ม method สำหรับรีเฟรชข้อมูล
  Future<void> _refreshArticleData() async {
    try {
      final latestArticle = await ArticleService.getArticle(currentArticle.id);
      if (latestArticle != null && mounted) {
        setState(() {
          currentArticle = latestArticle;
        });
      }
    } catch (e) {
      debugPrint('Error refreshing article data: $e');
    }
  }

  // ⭐ เพิ่ม method สำหรับจัดการ like
  Future<void> _handleLike() async {
    if (isLiking) return;

    final user = FirebaseService.currentUser;
    if (user == null) {
      _showLoginRequiredSnackBar();
      return;
    }

    setState(() {
      isLiking = true;
    });

    try {
      await ArticleService.toggleLike(currentArticle.id, user.uid);

      // รีเฟรชข้อมูลหลังจาก like
      await _refreshArticleData();

      _showLikeSnackBar();
    } catch (e) {
      _showErrorSnackBar('เกิดข้อผิดพลาด: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLiking = false;
        });
      }
    }
  }

  // ⭐ เพิ่ม helper methods สำหรับ UI
  Widget _buildLoadingIndicator() {
    if (!isLoading) return const SizedBox.shrink();

    return const Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: LinearProgressIndicator(
        backgroundColor: Colors.transparent,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }

  // ⭐ เพิ่ม/แก้ไข snackbar methods
  void _showLoginRequiredSnackBar() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ກະລຸນາເຂົ້າສູ່ລະບົບກ່ອນ'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  void _showLikeSnackBar() {
    final user = FirebaseService.currentUser;
    final isLiked = user != null ? currentArticle.isLikedBy(user.uid) : false;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isLiked
            ? 'ຂອບໃຈສຳລັບການສະຫນັບສະຫນູນ!'
            : 'ຍົກເລີກການສະຫນັບສະຫນູນແລ້ວ'),
        backgroundColor: isLiked ? Colors.green : Colors.grey,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              _buildSliverAppBar(context),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTitle(),
                      const SizedBox(height: 16),
                      _buildArticleInfo(),
                      const SizedBox(height: 24),
                      _buildContent(),
                      const SizedBox(height: 32),
                      _buildActionCard(context),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
          _buildLoadingIndicator(), // ⭐ เพิ่ม loading indicator
        ],
      ),
    );
  }

  // App Bar Section
  Widget _buildSliverAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        background: _buildHeroImage(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () => _showShareSnackBar(context),
        ),
      ],
    );
  }

  Widget _buildHeroImage() {
    // ตรวจสอบว่ามี imageUrl หรือไม่
    if (currentArticle.imageUrl.isEmpty) {
      return _buildPlaceholderImage();
    }

    return Hero(
      tag: 'article_image_${currentArticle.id}',
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Image.network(
          currentArticle.imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            print('Error loading image: $error'); // Debug
            return _buildImageError();
          },
          loadingBuilder: (context, child, loadingProgress) =>
              _buildImageLoading(child, loadingProgress),
        ),
      ),
    );
  }

  // Placeholder สำหรับกรณีที่ไม่มีรูป
  Widget _buildPlaceholderImage() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.blue.withOpacity(0.8),
            Colors.blue.withOpacity(0.6),
          ],
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.pets,
              size: 80,
              color: Colors.white,
            ),
            SizedBox(height: 16),
            Text(
              'Pet Bloom',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageError() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.grey.shade400,
            Colors.grey.shade600,
          ],
        ),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported,
              size: 64,
              color: Colors.white,
            ),
            SizedBox(height: 8),
            Text(
              'ບໍ່ສາມາດໂຫລດຮູບພາບໄດ້',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageLoading(Widget child, ImageChunkEvent? loadingProgress) {
    if (loadingProgress == null) return child;

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.blue.withOpacity(0.3),
            Colors.blue.withOpacity(0.1),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                      loadingProgress.expectedTotalBytes!
                  : null,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
            const SizedBox(height: 16),
            const Text(
              'ກຳລັງໂຫລດຮູບພາບ...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Title Section
  Widget _buildTitle() {
    return Text(
      currentArticle.title,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        height: 1.3,
      ),
    );
  }

  // Article Info Section
  Widget _buildArticleInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            icon: Icons.person,
            label: 'ຂຽນໂດຍ: ${currentArticle.adminName}',
          ),
          const SizedBox(height: 8),
          _buildInfoRow(
            icon: Icons.calendar_today,
            label: 'ວັນທີ: ${_formatDate(currentArticle.createdAt)}',
          ),
          if (currentArticle.createdAt != currentArticle.updatedAt) ...[
            const SizedBox(height: 8),
            _buildInfoRow(
              icon: Icons.edit,
              label: 'ແກ້ໄຂລ່າສຸດ: ${_formatDate(currentArticle.updatedAt)}',
            ),
          ],
          // ⭐ เพิ่มแสดงสถิติ views และ likes
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.visibility,
                count: currentArticle.views,
                label: 'ການເບິ່ງ',
              ),
              _buildStatItem(
                icon: Icons.favorite,
                count: currentArticle.likes,
                label: 'ການຖືກໃຈ',
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ⭐ เพิ่ม method สำหรับแสดงสถิติ
  Widget _buildStatItem({
    required IconData icon,
    required int count,
    required String label,
    Color? color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color ?? Colors.grey),
        const SizedBox(width: 4),
        Text(
          '$count $label',
          style: TextStyle(
            fontSize: 14,
            color: color ?? Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow({required IconData icon, required String label}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  // Content Section
  Widget _buildContent() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        currentArticle.content,
        style: const TextStyle(
          fontSize: 16,
          height: 1.6,
          color: Colors.black87,
        ),
      ),
    );
  }

  // ⭐ Action Card Section - ปรับปรุงใหม่
  Widget _buildActionCard(BuildContext context) {
    final user = FirebaseService.currentUser;
    final isLiked = user != null ? currentArticle.isLikedBy(user.uid) : false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ການດຳເນີນການ',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  icon: isLiked ? Icons.favorite : Icons.favorite_border,
                  label: 'Like (${currentArticle.likes})',
                  onTap: _handleLike,
                  color: isLiked ? Colors.red : Colors.blue,
                  isLoading: isLiking,
                ),
                _buildActionButton(
                  icon: Icons.bookmark_outline,
                  label: 'Save',
                  onTap: () => _showSaveSnackBar(context),
                ),
                _buildActionButton(
                  icon: Icons.share_outlined,
                  label: 'Share',
                  onTap: () => _showShareSnackBar(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ⭐ ปรับปรุง _buildActionButton
  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            isLoading
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(color ?? Colors.blue),
                    ),
                  )
                : Icon(icon, size: 24, color: color ?? Colors.blue),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color ?? Colors.blue,
                fontWeight: isLoading ? FontWeight.normal : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Snackbar Methods (เดิม - แก้ไขเล็กน้อย)
  void _showSaveSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ບັນທຶກບົດຄວາມແລ້ວ'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _showShareSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('ຟີເຈີແຊຣຈະມາໃນໄວໆນີ້'),
      ),
    );
  }

  // Date Formatter (เดิม)
  String _formatDate(DateTime date) {
    const months = [
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '10',
      '11',
      '12'
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
