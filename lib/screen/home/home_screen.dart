import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:petbloom_app/screen/home/search_screen.dart';
// import 'package:petbloom_app/screen/home/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final List<Map<String, String>> animals = const [
    {'name': 'ໝາ', 'image': 'assets/images/dog.png'},
    {'name': 'ແມວ', 'image': 'assets/images/cat.png'},
    {'name': 'ນົກ', 'image': 'assets/images/bird.png'},
    {'name': 'ປາ', 'image': 'assets/images/fish.png'},
    {'name': 'ກະຕ່າຍ', 'image': 'assets/images/rabbit.png'},
    {'name': 'ໜູ', 'image': 'assets/images/hamster.png'},
    {'name': 'ງູ', 'image': 'assets/images/snake.png'},
    {'name': 'ມ້າ', 'image': 'assets/images/horse.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
    // {'name': '', 'image': 'assets/images/.png'},
  ];

  void _onTabTapped(int index) {
    if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const SearchScreen()),
      );
    } else {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  void _signOut() async {
    // แสดง dialog ยืนยันก่อน logout
    bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('ອອກຈາກລະບົບ'),
          content: const Text('ທ່ານຕ້ອງການອອກຈາກລະບົບແທ້ບໍ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('ຍົກເລີກ'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('ອອກຈາກລະບົບ'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true) {
      try {
        await _auth.signOut();
        // ใช้ pushNamedAndRemoveUntil เพื่อล้างประวัติการนำทางทั้งหมด
        Navigator.pushNamedAndRemoveUntil(
          // ignore: use_build_context_synchronously
          context,
          '/login',
          (Route<dynamic> route) => false, // ลบ route ทั้งหมด
        );
      } catch (e) {
        // จัดการข้อผิดพลาดหากมี
        // ignore: use_build_context_synchronously
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('ເກີດຂໍ້ຜິດພາດໃນການອອກຈາກລະບົບ'),
              backgroundColor: Color.fromARGB(255, 250, 250, 250)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA3C04F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text.rich(
          TextSpan(
            text: 'Pet',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
            children: [
              TextSpan(
                text: 'Bloom',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        actions: [
          // Log out button ในมุมขวาบน
          IconButton(
            onPressed: _signOut,
            icon: const Icon(
              Icons.logout,
              color: Colors.white,
            ),
            tooltip: 'ອອກຈາກລະບົບ',
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: animals.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          final animal = animals[index];
          return GestureDetector(
            onTap: () {
              if (kDebugMode) {
                print('DEBUG: Navigating with animal name = ${animal['name']}');
              }
              Navigator.pushNamed(
                context,
                '/animal-detail',
                arguments: animal['name'],
              );
            },
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: Image.asset(animal['image']!, fit: BoxFit.contain),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  animal['name']!,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        selectedItemColor: Colors.white,
        unselectedItemColor: const Color.fromARGB(179, 255, 255, 255),
        backgroundColor: const Color.fromARGB(255, 0, 124, 2),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite), label: 'Favorites'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          // BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
