import 'package:cloud_firestore/cloud_firestore.dart';

class Article {
  final String id;
  final String title;
  final String content;
  final String imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String animalType;
  final String adminId;
  final String adminName;
  final String adminEmail;
  final String category;
  final bool isPublished;
  final int views;
  final List<String> tags;
  final int likes; // เปลี่ยนจาก getter เป็น field จริง
  final List<String> likedBy; // เพิ่ม field สำหรับเก็บ user ที่ like

  Article({
    required this.id,
    required this.title,
    required this.content,
    required this.imageUrl,
    required this.animalType,
    required this.createdAt,
    required this.updatedAt,
    required this.adminId,
    required this.adminName,
    required this.adminEmail,
    required this.category,
    this.isPublished = true,
    this.views = 0,
    this.tags = const [],
    this.likes = 0, // เพิ่ม default value
    this.likedBy = const [], // เพิ่ม default value
    required String authorId,
    required String authorName,
  });

  factory Article.fromMap(Map<String, dynamic> map, String id) {
    return Article(
      id: id,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
      adminId: map['adminId'] ?? '',
      adminName: map['adminName'] ?? '',
      adminEmail: map['adminEmail'] ?? '',
      category: map['category'] ?? '',
      isPublished: map['isPublished'] ?? true,
      views: map['views'] ?? 0,
      tags: List<String>.from(map['tags'] ?? []),
      likes: map['likes'] ?? 0, // เพิ่ม parsing likes
      likedBy: List<String>.from(map['likedBy'] ?? []), // เพิ่ม parsing likedBy
      authorId: '',
      authorName: '',
      animalType: map['animalType'] ?? '',
    );
  }

  // Helper method สำหรับแปลง DateTime
  static DateTime _parseDateTime(dynamic dateValue) {
    if (dateValue == null) {
      return DateTime.now();
    }

    // ถ้าเป็น Timestamp object จาก Firestore
    if (dateValue is Timestamp) {
      return dateValue.toDate();
    }

    // ถ้าเป็น String
    if (dateValue is String) {
      try {
        return DateTime.parse(dateValue);
      } catch (e) {
        print('Error parsing date string: $dateValue, Error: $e');
        return DateTime.now();
      }
    }

    // ถ้าเป็น int (milliseconds since epoch)
    if (dateValue is int) {
      return DateTime.fromMillisecondsSinceEpoch(dateValue);
    }

    // กรณีอื่นๆ ให้ใช้เวลาปัจจุบัน
    print('Unknown date format: $dateValue (${dateValue.runtimeType})');
    return DateTime.now();
  }

  // เพิ่ม method สำหรับตรวจสอบว่า user like แล้วหรือยัง
  bool isLikedBy(String userId) {
    return likedBy.contains(userId);
  }

  String get authorName => adminName;
  String get summary {
    if (content.length <= 100) {
      return content;
    }
    return '${content.substring(0, 100)}...';
  }

  DateTime get publishedAt => createdAt;
  Object? get authorId => null;

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'adminId': adminId,
      'adminName': adminName,
      'adminEmail': adminEmail,
      'category': category,
      'isPublished': isPublished,
      'views': views,
      'tags': tags,
      'animalType': animalType,
      'likes': likes, // เพิ่ม likes ใน toMap
      'likedBy': likedBy, // เพิ่ม likedBy ใน toMap
    };
  }

  Article copyWith({
    String? id,
    String? title,
    String? content,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? adminId,
    String? adminName,
    String? adminEmail,
    String? category,
    bool? isPublished,
    int? views,
    List<String>? tags,
    String? animalType,
    int? likes, // เพิ่ม likes parameter
    List<String>? likedBy, // เพิ่ม likedBy parameter
  }) {
    return Article(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      adminId: adminId ?? this.adminId,
      adminName: adminName ?? this.adminName,
      adminEmail: adminEmail ?? this.adminEmail,
      category: category ?? this.category,
      isPublished: isPublished ?? this.isPublished,
      views: views ?? this.views,
      tags: tags ?? this.tags,
      likes: likes ?? this.likes, // เพิ่ม likes
      likedBy: likedBy ?? this.likedBy, // เพิ่ม likedBy
      authorId: '',
      authorName: '',
      animalType: animalType ?? this.animalType,
    );
  }
}
