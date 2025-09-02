// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({Key? key}) : super(key: key);

//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }

// class _ProfileScreenState extends State<ProfileScreen> {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   String name = '';
//   String phone = '';
//   bool isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserProfile();
//   }

//   Future<void> _loadUserProfile() async {
//     final user = _auth.currentUser;
//     if (user != null) {
//       final uid = user.uid;
//       try {
//         DocumentSnapshot snapshot =
//             await _firestore.collection('users').doc(uid).get();
//         if (snapshot.exists) {
//           final data = snapshot.data() as Map<String, dynamic>;
//           setState(() {
//             name = data['name'] ?? '';
//             phone = data['phone'] ?? '';
//             isLoading = false;
//           });
//         } else {
//           setState(() {
//             name = 'ไม่พบข้อมูล';
//             phone = '';
//             isLoading = false;
//           });
//         }
//       } catch (e) {
//         setState(() {
//           name = 'เกิดข้อผิดพลาด';
//           phone = '';
//           isLoading = false;
//         });
//       }
//     }
//   }

//   void _signOut() async {
//     try {
//       await _auth.signOut();
//       // ใช้ pushNamedAndRemoveUntil เพื่อล้างประวัติการนำทางทั้งหมด
//       Navigator.pushNamedAndRemoveUntil(
//         // ignore: use_build_context_synchronously
//         context,
//         '/login',
//         (Route<dynamic> route) => false, // ลบ route ทั้งหมด
//       );
//     } catch (e) {
//       // จัดการข้อผิดพลาดหากมี
//       // ignore: use_build_context_synchronously
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//             content: Text('ເກີດຂໍ້ຜິດພາດໃນການອອກຈາກລະບົບ'),
//             backgroundColor: Color.fromARGB(255, 250, 250, 250)),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('My Information')),
//       body: isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const SizedBox(height: 20),
//                   const Text('ชื่อผู้ใช้',
//                       style:
//                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                   const SizedBox(height: 5),
//                   Text(name, style: const TextStyle(fontSize: 16)),
//                   const SizedBox(height: 20),
//                   const Text('เบอร์โทรศัพท์',
//                       style:
//                           TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                   const SizedBox(height: 5),
//                   Text(phone, style: const TextStyle(fontSize: 16)),
//                   const SizedBox(height: 30),
//                   ElevatedButton.icon(
//                     onPressed: _signOut,
//                     icon: const Icon(Icons.logout),
//                     label: const Text('Log out'),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red,
//                       foregroundColor: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }
