import 'package:flutter/material.dart';
import 'package:petbloom_app/models/article_model.dart';
import 'package:petbloom_app/screen/Admin/article_detail_screen.dart';
import 'package:petbloom_app/services/article_service.dart';
import 'package:petbloom_app/widgets/article_card.dart';
// ignore: unused_import
import 'package:petbloom_app/screens/article_detail_screen.dart'; // เพิ่ม import นี้

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Article> _articles = [];
  List<Article> _filteredArticles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  Future<void> _loadArticles() async {
    try {
      // เปลี่ยนจาก fetchArticles() เป็น getPublishedArticlesFuture()
      List<Article> articles =
          await ArticleService.getPublishedArticlesFuture();
      setState(() {
        _articles = articles;
        _filteredArticles = articles;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ດຶງຂໍ້ມູນບັດຄວາມລົ້ມເຫລວ")),
      );
    }
  }

  void _filterArticles(String query) {
    if (query.isEmpty) {
      setState(() => _filteredArticles = _articles);
    } else {
      setState(() {
        _filteredArticles = _articles
            .where((article) =>
                article.title.toLowerCase().contains(query.toLowerCase()) ||
                article.content.toLowerCase().contains(query.toLowerCase()) ||
                article.category.toLowerCase().contains(query.toLowerCase()) ||
                article.tags.any(
                    (tag) => tag.toLowerCase().contains(query.toLowerCase())))
            .toList();
      });
    }
  }

  // เพิ่ม method สำหรับ navigate ไปหน้า detail
  void _navigateToArticleDetail(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ArticleDetailScreen(article: article),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA3C04F),
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text("ຄົ້ນຫາບັດຄວາມສັດລ້ຽງ"),
      ),
      body: Column(
        children: [
          // 🔍 ช่องค้นหา
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterArticles,
              decoration: InputDecoration(
                hintText: "ພິມຄໍາທີ່ຕ້ອງການຄົ້ນຫາ...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // 📑 แสดงผลลัพธ์
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredArticles.isEmpty
                    ? Center(
                        child: Text(
                          _searchController.text.isEmpty
                              ? "ພິມຄໍາຄົ້ນຫາເພື່ອເລີ່ມຕົ້ນ"
                              : "ບໍ່ພົບບັດຄວາມທີ່ຄົ້ນຫາ",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredArticles.length,
                        itemBuilder: (context, index) {
                          return ArticleCard(
                            article: _filteredArticles[index],
                            onTap: () => _navigateToArticleDetail(
                                _filteredArticles[index]), // เพิ่ม onTap นี้
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
