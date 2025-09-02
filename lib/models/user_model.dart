// models/user_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String phoneNumber;
  final String role; // 'user' หรือ 'admin'
  final String name;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool isActive;
  final String? profileImageUrl;
  final String? email; // ✅ เพิ่ม email field เพื่อความยืดหยุน

  AppUser({
    required this.uid,
    required this.phoneNumber,
    required this.role,
    required this.name,
    required this.createdAt,
    this.lastLoginAt,
    this.isActive = true,
    this.profileImageUrl,
    this.email,
  });

  // ✅ ฟังก์ชันจัดรูปแบบเบอร์โทร
  static String _formatPhoneNumber(String input) {
    // ถ้าเป็นรูปแบบ email ให้แปลงกลับเป็นเบอร์โทร
    if (input.contains('@petbloom.app')) {
      String phone = input.split('@')[0];
      // เพิ่ม + ข้างหน้าถ้ายังไม่มี
      if (!phone.startsWith('+')) {
        phone = '+$phone';
      }
      return phone;
    }

    // ถ้าเป็นเบอร์โทรปกติแล้ว
    if (!input.startsWith('+') && input.length > 8) {
      return '+$input';
    }

    return input;
  }

  // ✅ สร้าง AppUser จาก Firestore Document
  factory AppUser.fromFirestore(String uid, Map<String, dynamic> data) {
    // ดึงเบอร์โทรจากหลายแหล่ง
    String phoneNumber = '';

    // ลองดึงจาก phoneNumber field ก่อน
    if (data['phoneNumber'] != null &&
        data['phoneNumber'].toString().isNotEmpty) {
      phoneNumber = _formatPhoneNumber(data['phoneNumber'].toString());
    }
    // ถ้าไม่มี ลองดึงจาก email
    else if (data['email'] != null &&
        data['email'].toString().contains('@petbloom.app')) {
      phoneNumber = _formatPhoneNumber(data['email'].toString());
    }
    // ถ้ายังไม่มี ใช้ค่าเริ่มต้น
    else {
      phoneNumber = data['phoneNumber']?.toString() ?? 'ບໍ່ລະບຸເບີໂທ';
    }

    return AppUser(
      uid: uid,
      phoneNumber: phoneNumber,
      role: data['role'] ?? 'user',
      name: data['name'] ?? 'ບໍ່ລະບຸຊື່',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate(),
      isActive: data['isActive'] ?? true,
      profileImageUrl: data['profileImageUrl'],
      email: data['email'],
    );
  }

  // ✅ แปลง AppUser เป็น Map สำหรับบันทึกใน Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'phoneNumber': phoneNumber,
      'role': role,
      'name': name,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt':
          lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
      'isActive': isActive,
      'profileImageUrl': profileImageUrl,
      if (email != null) 'email': email,
    };
  }

  // ✅ สำหรับการแสดงใน UI (เพื่อความเข้ากันได้กับโค้ดเดิม)
  String get displayName => name;

  // ✅ แสดงเบอร์โทรที่จัดรูปแบบแล้ว
  String get displayPhoneNumber => _formatPhoneNumber(phoneNumber);

  // ✅ เพื่อความเข้ากันได้กับโค้ดเดิมที่ใช้ email
  String get email_display => displayPhoneNumber;

  String? get photoURL => profileImageUrl;

  // ✅ ฟังก์ชันตรวจสอบรูปแบบเบอร์โทร
  bool get isValidPhoneNumber {
    final phoneRegex = RegExp(r'^\+\d{10,15}$');
    return phoneRegex.hasMatch(phoneNumber);
  }

  // ✅ ดึงเบอร์โทรในรูปแบบที่ใช้สำหรับสร้าง email
  String get phoneForEmail {
    return phoneNumber.replaceAll('+', '');
  }

  // ✅ ดึงเบอร์โทรในรูปแบบที่แสดงให้ผู้ใช้เห็น (เช่น xxx-xxx-xxxx)
  String get formattedPhoneDisplay {
    String cleanPhone =
        phoneNumber.replaceAll('+', '').replaceAll('-', '').replaceAll(' ', '');

    if (cleanPhone.startsWith('856') && cleanPhone.length >= 11) {
      // รูปแบบเบอร์ลาว: +856 20 xxxx xxxx
      return '+856 ${cleanPhone.substring(3, 5)} ${cleanPhone.substring(5, 9)} ${cleanPhone.substring(9)}';
    } else if (cleanPhone.length >= 10) {
      // รูปแบบทั่วไป
      return '+${cleanPhone.substring(0, 3)} ${cleanPhone.substring(3, 6)} ${cleanPhone.substring(6)}';
    }

    return phoneNumber; // คืนค่าเดิมถ้าจัดรูปแบบไม่ได้
  }

  // ✅ Format วันที่สำหรับแสดงผลเป็นภาษาลาว
  String get formattedCreatedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays == 0) {
      return 'ມື້ນີ້';
    } else if (difference.inDays == 1) {
      return 'ມື້ວານ';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ມື້ກ່ອນ';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} ອາທິດກ່ອນ';
    } else if (difference.inDays < 365) {
      return '${(difference.inDays / 30).floor()} ເດືອນກ່ອນ';
    } else {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    }
  }

  // ✅ Format เวลาเข้าใช้ล่าสุด
  String get formattedLastLogin {
    if (lastLoginAt == null) return 'ບໍ່ເຄີຍເຂົ້າໃຊ້';

    final now = DateTime.now();
    final difference = now.difference(lastLoginAt!);

    if (difference.inMinutes < 1) {
      return 'ຫາກໍ່';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} ນາທີກ່ອນ';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} ຊົ່ວໂມງກ່ອນ';
    } else if (difference.inDays == 1) {
      return 'ມື້ວານ';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ມື້ກ່ອນ';
    } else {
      return '${lastLoginAt!.day}/${lastLoginAt!.month}/${lastLoginAt!.year}';
    }
  }

  // ✅ สถานะการใช้งานเป็นข้อความ
  String get statusText {
    return isActive ? 'ໃຊ້ງານຢູ່' : 'ບໍ່ໃຊ້ງານ';
  }

  // ✅ สี indicator ตามสถานะ
  String get roleDisplayText {
    switch (role) {
      case 'admin':
        return 'ຜູ້ດູແລລະບົບ';
      case 'user':
        return 'ຜູ້ໃຊ້ທົ່ວໄປ';
      default:
        return role;
    }
  }

  // ✅ ตรวจสอบว่าเป็น Admin หรือไม่
  bool get isAdmin => role == 'admin';

  // ✅ ตรวจสอบว่าเป็นผู้ใช้ปกติหรือไม่
  bool get isRegularUser => role == 'user';

  // ✅ ดึงข้อมูลสถานะออนไลน์ (ถ้ามีการอัปเดต lastLoginAt ภายใน 5 นาทีที่ผ่านมา)
  bool get isOnline {
    if (lastLoginAt == null) return false;
    final now = DateTime.now();
    final difference = now.difference(lastLoginAt!);
    return difference.inMinutes <=
        5; // ถือว่าออนไลน์ถ้าเข้าใช้ภายใน 5 นาทีที่ผ่านมา
  }

  // ✅ สร้าง copy ของ object พร้อมแก้ไขค่าบางอย่าง
  AppUser copyWith({
    String? uid,
    String? phoneNumber,
    String? role,
    String? name,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? isActive,
    String? profileImageUrl,
    String? email,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      isActive: isActive ?? this.isActive,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      email: email ?? this.email,
    );
  }

  @override
  String toString() {
    return 'AppUser(uid: $uid, name: $name, phoneNumber: $phoneNumber, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppUser && other.uid == uid;
  }

  @override
  int get hashCode => uid.hashCode;

  // ✅ ฟังก์ชันสำหรับ debug
  Map<String, dynamic> toDebugMap() {
    return {
      'uid': uid,
      'name': name,
      'phoneNumber': phoneNumber,
      'formattedPhoneDisplay': formattedPhoneDisplay,
      'role': role,
      'roleDisplayText': roleDisplayText,
      'isActive': isActive,
      'statusText': statusText,
      'isOnline': isOnline,
      'formattedCreatedDate': formattedCreatedDate,
      'formattedLastLogin': formattedLastLogin,
    };
  }
}
