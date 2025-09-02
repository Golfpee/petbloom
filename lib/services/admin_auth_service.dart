import 'package:firebase_auth/firebase_auth.dart';

class AdminAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ตรวจสอบสิทธิ์ admin ผ่าน email (หรือจะเพิ่ม logic เฉพาะ admin ได้ภายหลัง)
  Future<void> signInAdmin(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw Exception('ບໍ່ພົບຜູ້ໃຊ້');
      }

      // ✅ คุณสามารถใส่เงื่อนไขเพิ่มเติม เช่น ตรวจสอบว่า email อยู่ในรายชื่อ admin
      // if (!['admin@example.com'].contains(user.email)) {
      //   throw Exception('ไม่ใช่ผู้ดูแลระบบ');
      // }
    } on FirebaseAuthException catch (e) {
      throw Exception(e.message ?? 'ເກີດຂໍ້ຜິດພາດໃນການເຂົ້າສູ່ລະບົບ');
    }
  }

  // ออกจากระบบ
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
