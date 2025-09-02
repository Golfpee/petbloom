import 'package:flutter/material.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:petbloom_app/constants/app_colors.dart';
import 'package:petbloom_app/constants/app_styles.dart';
import 'package:petbloom_app/widgets/custom_button.dart';
import 'package:petbloom_app/widgets/custom_text_field.dart';
import 'package:petbloom_app/services/auth_service.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';
import 'package:petbloom_app/screen/Admin/admin_login_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLoading = false;
  String _fullPhoneNumber = '';

  @override
  void initState() {
    super.initState();
    // แก้ไข: ใช้ WidgetsBinding เพื่อเรียก async function
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _clearPreviousSession();
    });
  }

  // แก้ไข: เปลี่ยนเป็น Future<void>
  Future<void> _clearPreviousSession() async {
    try {
      await _authService.signOut();
      print('Previous session cleared on login screen');
    } catch (e) {
      print('Error clearing previous session: $e');
    }
  }

  // แก้ไข: เปลี่ยนเป็น Future<void>
  Future<void> _clearAllData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _authService.clearAllUserData();

      // ล้างข้อมูลในฟอร์ม
      _passwordController.clear();
      setState(() {
        _fullPhoneNumber = '';
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ລ້າງຂໍ້ມູນສຳເລັດ'),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('ເກີດຂໍ້ຜິດພາດໃນການລ້າງຂໍ້ມູນ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // แก้ไข: เปลี่ยนเป็น Future<void>
  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // ล้าง session เก่าก่อน login
        await _authService.signOut();
        await Future.delayed(const Duration(milliseconds: 300));

        print('Attempting login with phone: $_fullPhoneNumber');

        await _authService.signInWithPhoneAndPassword(
          _fullPhoneNumber,
          _passwordController.text,
        );

        print('Login successful');

        if (!mounted) return;

        // แสดงข้อความสำเร็จ
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ເຂົ້າສູ່ລະບົບສຳເລັດ!'),
            backgroundColor: AppColors.primary,
            duration: Duration(seconds: 2),
          ),
        );

        // นำทางไปหน้าหลัก และล้าง navigation stack
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home',
          (route) => false,
        );
      } catch (e) {
        print('Login error: $e');

        if (!mounted) return;

        setState(() {
          _isLoading = false;
        });

        // แปลข้อความ error
        String errorMessage = e.toString();
        if (errorMessage.contains('user-not-found')) {
          errorMessage = 'ບໍ່ພົບບັນຊີນີ້ ກະລຸນາກວດສອບໝາຍເລກໂທລະສັບ';
        } else if (errorMessage.contains('wrong-password')) {
          errorMessage = 'ລະຫັດຜ່ານບໍ່ຖືກຕ້ອງ';
        } else if (errorMessage.contains('invalid-email')) {
          errorMessage = 'ຮູບແບບຂໍ້ມູນບໍ່ຖືກຕ້ອງ';
        } else if (errorMessage.contains('user-disabled')) {
          errorMessage = 'ບັນຊີນີ້ຖືກປິດໃຊ້ງານ';
        } else if (errorMessage.contains('network')) {
          errorMessage = 'ບໍ່ສາມາດເຊື່ອມຕໍ່ອິນເຕີເນັດໄດ້ ກະລຸນາລອງໃໝ່';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  // แก้ไข: ฟังก์ชันนี้ไม่ต้อง async เพราะไม่มี await
  void _navigateToAdminLogin() {
    try {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AdminLoginScreen(),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Navigation Error: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          // แก้ไข: ใช้ anonymous function เพื่อเรียก async function
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              onPressed: _isLoading
                  ? null
                  : () => _clearAllData(), // ✅ ใช้ anonymous function
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.refresh,
                      color: AppColors.primary,
                    ),
              tooltip: 'ລ້າງຂໍ້ມູນ',
            ),
          ),
          // ปุ่ม Admin
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ElevatedButton.icon(
              onPressed: _navigateToAdminLogin, // ✅ ใช้ได้เพราะไม่ใช่ async
              icon: const Icon(
                Icons.admin_panel_settings,
                size: 18,
                color: Colors.white,
              ),
              label: const Text(
                'Admin',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 2,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          'assets/images/logo.png',
                          height: 40,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.pets,
                                  size: 40, color: AppColors.primary),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          text: const TextSpan(
                            children: [
                              TextSpan(
                                text: 'Pet',
                                style: TextStyle(
                                  color: AppColors.darkGreen,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextSpan(
                                text: 'Bloom',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                  const Text(
                    'ເຂົ້າສູ່ລະບົບ',
                    style: AppStyles.heading,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // Phone field with country picker
                  IntlPhoneField(
                    decoration: const InputDecoration(
                      labelText: '',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.phone),
                    ),
                    initialCountryCode: 'LA',
                    onChanged: (phone) {
                      setState(() {
                        _fullPhoneNumber = phone.completeNumber;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.number.isEmpty) {
                        return 'ກະລຸນາໃສ່ລະຫັດຜ່ານ';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'ລະຫັດຜ່ານ',
                    controller: _passwordController,
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'ກະລຸນາໃສ່ລະຫັດຜ່ານ';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // แก้ไข: ใช้ anonymous function สำหรับ CustomButton
                  CustomButton(
                    text: 'ເຂົ້າສູ່ລະບົບ',
                    onPressed: _isLoading
                        ? null
                        : () => _handleLogin(), // ✅ ใช้ anonymous function
                    isLoading: _isLoading,
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'ລືມລະຫັດຜ່ານ?',
                        style: AppStyles.linkText,
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  // เพิ่มข้อมูลสถานะ debug
                  if (_fullPhoneNumber.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ຂໍ່ມູນ Debug:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Phone: $_fullPhoneNumber',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            'Email: ${_fullPhoneNumber.replaceAll('+', '')}@petbloom.app',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 40),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "ຍັງບໍ່ມີບັນຊີ? ",
                        style: AppStyles.bodyText,
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'ສະໝັກສະມາຊິກ',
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
