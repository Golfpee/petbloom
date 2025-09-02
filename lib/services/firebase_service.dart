import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collections
  static const String articlesCollection = 'articles';
  static const String usersCollection = 'users';
  static const String categoriesCollection = 'categories';

  // Get current user
  static User? get currentUser => _auth.currentUser;

  // Check if user is admin
  static Future<bool> isAdmin(String userId) async {
    try {
      final doc =
          await _firestore.collection(usersCollection).doc(userId).get();
      // return doc.data()?['role'] == 'admin';
      return doc.data()?['isAdmin'] == true;
    } catch (e) {
      return false;
    }
  }

  // Upload image to Firebase Storage
  static Future<String> uploadImage(File imageFile, String path) async {
    try {
      final ref = _storage.ref().child(path);
      final uploadTask = await ref.putFile(imageFile);
      return await uploadTask.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Error uploading image: $e');
    }
  }

  // Delete image from Firebase Storage
  static Future<void> deleteImage(String imageUrl) async {
    try {
      if (imageUrl.isNotEmpty) {
        final ref = _storage.refFromURL(imageUrl);
        await ref.delete();
      }
    } catch (e) {
      // Image might not exist, ignore error
    }
  }

  // Get user data
  static Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final doc =
          await _firestore.collection(usersCollection).doc(userId).get();
      return doc.data();
    } catch (e) {
      return null;
    }
  }
}
