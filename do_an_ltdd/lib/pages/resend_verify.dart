import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ResendVerifyPage extends StatelessWidget {
  final String email;
  const ResendVerifyPage({super.key, required this.email});

  Future<void> _resend() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      await user?.sendEmailVerification();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Xác minh Email")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("📩 Một email xác minh đã gửi đến: \n$email",
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _resend,
              child: const Text("Gửi lại Email xác minh"),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("← Quay lại đăng nhập"),
            )
          ],
        ),
      ),
    );
  }
}
