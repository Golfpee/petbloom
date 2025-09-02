import 'package:flutter/material.dart';
import 'package:petbloom_app/models/article_model.dart';
import 'package:petbloom_app/services/article_service.dart';
import 'package:petbloom_app/widgets/article_card.dart';
import 'package:petbloom_app/widgets/custom_widgets.dart';
import 'package:petbloom_app/utils/constants.dart';
import 'package:petbloom_app/screen/Admin/article_detail_screen.dart';

class AllArticlesScreen extends StatefulWidget {
  const AllArticlesScreen({Key? key, String? initialCategory})
      : super(key: key);

  @override
  State<AllArticlesScreen> createState() => _AllArticlesScreenState();
}

class _AllArticlesScreenState extends State<AllArticlesScreen> {
  String _selectedCategory = 'ທັງໆົດ';
  List<String> _categories = ['ທັງໝົດ'];

  @override
  void initState() {
    super.initState();
    _initializeCategories();
  }

  void _initializeCategories() {
    // สร้างรายการ categories โดยตรวจสอบว่า AppConstants.articleCategories ไม่เป็น null
    const categories = AppConstants.articleCategories;
    _categories = ['ທັງໝົດ', ...categories];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'ບົດຄວາມທັງໝົດ',
        showBackButton: false,
      ),
      body: Column(
        children: [
          // Category Filter
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;

                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(category),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    backgroundColor: Colors.white,
                    selectedColor: AppConstants.primaryColor.withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? AppConstants.primaryColor
                          : Colors.grey[700],
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),

          // Articles List
          Expanded(
            child: StreamBuilder<List<Article>>(
              stream: ArticleService.getPublishedArticles(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('ເກີດຂໍ້ຜິດພາດ: ${snapshot.error}'),
                  );
                }

                final articles = snapshot.data ?? [];

                // Filter by category
                final filteredArticles = _selectedCategory == 'ທັງໝົດ'
                    ? articles
                    : articles
                        .where(
                            (article) => article.category == _selectedCategory)
                        .toList();

                if (filteredArticles.isEmpty) {
                  return EmptyState(
                    message: _selectedCategory == 'ທັງໝົດ'
                        ? 'ຍັງບໍ່ມີບົດຄວາມ'
                        : 'ບໍ່ມີບົດຄວາມໃນໝວດໝູ່ "$_selectedCategory"',
                    icon: Icons.article,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    // Refresh categories in case they changed
                    setState(() {
                      _initializeCategories();
                    });
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: filteredArticles.length,
                    itemBuilder: (context, index) {
                      final article = filteredArticles[index];
                      return ArticleCard(
                        article: article,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ArticleDetailScreen(article: article),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
