// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'dart:async';

// class OtpVerifyPage extends StatefulWidget {
//   const OtpVerifyPage({super.key});

//   @override
//   State<OtpVerifyPage> createState() => _OtpVerifyPageState();
// }

// class _OtpVerifyPageState extends State<OtpVerifyPage> {
//   bool _loading = false;
//   int _resendCounter = 30; // đếm ngược resend
//   Timer? _timer;
//   late String uid;
//   User? user;

//   @override
//   void initState() {
//     super.initState();
//     user = FirebaseAuth.instance.currentUser;
//     _startCountdown();
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     uid = ModalRoute.of(context)!.settings.arguments as String;
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   void _startCountdown() {
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_resendCounter > 0) {
//         setState(() => _resendCounter--);
//       } else {
//         timer.cancel();
//       }
//     });
//   }

//   Future<void> _checkVerify() async {
//     setState(() => _loading = true);

//     await user?.reload();
//     user = FirebaseAuth.instance.currentUser;

//     if (user != null && user!.emailVerified) {
//       await FirebaseFirestore.instance.collection('users').doc(uid).set({
//         'email': user!.email,
//         'role': 'user',
//         'createdAt': FieldValue.serverTimestamp(),
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("✅ Xác minh Email thành công!")),
//       );

//       Navigator.pushReplacementNamed(context, "/home");
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("⚠️ Email chưa xác minh, vui lòng kiểm tra lại!")),
//       );
//     }

//     setState(() => _loading = false);
//   }

//   Future<void> _resendEmail() async {
//     await user?.sendEmailVerification();
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("📩 Đã gửi lại Email xác minh!")),
//     );
//     setState(() => _resendCounter = 30);
//     _startCountdown();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Xác minh Email")),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: _loading
//               ? const CircularProgressIndicator()
//               : Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Icon(Icons.mark_email_unread, size: 60),
//                     const SizedBox(height: 12),
//                     Text(
//                       "Email xác minh đã gửi đến:\n${user?.email}",
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(fontSize: 16),
//                     ),
//                     const SizedBox(height: 20),
//                     ElevatedButton(
//                       onPressed: _checkVerify,
//                       child: const Text("Tôi đã xác minh"),
//                     ),
//                     const SizedBox(height: 12),
//                     _resendCounter > 0
//                         ? Text("Gửi lại sau $_resendCounter giây", style: const TextStyle(color: Colors.grey))
//                         : TextButton(
//                             onPressed: _resendEmail,
//                             child: const Text("Gửi lại Email xác minh"),
//                           ),
//                   ],
//                 ),
//         ),
//       ),
//     );
//   }
// }
