// services/user_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:petbloom_app/models/user_model.dart';

class UserService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ✅ ฟังก์ชันแปลง email กลับเป็นเบอร์โทร
  static String _emailToPhone(String email) {
    if (email.contains('@petbloom.app')) {
      String phone = email.split('@')[0];
      if (!phone.startsWith('+')) {
        phone = '+$phone';
      }
      return phone;
    }
    return email; // ถ้าไม่ใช่รูปแบบ email ของเรา
  }

  // 🆕 สร้างข้อมูลผู้ใช้ใน Firestore
  static Future<void> createUserProfile({
    required String uid,
    required String phoneNumber,
    required String name,
    String role = 'user',
    String? email,
    String? profileImageUrl,
  }) async {
    try {
      await _firestore.collection('users').doc(uid).set({
        'phoneNumber': phoneNumber,
        'name': name,
        'role': role,
        'email': email,
        'createdAt': Timestamp.fromDate(DateTime.now()),
        'lastLoginAt': Timestamp.fromDate(DateTime.now()),
        'isActive': true,
        'profileImageUrl': profileImageUrl,
      });
      print('✅ สร้างโปรไฟล์ผู้ใช้สำเร็จ: $uid');
    } catch (e) {
      print('❌ Error creating user profile: $e');
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການສ້າງໂປຣໄຟລ໌: $e');
    }
  }

  // 🆕 ซิงค์ข้อมูลผู้ใช้ที่ไม่มีใน Firestore
  static Future<void> syncMissingUsersFromAuth() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser != null) {
        print('🔄 กำลังตรวจสอบข้อมูลผู้ใช้: ${currentUser.uid}');

        final doc =
            await _firestore.collection('users').doc(currentUser.uid).get();

        if (!doc.exists) {
          print('📝 ไม่พบข้อมูลใน Firestore กำลังสร้างใหม่...');

          // สร้างข้อมูลใหม่จาก Authentication
          final phoneNumber = _emailToPhone(currentUser.email ?? '');

          await createUserProfile(
            uid: currentUser.uid,
            phoneNumber: phoneNumber,
            name: currentUser.displayName ?? 'ບໍ່ລະບຸຊື່',
            email: currentUser.email,
            profileImageUrl: currentUser.photoURL,
          );

          print('✅ สร้างข้อมูลผู้ใช้เรียบร้อย');
        } else {
          print('✅ ข้อมูลผู้ใช้มีอยู่แล้ว');
        }
      }
    } catch (e) {
      print('❌ Error syncing user: $e');
      // ไม่ throw exception เพื่อไม่ให้ login ล้มเหลว
    }
  }

  // 🆕 ตรวจสอบและสร้างข้อมูลผู้ใช้หากจำเป็น
  static Future<void> ensureUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();

      if (!doc.exists) {
        // หาข้อมูลจาก Authentication
        final currentUser = _auth.currentUser;
        if (currentUser != null && currentUser.uid == uid) {
          final phoneNumber = _emailToPhone(currentUser.email ?? '');

          await createUserProfile(
            uid: uid,
            phoneNumber: phoneNumber,
            name: currentUser.displayName ?? 'ບໍ່ລະບຸຊື່',
            email: currentUser.email,
            profileImageUrl: currentUser.photoURL,
          );
        }
      }
    } catch (e) {
      print('Error ensuring user profile: $e');
    }
  }

  // ✅ ดึงข้อมูล User ทั้งหมด พร้อมข้อมูลจาก Authentication
  static Future<List<AppUser>> getAllUsers() async {
    try {
      print('🔍 กำลังดึงข้อมูลผู้ใช้ทั้งหมด...');

      final QuerySnapshot querySnapshot = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .get();

      print('📊 พบข้อมูลใน Firestore: ${querySnapshot.docs.length} คน');

      List<AppUser> users = [];

      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;

        // ✅ ดึงข้อมูลเพิ่มเติมจาก Authentication ถ้าต้องการ
        String phoneNumber = data['phoneNumber'] ?? '';

        // ถ้าไม่มีเบอร์โทรใน Firestore ให้ลองดึงจาก Authentication
        if (phoneNumber.isEmpty) {
          try {
            // ใช้ email จาก Authentication มาแปลงเป็นเบอร์โทร
            final authUsers =
                await _auth.fetchSignInMethodsForEmail(data['email'] ?? '');
            if (authUsers.isNotEmpty) {
              phoneNumber = _emailToPhone(data['email'] ?? '');
            }
          } catch (e) {
            // ignore error
          }
        }

        // สร้าง AppUser object
        final user = AppUser.fromFirestore(doc.id, {
          ...data,
          'phoneNumber': phoneNumber, // ✅ ใช้เบอร์โทรที่ได้จากการประมวลผล
        });

        users.add(user);
      }

      print('✅ ดึงข้อมูลสำเร็จ: ${users.length} คน');
      return users;
    } catch (e) {
      print('❌ Error loading users: $e');
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການດຶງຂໍ້ມູນຜູ້ໃຊ້: $e');
    }
  }

  // ✅ ดึงข้อมูล User ตาม UID พร้อมข้อมูลจาก Authentication
  static Future<AppUser?> getUserByUid(String uid) async {
    try {
      final DocumentSnapshot doc =
          await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;

        // ✅ ดึงข้อมูลเพิ่มเติมจาก Authentication
        String phoneNumber = data['phoneNumber'] ?? '';

        if (phoneNumber.isEmpty && data['email'] != null) {
          phoneNumber = _emailToPhone(data['email']);
        }

        return AppUser.fromFirestore(doc.id, {
          ...data,
          'phoneNumber': phoneNumber,
        });
      }
      return null;
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການດຶງຂໍ້ມູນຜູ້ໃຊ້: $e');
    }
  }

  // ✅ ค้นหาผู้ใช้ตามเบอร์โทร
  static Future<List<AppUser>> searchUsersByPhone(String phoneNumber) async {
    try {
      // ค้นหาทั้งในรูปแบบเบอร์โทรและอีเมล
      final QuerySnapshot phoneQuery = await _firestore
          .collection('users')
          .where('phoneNumber', isGreaterThanOrEqualTo: phoneNumber)
          .where('phoneNumber', isLessThan: phoneNumber + 'z')
          .get();

      // ค้นหาในรูปแบบอีเมลด้วย
      final emailFormat = '${phoneNumber.replaceAll('+', '')}@petbloom.app';
      final QuerySnapshot emailQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: emailFormat)
          .get();

      Set<String> addedUids = {}; // เพื่อป้องกันการซ้ำ
      List<AppUser> users = [];

      // เพิ่มผลจากการค้นหาด้วยเบอร์โทร
      for (var doc in phoneQuery.docs) {
        if (!addedUids.contains(doc.id)) {
          final data = doc.data() as Map<String, dynamic>;
          users.add(AppUser.fromFirestore(doc.id, data));
          addedUids.add(doc.id);
        }
      }

      // เพิ่มผลจากการค้นหาด้วยอีเมล
      for (var doc in emailQuery.docs) {
        if (!addedUids.contains(doc.id)) {
          final data = doc.data() as Map<String, dynamic>;
          users.add(AppUser.fromFirestore(doc.id, {
            ...data,
            'phoneNumber': _emailToPhone(data['email'] ?? ''),
          }));
          addedUids.add(doc.id);
        }
      }

      return users;
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການຄົ້ນຫາ: $e');
    }
  }

  // ✅ นับจำนวน User ทั้งหมด
  static Future<int> getUserCount() async {
    try {
      final QuerySnapshot querySnapshot =
          await _firestore.collection('users').get();
      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການນັບຜູ້ໃຊ້: $e');
    }
  }

  // ✅ นับจำนวน User ที่สมัครวันนี้
  static Future<int> getTodayUserCount() async {
    try {
      final DateTime today = DateTime.now();
      final DateTime startOfDay = DateTime(today.year, today.month, today.day);
      final DateTime endOfDay =
          DateTime(today.year, today.month, today.day, 23, 59, 59);

      final QuerySnapshot querySnapshot = await _firestore
          .collection('users')
          .where('createdAt',
              isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .get();
      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການນັບຜູ້ໃຊ້ວັນນີ້: $e');
    }
  }

  // ✅ นับจำนวน Admin
  static Future<int> getAdminCount() async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'admin')
          .get();
      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການນັບຜູ້ດູແລ: $e');
    }
  }

  // ✅ นับจำนวน User ปกติ
  static Future<int> getRegularUserCount() async {
    try {
      final QuerySnapshot querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'user')
          .get();
      return querySnapshot.docs.length;
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການນັບຜູ້ໃຊ້ທົ່ວໄປ: $e');
    }
  }

  // ✅ อัปเดตเวลาเข้าใช้ล่าสุด
  static Future<void> updateLastLogin(String uid) async {
    try {
      // ตรวจสอบและสร้างข้อมูลผู้ใช้หากจำเป็น
      await ensureUserProfile(uid);

      await _firestore.collection('users').doc(uid).update({
        'lastLoginAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການອັບເດດເວລາເຂົ້າໃຊ້: $e');
    }
  }

  // ✅ เปลี่ยนสถานะการใช้งาน
  static Future<void> updateUserStatus(String uid, bool isActive) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'isActive': isActive,
      });
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການອັບເດດສະຖານະ: $e');
    }
  }

  // ✅ เปลี่ยนบทบาท (Admin เท่านั้น)
  static Future<void> updateUserRole(String uid, String newRole) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'role': newRole,
      });
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການອັບເດດບົດບາດ: $e');
    }
  }

  // ✅ ดึงสถิติรวม
  static Future<Map<String, int>> getUserStats() async {
    try {
      final totalUsers = await getUserCount();
      final todayUsers = await getTodayUserCount();
      final adminCount = await getAdminCount();
      final regularUserCount = await getRegularUserCount();

      return {
        'total': totalUsers,
        'today': todayUsers,
        'admins': adminCount,
        'users': regularUserCount,
      };
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການດຶງສະຖິຕິ: $e');
    }
  }

  // ✅ ฟังก์ชันใหม่: ซิงค์ข้อมูลจาก Authentication
  static Future<void> syncUserFromAuth(String uid) async {
    try {
      // ดึงข้อมูลจาก Authentication
      final User? authUser = _auth.currentUser;
      if (authUser != null && authUser.uid == uid) {
        // ดึงข้อมูลปัจจุบันจาก Firestore
        final doc = await _firestore.collection('users').doc(uid).get();

        if (doc.exists) {
          Map<String, dynamic> updateData = {};

          // อัปเดตเบอร์โทรถ้าจำเป็น
          if (authUser.email != null) {
            final phoneFromEmail = _emailToPhone(authUser.email!);
            updateData['phoneNumber'] = phoneFromEmail;
          }

          // อัปเดตชื่อถ้าจำเป็น
          if (authUser.displayName != null &&
              authUser.displayName!.isNotEmpty) {
            updateData['name'] = authUser.displayName!;
          }

          // อัปเดตรูปโปรไฟล์ถ้าจำเป็น
          if (authUser.photoURL != null) {
            updateData['profileImageUrl'] = authUser.photoURL!;
          }

          // บันทึกการอัปเดต
          if (updateData.isNotEmpty) {
            await _firestore.collection('users').doc(uid).update(updateData);
          }
        } else {
          // ถ้าไม่มีข้อมูลใน Firestore ให้สร้างใหม่
          await syncMissingUsersFromAuth();
        }
      }
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການຊິງຂໍ້ມູນ: $e');
    }
  }
}
