import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:petbloom_app/models/article_model.dart';
import 'package:petbloom_app/services/article_service.dart';
import 'package:petbloom_app/widgets/article_card.dart';
import 'package:petbloom_app/widgets/custom_widgets.dart';
import 'package:petbloom_app/utils/constants.dart';
import 'package:petbloom_app/screen/Admin/article_detail_screen.dart';

class AnimalDetailScreen extends StatefulWidget {
  final String? animalType;

  const AnimalDetailScreen({
    Key? key,
    this.animalType,
  }) : super(key: key);

  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  String _selectedCategory = 'ທັງໝົດ';
  List<String> _categories = ['ທັງໝົດ'];
  String _animalType = 'Unknown';

  @override
  void initState() {
    super.initState();
    // ตั้งค่าเริ่มต้นจาก widget parameter
    if (widget.animalType != null) {
      _animalType = widget.animalType!;
    }
    _initializeCategories();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ดึง arguments หลังจาก context พร้อมแล้ว (สำหรับ named route)
    if (widget.animalType == null) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (kDebugMode) {
        print('DEBUG: arguments received = $args');
      }
      if (args is String && args.isNotEmpty) {
        if (kDebugMode) {
          print('DEBUG: setting _animalType to $args');
        }
        setState(() {
          _animalType = args;
        });
      }
    }
  }

  void _initializeCategories() {
    const categories = AppConstants.articleCategories;
    _categories = ['ທັງໝົດ', ...categories];
    _selectedCategory = 'ທັງໝົດ';
  }

  String _getAnimalDisplayName(String animalType) {
    if (kDebugMode) {
      print('DEBUG: _getAnimalDisplayName input = $animalType');
    }
    switch (animalType.toLowerCase()) {
      case 'dog':
        return 'ໝາ';
      case 'cat':
        return 'ແມວ';
      case 'bird':
        return 'ນົກ';
      case 'fish':
        return 'ປາ';
      case 'rabbit':
        return 'ກະຕ່າຍ';
      case 'hamster':
        return 'ໜູ';
      case 'snake':
        return 'ງູ';
      case 'horses':
        return 'ມ້າ';
      default:
        return animalType;
    }
  }

  List<Article> _filterArticlesByAnimal(List<Article> articles) {
    return articles.where((article) {
      return article.category.toLowerCase() == _animalType.toLowerCase() ||
          article.title.toLowerCase().contains(_animalType.toLowerCase()) ||
          article.content.toLowerCase().contains(_animalType.toLowerCase()) ||
          article.tags
              .any((tag) => tag.toLowerCase() == _animalType.toLowerCase());
    }).toList();
  }

  List<Article> _filterArticlesByCategory(List<Article> articles) {
    if (_selectedCategory == 'ທັງໝົດ') {
      return _filterArticlesByAnimal(articles);
    } else {
      final animalArticles = _filterArticlesByAnimal(articles);
      return animalArticles
          .where((article) => article.category == _selectedCategory)
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    // ตรวจสอบ arguments ใน build method ด้วย
    if (widget.animalType == null && _animalType == 'Unknown') {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (kDebugMode) {
        print('DEBUG: Route name = ${ModalRoute.of(context)?.settings.name}');
        print('DEBUG: Arguments = $args');
        print('DEBUG: Arguments type = ${args.runtimeType}');
      }
      if (args is String && args.isNotEmpty) {
        _animalType = args;
        if (kDebugMode) {
          print('DEBUG: Updated _animalType in build = $_animalType');
        }
      }
    }

    if (kDebugMode) {
      print('DEBUG: Final _animalType in build = $_animalType');
    }

    return Scaffold(
      appBar: CustomAppBar(
        title:
            _animalType, // เปลี่ยนจาก _getAnimalDisplayName(_animalType) เป็น _animalType
        showBackButton: true,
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
                final filteredArticles = _filterArticlesByCategory(articles);

                if (filteredArticles.isEmpty) {
                  return EmptyState(
                    message: _selectedCategory == 'ທົງໝົດ'
                        ? 'ຍັງບໍ່ມີບົດຄວາມກ່ຽວກັບ ${_getAnimalDisplayName(_animalType)}'
                        : 'ບໍ່ມີບົດຄວາມກ່ຽວກັບ ${_getAnimalDisplayName(_animalType)} ໃນໝວດໝູ່ "$_selectedCategory"',
                    icon: Icons.pets,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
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
