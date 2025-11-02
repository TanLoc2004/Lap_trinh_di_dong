import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PhoneVerificationPage extends StatefulWidget {
  final String phoneNumber;
  final String userId;

  const PhoneVerificationPage({
    super.key,
    required this.phoneNumber,
    required this.userId,
  });

  @override
  State<PhoneVerificationPage> createState() => _PhoneVerificationPageState();
}

class _PhoneVerificationPageState extends State<PhoneVerificationPage> {
  final _otpController = TextEditingController();
  bool _isLoading = false;

  // Mã OTP test bạn đã cấu hình trong Firebase Console
  final String testOTP = '123456';

  Future<void> _verifyOTP() async {
    final otp = _otpController.text.trim();

    // Nếu dùng số phone test
    if (otp != '123456') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP sai, thử lại')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Cập nhật trạng thái xác thực phone thành true
      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .update({'isPhoneVerified': true});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Số điện thoại đã xác thực')),
        );
        Navigator.pop(context); // Quay lại CheckoutPage
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi xác thực: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Xác thực số điện thoại')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Text(
                    'Nhập mã OTP được gửi đến ${widget.phoneNumber}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Mã OTP',
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _verifyOTP,
                    child: const Text('Xác thực'),
                  ),
                ],
              ),
      ),
    );
  }
}
