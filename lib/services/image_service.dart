import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'firebase_service.dart';

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  /// ขออนุญาตเข้าถึงแกลลอรี่และกล้อง
  static Future<bool> requestPermissions() async {
    Map<Permission, PermissionStatus> permissions = await [
      Permission.camera,
      Permission.photos,
      Permission.storage,
    ].request();

    return permissions[Permission.photos]!.isGranted ||
        permissions[Permission.storage]!.isGranted ||
        permissions[Permission.camera]!.isGranted;
  }

  /// เลือกรูปภาพจากแกลลอรี่
  static Future<File?> pickImageFromGallery() async {
    try {
      bool hasPermission = await requestPermissions();
      if (!hasPermission) {
        throw Exception('ບໍ່ໄດ້ຮັບອະນຸຍາດເຂົ້າເຖິງຮູບພາບ');
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການເລືອກຮູບພາບ: $e');
    }
  }

  /// ถ่ายรูปจากกล้อง
  static Future<File?> pickImageFromCamera() async {
    try {
      bool hasPermission = await requestPermissions();
      if (!hasPermission) {
        throw Exception('ບໍ່ໄດ້ຮັບອະນຸຍາດເຂົ້າເຖິງກ້ອງຖ່າຍຮູບ');
      }

      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('ເກີດຂໍ້ຜິດພາດໃນການຖ່າຍຮູບ: $e');
    }
  }

  /// อัปโหลดรูปภาพไปยัง Firebase Storage ✅ เพิ่มการจัดการ error
  static Future<String> uploadImage(File imageFile, String userId) async {
    try {
      // ✅ ตรวจสอบว่า user ยัง login อยู่หรือไม่
      final currentUser = FirebaseService.currentUser;
      if (currentUser == null) {
        throw Exception('ກະລຸນາ login ກ່ອນອັບໂຫລດຮູບພາບ');
      }

      // ✅ ตรวจสอบว่าไฟล์มีอยู่จริง
      if (!await imageFile.exists()) {
        throw Exception('ໄຟລ໌ຮູບພາບບໍ່ມີຢູ່');
      }

      // ✅ สร้างชื่อไฟล์ที่ไม่ซ้ำ - ใช้ currentUser.uid แทน userId
      String fileName =
          'articles/${currentUser.uid}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      print('🔄 กำลังอัปโหลดไฟล์: $fileName'); // Debug log

      // ✅ ใช้ FirebaseService.uploadImage
      final imageUrl = await FirebaseService.uploadImage(imageFile, fileName);

      print('✅ อัปโหลดสำเร็จ: $imageUrl'); // Debug log
      return imageUrl;
    } catch (e) {
      print('❌ Error uploading image: $e'); // Debug log

      // ✅ จัดการ error messages ที่เฉพาะเจาะจงขึ้น
      if (e.toString().contains('unauthorized')) {
        throw Exception('ບໍ່ມີສິດອັບໂຫລດຮູບພາບ กະລຸນາຕິດຕໍ່ admin');
      } else if (e.toString().contains('network')) {
        throw Exception('ບັນຫາເຄືອຂ່າຍ ກະລຸນາລອງໃໝ່');
      } else if (e.toString().contains('storage')) {
        throw Exception('ບັນຫາ Firebase Storage ກະລຸນາລອງໃໝ່ໃນພາຍຫຼັງ');
      } else {
        throw Exception('ເກີດຂໍ້ຜິດພາດໃນການອັບໂຫລດຮູບພາບ: $e');
      }
    }
  }

  /// ลบรูปภาพจาก Firebase Storage
  static Future<void> deleteImage(String imageUrl) async {
    try {
      await FirebaseService.deleteImage(imageUrl);
    } catch (e) {
      print('ບໍ່ສາມາດລົບຮູບພາບໄດ້: $e');
    }
  }

  /// ตรวจสอบขนาดไฟล์
  static Future<bool> isFileSizeValid(File imageFile,
      {int maxSizeMB = 10}) async {
    try {
      final bytes = await imageFile.length();
      final sizeMB = bytes / (1024 * 1024);
      return sizeMB <= maxSizeMB;
    } catch (e) {
      return false;
    }
  }

  /// แสดงขนาดไฟล์
  static String getFileSizeString(File file) {
    final bytes = file.lengthSync();
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
