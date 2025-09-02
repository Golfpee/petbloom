import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _fullPhoneNumber = '';
  bool _isLoading = false;
  bool _acceptTerms = false;

  @override
  void initState() {
    super.initState();
    // แก้ไข: ไม่ควรใช้ async ใน initState โดยตรง
    // ให้เรียกฟังก์ชัน async ผ่าน WidgetsBinding.instance.addPostFrameCallback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _signOutExistingUser();
    });
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // แก้ไข: เปลี่ยนเป็น Future<void> และใช้ async/await อย่างถูกต้อง
  Future<void> _signOutExistingUser() async {
    try {
      if (FirebaseAuth.instance.currentUser != null) {
        await FirebaseAuth.instance.signOut();
        print('Existing user signed out successfully');
      }
    } catch (e) {
      print('Error signing out existing user: $e');
    }
  }

  // แก้ไข: เปลี่ยนเป็น Future<void> และใช้ async/await อย่างถูกต้อง
  Future<void> _clearUserSession() async {
    try {
      // Sign out ผู้ใช้ปัจจุบัน (ถ้ามี)
      if (FirebaseAuth.instance.currentUser != null) {
        await FirebaseAuth.instance.signOut();
      }

      // รอสักครู่เพื่อให้แน่ใจว่า sign out เสร็จสิ้น
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session cleared successfully'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      print('Error clearing user session: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error clearing session: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // แก้ไข: เปลี่ยนเป็น Future<void> และใช้ async/await อย่างถูกต้อง
  Future<void> _handleRegister() async {
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept the terms and conditions'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // ล้างข้อมูล session เก่าก่อนสร้างบัญชีใหม่
        await _clearUserSession();

        final phone = _fullPhoneNumber;
        final password = _passwordController.text.trim();
        final fakeEmail = '${phone.replaceAll('+', '')}@petbloom.app';

        // สร้างบัญชีใหม่
        UserCredential userCredential =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: fakeEmail,
          password: password,
        );

        // ยืนยันว่าบัญชีใหม่ถูกสร้างสำเร็จ
        print('New user created: ${userCredential.user?.uid}');

        // Sign out ทันทีหลังจากสร้างบัญชี
        await FirebaseAuth.instance.signOut();

        // รอให้ sign out เสร็จสิ้น
        await Future.delayed(const Duration(milliseconds: 500));

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Registration successful! Please log in with your new account.'),
            backgroundColor: AppColors.primary,
          ),
        );

        // กลับไปหน้า login และล้าง navigation stack
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (route) => false,
        );
      } on FirebaseAuthException catch (e) {
        String errorMessage = 'Registration failed';

        // แปลข้อความ error เป็นภาษาไทย
        switch (e.code) {
          case 'email-already-in-use':
            errorMessage = 'ໝາຍເລກໂທລະສັບນີ້ຖືກໃຊ້ງານແລ້ວ';
            break;
          case 'weak-password':
            errorMessage = 'ລະຫັດຜ່ານບໍ່ປອດໄພ';
            break;
          case 'invalid-email':
            errorMessage = 'ຮູບແບບຂໍ້ມູນບໍ່ຖືກຕ້ອງ';
            break;
          default:
            errorMessage = e.message ?? 'ການສະໝັກສະມາຊິກລົ້ມເຫຼວ';
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('ເກີດຂໍ້ຜິດພາດ: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        // แก้ไข: ใช้ callback ที่ return Future<void>
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _clearUserSession(),
            tooltip: 'Clear Session',
          ),
        ],
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          height: 30,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.pets,
                            size: 30,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'Pet',
                                style: TextStyle(
                                  color: AppColors.darkGreen,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text: 'Bloom',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'ສ້າງບັນຊີໃໝ່',
                    style: AppStyles.heading,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  IntlPhoneField(
                    decoration: const InputDecoration(
                      labelText: '',
                      border: OutlineInputBorder(),
                    ),
                    initialCountryCode: 'LA',
                    onChanged: (phone) {
                      setState(() {
                        _fullPhoneNumber = phone.completeNumber;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.number.isEmpty) {
                        return 'ກະລຸນາໃສ່ໝາຍເລກໂທລະສັບ';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'ລະຫັດຜ່ານ',
                    controller: _passwordController,
                    obscureText: true,
                    validator: Validators.validatePassword,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'ຢືນຢັນລະຫັດຜ່ານ',
                    controller: _confirmPasswordController,
                    obscureText: true,
                    validator: (value) {
                      if (value != _passwordController.text) {
                        return 'ລະຫັດຜ່ານບໍ່ຕົງກັນ';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Checkbox(
                        value: _acceptTerms,
                        onChanged: (value) {
                          setState(() {
                            _acceptTerms = value ?? false;
                          });
                        },
                        activeColor: AppColors.primary,
                      ),
                      const Expanded(
                        child: Text(
                          'ຍອມຮັບຂໍ້ກຳນົດ ແລະ ເງື່ອນໄຂ',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    text: 'ສ້າງບັນຊີ',
                    onPressed: _handleRegister,
                    isLoading: _isLoading,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "ມີບັນຊີແລ້ວ? ",
                        style: AppStyles.bodyText,
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'ເຂົ້າສູ່ລະບົບ',
                          style: TextStyle(
                            color: AppColors.textLink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
