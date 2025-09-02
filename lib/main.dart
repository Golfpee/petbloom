import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:petbloom_app/screen/Admin/all_article_screen.dart';
import 'package:petbloom_app/screen/home/animal_detail_screen.dart';
// import 'package:petbloom_app/screen/home/profile_screen.dart';
import 'constants/app_colors.dart';
import 'screen/auth/login_screen.dart';
import 'screen/auth/register_screen.dart';
import 'screen/auth/forgot_password_screen.dart';
import 'screen/home/home_screen.dart';
import 'screen/Admin/admin_login_screen.dart';
import 'screen/Admin/admin_dashboard_screen.dart';
import 'package:petbloom_app/screen/Admin/edit_article_screen.dart';
import 'package:petbloom_app/models/article_model.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // เพิ่ม App Check ตรงนี้
  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
  );

  runApp(const PetBloomApp());
}

class PetBloomApp extends StatelessWidget {
  const PetBloomApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PetBloom',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: createMaterialColor(AppColors.primary),
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: const Color.fromARGB(255, 255, 255, 255),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color.fromARGB(255, 0, 0, 0),
          elevation: 0,
        ),
      ),
      home: const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        '/home': (context) => const HomeScreen(),
        '/adminLogin': (context) => const AdminLoginScreen(),
        '/adminDashboard': (context) => const AdminDashboard(),
        '/animal-detail': (context) {
          final animalType =
              ModalRoute.of(context)!.settings.arguments as String;
          return AnimalDetailScreen(animalType: animalType);
        },
        // '/profile': (context) => const ProfileScreen(),
        '/all-articles': (context) => AllArticlesScreen(
              initialCategory:
                  ModalRoute.of(context)?.settings.arguments as String?,
            ),
        '/edit-article': (context) {
          final article = ModalRoute.of(context)!.settings.arguments as Article;
          return EditArticleScreen(article: article);
        },
      },
    );
  }
}

// Helper function to create MaterialColor from Color
MaterialColor createMaterialColor(Color color) {
  List strengths = <double>[.05];
  final swatch = <int, Color>{};
  final int r = color.red, g = color.green, b = color.blue;

  for (int i = 1; i < 10; i++) {
    strengths.add(0.1 * i);
  }

  for (var strength in strengths) {
    final double ds = 0.5 - strength;
    swatch[(strength * 1000).round()] = Color.fromRGBO(
      r + ((ds < 0 ? r : (255 - r)) * ds).round(),
      g + ((ds < 0 ? g : (255 - g)) * ds).round(),
      b + ((ds < 0 ? b : (255 - b)) * ds).round(),
      1,
    );
  }

  return MaterialColor(color.value, swatch);
}
