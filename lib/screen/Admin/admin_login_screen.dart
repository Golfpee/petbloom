import 'package:flutter/material.dart';
import 'package:petbloom_app/services/admin_auth_service.dart';
// import 'package:petbloom_app/constants/app_colors.dart';
// import 'package:petbloom_app/constants/app_styles.dart';
import 'package:petbloom_app/widgets/custom_button.dart';
import 'package:petbloom_app/widgets/custom_text_field.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AdminAuthService _authService = AdminAuthService();

  bool _isLoading = false;

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        await _authService.signInAdmin(
          _emailController.text.trim(),
          _passwordController.text,
        );

        // เมื่อเข้าสู่ระบบสำเร็จ นำทางไปหน้า admin dashboard
        // ignore: use_build_context_synchronously
        Navigator.pushReplacementNamed(context, '/adminDashboard');
      } catch (e) {
        setState(() => _isLoading = false);

        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Admin Login')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 40),
              CustomTextField(
                label: 'Admin Email',
                controller: _emailController,
                validator: (val) =>
                    val != null && val.contains('@') ? null : 'Invalid email',
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Password',
                controller: _passwordController,
                obscureText: true,
                validator: (val) => val != null && val.length >= 6
                    ? null
                    : 'Password too short',
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Login as Admin',
                onPressed: _handleLogin,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
