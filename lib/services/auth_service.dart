import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Check if user is signed in
  bool get isSignedIn => _auth.currentUser != null;

  // Get user stream
  Stream<User?> get userStream => _auth.authStateChanges();

  // เปลี่ยนเบอร์เป็นอีเมล เช่น: +8562099999999 -> 8562099999999@petbloom.app
  String _phoneToEmail(String phoneNumber) {
    return '${phoneNumber.replaceAll('+', '')}@petbloom.app';
  }

  // ฟังก์ชันล้างข้อมูลทั้งหมด
  Future<void> clearAllUserData() async {
    try {
      print('Starting to clear all user data...');

      // 1. Sign out จาก Firebase
      if (_auth.currentUser != null) {
        print('Current user: ${_auth.currentUser?.uid}');
        await _auth.signOut();
        print('Firebase user signed out');
      }

      // 2. ล้าง SharedPreferences (ถ้ามี)
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        print('SharedPreferences cleared');
      } catch (e) {
        print('SharedPreferences not available or error: $e');
      }

      // 3. รอให้การ sign out เสร็จสิ้น
      await Future.delayed(const Duration(milliseconds: 500));

      print('All user data cleared successfully');
    } catch (e) {
      print('Error clearing user data: $e');
      rethrow;
    }
  }

  // Sign out (ใช้ฟังก์ชันล้างข้อมูลทั้งหมด)
  Future<void> signOut() async {
    await clearAllUserData();
  }

  // Original sign in function with improvements
  Future<UserCredential> signInWithPhoneAndPassword(
      String phone, String password) async {
    try {
      // ล้างข้อมูลเก่าก่อน sign in
      await clearAllUserData();
      await Future.delayed(const Duration(milliseconds: 300));

      String email = _phoneToEmail(phone);
      print('Attempting to sign in with email: $email');

      UserCredential result = await _auth.signInWithEmailAndPassword(
          email: email, password: password);

      print('Sign in successful: ${result.user?.uid}');
      return result;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuth Error: ${e.code} - ${e.message}');

      // แปลข้อความ error เป็นภาษาไทย
      switch (e.code) {
        case 'user-not-found':
          throw 'ไม่พบบัญชีผู้ใช้นี้';
        case 'wrong-password':
          throw 'รหัสผ่านไม่ถูกต้อง';
        case 'invalid-email':
          throw 'รูปแบบข้อมูลไม่ถูกต้อง';
        case 'user-disabled':
          throw 'บัญชีนี้ถูกปิดใช้งาน';
        case 'too-many-requests':
          throw 'มีการพยายามเข้าสู่ระบบมากเกินไป กรุณารอสักครู่';
        case 'network-request-failed':
          throw 'ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้';
        default:
          throw e.message ?? 'เข้าสู่ระบบล้มเหลว';
      }
    } catch (e) {
      print('General error: $e');
      throw 'เกิดข้อผิดพลาด: $e';
    }
  }

  // Create account with phone and password
  Future<UserCredential> createUserWithPhoneAndPassword(
    String phone,
    String password,
  ) async {
    try {
      // ล้างข้อมูลเก่าก่อนสร้างบัญชี
      await clearAllUserData();
      await Future.delayed(const Duration(milliseconds: 300));

      String email = _phoneToEmail(phone);
      print('Attempting to create account with email: $email');

      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      print('Account created successfully: ${result.user?.uid}');

      // Sign out ทันทีหลังจากสร้างบัญชี เพื่อให้ผู้ใช้ต้อง login เอง
      await _auth.signOut();

      return result;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuth Error: ${e.code} - ${e.message}');

      switch (e.code) {
        case 'email-already-in-use':
          throw 'หมายเลขโทรศัพท์นี้ถูกใช้งานแล้ว';
        case 'weak-password':
          throw 'รหัสผ่านไม่ปลอดภัยพอ (ต้องมีอย่างน้อย 6 ตัวอักษร)';
        case 'invalid-email':
          throw 'รูปแบบข้อมูลไม่ถูกต้อง';
        case 'operation-not-allowed':
          throw 'การสร้างบัญชีไม่ได้รับอนุญาต';
        case 'network-request-failed':
          throw 'ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้';
        default:
          throw e.message ?? 'สร้างบัญชีล้มเหลว';
      }
    } catch (e) {
      print('General error: $e');
      throw 'เกิดข้อผิดพลาด: $e';
    }
  }

  // Reset password
  Future<void> resetPassword(String phone) async {
    try {
      String email = _phoneToEmail(phone);
      print('Sending password reset email to: $email');

      await _auth.sendPasswordResetEmail(email: email);
      print('Password reset email sent successfully');
    } on FirebaseAuthException catch (e) {
      print('Reset password error: ${e.code} - ${e.message}');

      switch (e.code) {
        case 'user-not-found':
          throw 'ไม่พบบัญชีผู้ใช้นี้';
        case 'invalid-email':
          throw 'รูปแบบข้อมูลไม่ถูกต้อง';
        case 'network-request-failed':
          throw 'ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้';
        default:
          throw e.message ?? 'ส่งอีเมลรีเซ็ตรหัสผ่านล้มเหลว';
      }
    } catch (e) {
      print('General error: $e');
      throw 'เกิดข้อผิดพลาด: $e';
    }
  }

  // Update password (for logged in user)
  Future<void> updatePassword(String newPassword) async {
    try {
      if (_auth.currentUser != null) {
        await _auth.currentUser!.updatePassword(newPassword);
        print('Password updated successfully');
      } else {
        throw 'ไม่พบผู้ใช้ที่เข้าสู่ระบบ';
      }
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'weak-password':
          throw 'รหัสผ่านไม่ปลอดภัยพอ';
        case 'requires-recent-login':
          throw 'กรุณาเข้าสู่ระบบใหม่ก่อนเปลี่ยนรหัสผ่าน';
        default:
          throw e.message ?? 'เปลี่ยนรหัสผ่านล้มเหลว';
      }
    }
  }

  // Delete user account
  Future<void> deleteAccount() async {
    try {
      if (_auth.currentUser != null) {
        await _auth.currentUser!.delete();
        await clearAllUserData(); // ล้างข้อมูลหลังจากลบบัญชี
        print('Account deleted successfully');
      } else {
        throw 'ไม่พบผู้ใช้ที่เข้าสู่ระบบ';
      }
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'requires-recent-login':
          throw 'กรุณาเข้าสู่ระบบใหม่ก่อนลบบัญชี';
        default:
          throw e.message ?? 'ลบบัญชีล้มเหลว';
      }
    }
  }

  // Reload current user
  Future<void> reloadUser() async {
    try {
      if (_auth.currentUser != null) {
        await _auth.currentUser!.reload();
        print('User data reloaded');
      }
    } catch (e) {
      print('Error reloading user: $e');
    }
  }

  // Get current user email (derived from phone)
  String? getCurrentUserEmail() {
    return _auth.currentUser?.email;
  }

  // Get current user phone (extracted from email)
  String? getCurrentUserPhone() {
    final email = _auth.currentUser?.email;
    if (email != null && email.contains('@petbloom.app')) {
      final phoneNumber = email.replaceAll('@petbloom.app', '');
      return '+$phoneNumber';
    }
    return null;
  }

  // Check if phone number exists
  Future<bool> phoneNumberExists(String phone) async {
    try {
      String email = _phoneToEmail(phone);

      // พยายาม sign in ด้วย email และ password ที่ผิด
      // ถ้าได้ error wrong-password แสดงว่ามี user อยู่
      // ถ้าได้ error user-not-found แสดงว่าไม่มี user
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: 'dummy_password_for_checking_existence',
      );

      return true; // ถ้าไม่ error แสดงว่า password ถูกต้อง (แต่น่าจะไม่เกิดขึ้น)
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        return true; // มี user อยู่แต่ password ผิด
      } else if (e.code == 'user-not-found') {
        return false; // ไม่มี user
      } else {
        return false; // error อื่นๆ ถือว่าไม่มี user
      }
    } catch (e) {
      return false;
    }
  }
}
