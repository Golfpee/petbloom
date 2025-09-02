import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:petbloom_app/services/image_service.dart';
import '../models/article_model.dart';
import 'firebase_service.dart';
import 'dart:io';

class ArticleService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ==================== GET METHODS ====================

  /// Get all published articles for home screen
  static Stream<List<Article>> getPublishedArticles() {
    return _firestore
        .collection(FirebaseService.articlesCollection)
        .where('isPublished', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Article.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Get published articles as Future (สำหรับกรณีที่ไม่ต้องการ real-time)
  static Future<List<Article>> getPublishedArticlesFuture() async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Article.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('ไม่สามารถดึงข้อมูลบทความที่เผยแพร่ได้: $e');
    }
  }

  /// Get articles by admin (for admin panel)
  static Stream<List<Article>> getArticlesByAdmin(String adminId) {
    return _firestore
        .collection(FirebaseService.articlesCollection)
        .where('adminId', isEqualTo: adminId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Article.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Get articles by user as Stream (real-time updates)
  static Stream<List<Article>> getArticlesByUserStream(String userId) {
    return _firestore
        .collection(FirebaseService.articlesCollection)
        .where('adminId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Article.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Get articles by user (for user dashboard or profile)
  static Future<List<Article>> getArticlesByUser(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('adminId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Article.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('Error getting articles by user: $e');
    }
  }

  /// Get single article by ID
  static Future<Article?> getArticle(String articleId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .get();

      if (doc.exists) {
        return Article.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting article: $e');
    }
  }

  /// Get article as Stream for real-time updates
  static Stream<Article?> getArticleStream(String articleId) {
    return _firestore
        .collection(FirebaseService.articlesCollection)
        .doc(articleId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists) {
        return Article.fromMap(snapshot.data()!, snapshot.id);
      }
      return null;
    });
  }

  /// Get articles by category
  static Stream<List<Article>> getArticlesByCategory(String category) {
    return _firestore
        .collection(FirebaseService.articlesCollection)
        .where('category', isEqualTo: category)
        .where('isPublished', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Article.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// Get published articles by category (Future version)
  static Future<List<Article>> getPublishedArticlesByCategory(
      String category) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: true)
          .where('category', isEqualTo: category)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Article.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('ไม่สามารถดึงข้อมูลบทความตามหมวดหมู่ได้: $e');
    }
  }

  /// Get published articles by animal type
  static Future<List<Article>> getPublishedArticlesByAnimal(
      String animalType) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: true)
          .where('animalType', isEqualTo: animalType)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Article.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('ไม่สามารถดึงข้อมูลบทความตามประเภทสัตว์ได้: $e');
    }
  }

  /// Search articles by title or content
  static Future<List<Article>> searchArticles(String searchTerm) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      final searchTermLower = searchTerm.toLowerCase();

      return querySnapshot.docs
          .map((doc) => Article.fromMap(doc.data(), doc.id))
          .where((article) =>
              article.title.toLowerCase().contains(searchTermLower) ||
              article.content.toLowerCase().contains(searchTermLower) ||
              article.tags
                  .any((tag) => tag.toLowerCase().contains(searchTermLower)))
          .toList();
    } catch (e) {
      throw Exception('Error searching articles: $e');
    }
  }

  /// Search published articles
  static Future<List<Article>> searchPublishedArticles(
      String searchTerm) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      final allArticles = querySnapshot.docs
          .map((doc) => Article.fromMap(doc.data(), doc.id))
          .toList();

      return allArticles.where((article) {
        return article.title.toLowerCase().contains(searchTerm.toLowerCase()) ||
            article.content.toLowerCase().contains(searchTerm.toLowerCase()) ||
            article.category.toLowerCase().contains(searchTerm.toLowerCase());
      }).toList();
    } catch (e) {
      throw Exception('ไม่สามารถค้นหาบทความได้: $e');
    }
  }

  // ==================== CREATE METHOD ====================

  /// Create new article
  static Future<String> createArticle(
    Article article, {
    required String title,
    required String content,
    required String category,
    required String animalType,
    required List<String> tags,
    File? imageFile,
  }) async {
    try {
      final user = FirebaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final isAdmin = await FirebaseService.isAdmin(user.uid);
      if (!isAdmin) throw Exception('Access denied: Admin privileges required');

      final adminData = await FirebaseService.getUserData(user.uid);
      if (adminData == null) throw Exception('Admin data not found');

      String imageUrl = '';
      if (imageFile != null) {
        imageUrl = await ImageService.uploadImage(imageFile, user.uid);
      }

      final now = DateTime.now();
      final newArticle = Article(
        id: '',
        title: title,
        content: content,
        imageUrl: imageUrl,
        createdAt: now,
        updatedAt: now,
        adminId: user.uid,
        adminName: adminData['name'] ?? user.displayName ?? 'Admin',
        adminEmail: adminData['email'] ?? user.email ?? '',
        category: category,
        tags: tags,
        isPublished: true,
        views: 0,
        likes: 0,
        likedBy: [],
        authorId: '',
        authorName: '',
        animalType: animalType,
      );

      final docRef = await _firestore
          .collection(FirebaseService.articlesCollection)
          .add(newArticle.toMap());

      return docRef.id;
    } catch (e) {
      throw Exception('Error creating article: $e');
    }
  }

  // ==================== LIKE SYSTEM METHODS ====================

  /// Toggle like status for an article
  static Future<void> toggleLike(String articleId, String userId) async {
    try {
      if (userId.isEmpty) {
        throw Exception('User ID cannot be empty');
      }

      final articleRef = _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId);

      await _firestore.runTransaction((transaction) async {
        final articleSnapshot = await transaction.get(articleRef);

        if (!articleSnapshot.exists) {
          throw Exception('Article not found');
        }

        final articleData = articleSnapshot.data()!;
        final currentLikes = (articleData['likes'] ?? 0) as int;
        final likedBy = List<String>.from(articleData['likedBy'] ?? []);

        if (likedBy.contains(userId)) {
          // User already liked - remove like
          likedBy.remove(userId);
          transaction.update(articleRef, {
            'likes': currentLikes > 0 ? currentLikes - 1 : 0,
            'likedBy': likedBy,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } else {
          // User hasn't liked - add like
          likedBy.add(userId);
          transaction.update(articleRef, {
            'likes': currentLikes + 1,
            'likedBy': likedBy,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error toggling like: $e');
      }
      throw Exception('ไม่สามารถอัปเดตการกดไลค์ได้: $e');
    }
  }

  /// Check if article is liked by user
  static Future<bool> isArticleLiked(String articleId, String userId) async {
    try {
      if (userId.isEmpty) return false;

      final doc = await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .get();

      if (doc.exists) {
        final likedBy = List<String>.from(doc.data()?['likedBy'] ?? []);
        return likedBy.contains(userId);
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error checking like status: $e');
      }
      return false;
    }
  }

  /// Get like count for an article
  static Future<int> getLikeCount(String articleId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .get();

      if (doc.exists) {
        return (doc.data()?['likes'] ?? 0) as int;
      }
      return 0;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting like count: $e');
      }
      return 0;
    }
  }

  /// Get users who liked the article
  static Future<List<String>> getArticleLikers(String articleId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .get();

      if (doc.exists) {
        return List<String>.from(doc.data()?['likedBy'] ?? []);
      }
      return [];
    } catch (e) {
      if (kDebugMode) {
        print('Error getting article likers: $e');
      }
      return [];
    }
  }

  /// Get most liked articles
  static Future<List<Article>> getMostLikedArticles({int limit = 10}) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: true)
          .orderBy('likes', descending: true)
          .limit(limit)
          .get();

      return querySnapshot.docs
          .map((doc) => Article.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('ไม่สามารถดึงข้อมูลบทความที่ได้รับความนิยมได้: $e');
    }
  }

  /// Get articles liked by user
  static Future<List<Article>> getArticlesLikedByUser(String userId) async {
    try {
      if (userId.isEmpty) return [];

      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('likedBy', arrayContains: userId)
          .where('isPublished', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Article.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw Exception('ไม่สามารถดึงข้อมูลบทความที่คุณถูกใจได้: $e');
    }
  }

  // ==================== UPDATE METHODS ====================

  /// Update article
  static Future<void> updateArticle({
    required String articleId,
    required String title,
    required String content,
    required String category,
    required List<String> tags,
    File? imageFile,
    String? existingImageUrl,
  }) async {
    try {
      final user = FirebaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final existingArticle = await getArticle(articleId);
      if (existingArticle == null) throw Exception('Article not found');

      final isAdmin = await FirebaseService.isAdmin(user.uid);
      if (!isAdmin && existingArticle.adminId != user.uid) {
        throw Exception('Access denied: You can only edit your own articles');
      }

      String imageUrl = existingImageUrl ?? '';

      if (imageFile != null) {
        if (existingImageUrl != null && existingImageUrl.isNotEmpty) {
          await FirebaseService.deleteImage(existingImageUrl);
        }

        final imagePath =
            'articles/${DateTime.now().millisecondsSinceEpoch}.jpg';
        imageUrl = await FirebaseService.uploadImage(imageFile, imagePath);
      }

      final updateData = {
        'title': title,
        'content': content,
        'imageUrl': imageUrl,
        'category': category,
        'tags': tags,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .update(updateData);
    } catch (e) {
      throw Exception('Error updating article: $e');
    }
  }

  /// Update publish status
  static Future<void> updatePublishStatus(
      String articleId, bool isPublished) async {
    try {
      await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .update({
        'isPublished': isPublished,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('ไม่สามารถอัปเดตสถานะการเผยแพร่ได้: $e');
    }
  }

  /// Publish article
  static Future<void> publishArticle(String articleId) async {
    await updatePublishStatus(articleId, true);
  }

  /// Unpublish article
  static Future<void> unpublishArticle(String articleId) async {
    await updatePublishStatus(articleId, false);
  }

  /// Toggle publish status
  static Future<void> togglePublishStatus(String articleId) async {
    try {
      final user = FirebaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final existingArticle = await getArticle(articleId);
      if (existingArticle == null) throw Exception('Article not found');

      final isAdmin = await FirebaseService.isAdmin(user.uid);
      if (!isAdmin && existingArticle.adminId != user.uid) {
        throw Exception('Access denied');
      }

      await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .update({
        'isPublished': !existingArticle.isPublished,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Error toggling publish status: $e');
    }
  }

  /// Check if article is published
  static Future<bool> isArticlePublished(String articleId) async {
    try {
      final doc = await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .get();

      if (doc.exists) {
        final data = doc.data();
        return data?['isPublished'] ?? false;
      }
      return false;
    } catch (e) {
      throw Exception('ไม่สามารถตรวจสอบสถานะบทความได้: $e');
    }
  }

  /// Increment article views
  static Future<void> incrementViews(String articleId) async {
    try {
      await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .update({'views': FieldValue.increment(1)});
    } catch (e) {
      if (kDebugMode) {
        print('Warning: Could not increment views for article $articleId: $e');
      }
    }
  }

  // ==================== DELETE METHODS ====================

  /// Delete article
  static Future<void> deleteArticle(String articleId) async {
    try {
      final user = FirebaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final existingArticle = await getArticle(articleId);
      if (existingArticle == null) throw Exception('Article not found');

      final isAdmin = await FirebaseService.isAdmin(user.uid);
      if (!isAdmin && existingArticle.adminId != user.uid) {
        throw Exception('Access denied: You can only delete your own articles');
      }

      if (existingArticle.imageUrl.isNotEmpty) {
        try {
          await FirebaseService.deleteImage(existingArticle.imageUrl);
        } catch (e) {
          if (kDebugMode) {
            print('Warning: Could not delete article image: $e');
          }
        }
      }

      await _firestore
          .collection(FirebaseService.articlesCollection)
          .doc(articleId)
          .delete();
    } catch (e) {
      throw Exception('Error deleting article: $e');
    }
  }

  /// Delete multiple articles (bulk delete)
  static Future<void> deleteMultipleArticles(List<String> articleIds) async {
    try {
      final user = FirebaseService.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final isAdmin = await FirebaseService.isAdmin(user.uid);
      if (!isAdmin) throw Exception('Access denied: Admin privileges required');

      final batch = _firestore.batch();

      for (String articleId in articleIds) {
        final existingArticle = await getArticle(articleId);
        if (existingArticle != null) {
          if (existingArticle.imageUrl.isNotEmpty) {
            try {
              await FirebaseService.deleteImage(existingArticle.imageUrl);
            } catch (e) {
              if (kDebugMode) {
                print(
                    'Warning: Could not delete image for article $articleId: $e');
              }
            }
          }

          batch.delete(_firestore
              .collection(FirebaseService.articlesCollection)
              .doc(articleId));
        }
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Error deleting multiple articles: $e');
    }
  }

  // ==================== UTILITY & COUNT METHODS ====================

  /// Get articles count by user
  static Future<int> getArticlesCountByUser(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('adminId', isEqualTo: userId)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('Error getting articles count: $e');
    }
  }

  /// Get published articles count by user
  static Future<int> getPublishedArticlesCountByUser(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('adminId', isEqualTo: userId)
          .where('isPublished', isEqualTo: true)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('Error getting published articles count: $e');
    }
  }

  /// Get published articles count
  static Future<int> getPublishedArticlesCount() async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: true)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('ไม่สามารถนับจำนวนบทความได้: $e');
    }
  }

  /// Get draft articles count
  static Future<int> getDraftArticlesCount() async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: false)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('ไม่สามารถนับจำนวนบทความร่างได้: $e');
    }
  }

  /// Get all categories
  static Future<List<String>> getAllCategories() async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: true)
          .get();

      final categories = <String>{};
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        if (data['category'] != null) {
          categories.add(data['category'] as String);
        }
      }

      return categories.toList()..sort();
    } catch (e) {
      throw Exception('Error getting categories: $e');
    }
  }

  /// Get all tags
  static Future<List<String>> getAllTags() async {
    try {
      final querySnapshot = await _firestore
          .collection(FirebaseService.articlesCollection)
          .where('isPublished', isEqualTo: true)
          .get();

      final tags = <String>{};
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        if (data['tags'] != null) {
          final articleTags = List<String>.from(data['tags']);
          tags.addAll(articleTags);
        }
      }

      return tags.toList()..sort();
    } catch (e) {
      throw Exception('Error getting tags: $e');
    }
  }

  // Legacy methods for compatibility
  static getArticleById(String articleId) => getArticle(articleId);
  fetchArticles() => getPublishedArticlesFuture();
}
