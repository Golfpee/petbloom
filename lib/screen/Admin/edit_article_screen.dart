import 'package:flutter/material.dart';
import 'dart:io';
import '../../models/article_model.dart';
import '../../services/article_service.dart';
import 'package:petbloom_app/widgets/article_form.dart';
import '../../widgets/custom_widgets.dart';
import '../../utils/helpers.dart';

class EditArticleScreen extends StatefulWidget {
  final Article article;

  const EditArticleScreen({Key? key, required this.article}) : super(key: key);

  @override
  State<EditArticleScreen> createState() => _EditArticleScreenState();
}

class _EditArticleScreenState extends State<EditArticleScreen> {
  bool _isLoading = false;

  Future<void> _updateArticle(
    String title,
    String content,
    String category,
    List<String> tags,
    File? imageFile,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await ArticleService.updateArticle(
        articleId: widget.article.id,
        title: title,
        content: content,
        category: category,
        tags: tags,
        imageFile: imageFile,
        existingImageUrl: widget.article.imageUrl,
      );

      if (mounted) {
        Helpers.showSnackBar(context, 'ອັບເດດບົດຄວາມຮຽບຮ້ອຍແລ້ວ');
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        Helpers.showSnackBar(context, 'ເກີດຂໍ້ຜິດພາດ: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'ແກ້ໄຂບົດຄວາມ'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ArticleForm(
          initialTitle: widget.article.title,
          initialContent: widget.article.content,
          initialCategory: widget.article.category,
          initialTags: widget.article.tags,
          initialImageUrl: widget.article.imageUrl,
          onSubmit: _updateArticle,
          isLoading: _isLoading,
        ),
      ),
    );
  }
}
