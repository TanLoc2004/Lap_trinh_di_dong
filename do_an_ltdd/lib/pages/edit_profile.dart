import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final dateController = TextEditingController();

  String? avatarBase64;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final user = auth.currentUser;
    if (user == null) return;

    final doc = await firestore.collection('users').doc(user.uid).get();
    final data = doc.data() ?? {};

    setState(() {
      fullNameController.text = data['fullName'] ?? '';
      phoneController.text = data['phone'] ?? '';
      addressController.text = data['address'] ?? '';
      dateController.text = data['date'] ?? '';
      avatarBase64 = data['avatar'];
    });
  }

  Future<void> pickAvatar() async {
    final ImagePicker picker = ImagePicker();
    XFile? img = await picker.pickImage(source: ImageSource.gallery);

    if (img != null) {
      final bytes = await File(img.path).readAsBytes();
      setState(() {
        avatarBase64 = base64Encode(bytes);
      });
    }
  }

  Future<void> saveProfile() async {
    final user = auth.currentUser;
    if (user == null) return;

    await firestore.collection('users').doc(user.uid).update({
      'fullName': fullNameController.text,
      'phone': phoneController.text,
      'address': addressController.text,
      'date': dateController.text,
      'avatar': avatarBase64,
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("✅ Cập nhật thành công!")),
    );
    Navigator.pop(context);
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chỉnh sửa thông tin"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Avatar
            GestureDetector(
              onTap: pickAvatar,
              child: CircleAvatar(
                radius: 60,
                backgroundImage: avatarBase64 != null
                    ? MemoryImage(base64Decode(avatarBase64!))
                    : null,
                backgroundColor: Colors.grey[300],
                child: avatarBase64 == null
                    ? const Icon(Icons.camera_alt, size: 40, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            // Họ tên
            TextField(
              controller: fullNameController,
              decoration: _inputDecoration("Họ và tên", Icons.person),
            ),
            const SizedBox(height: 15),

            // Số điện thoại
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration("Số điện thoại", Icons.phone),
            ),
            const SizedBox(height: 15),

            // Ngày sinh + Picker
            TextField(
              controller: dateController,
              readOnly: true,
              decoration: _inputDecoration("Ngày sinh", Icons.cake).copyWith(
                suffixIcon: const Icon(Icons.calendar_today),
              ),
              onTap: () async {
                FocusScope.of(context).unfocus();
                DateTime? pickedDate = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                );

                if (pickedDate != null) {
                  setState(() {
                    dateController.text =
                        "${pickedDate.day.toString().padLeft(2, '0')}/"
                        "${pickedDate.month.toString().padLeft(2, '0')}/"
                        "${pickedDate.year}";
                  });
                }
              },
            ),
            const SizedBox(height: 15),

            // Địa chỉ
            TextField(
              controller: addressController,
              maxLines: 2,
              decoration: _inputDecoration("Địa chỉ", Icons.home),
            ),
            const SizedBox(height: 30),

            // Nút lưu
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: saveProfile,
                icon: const Icon(Icons.save),
                label: const Text("Lưu thay đổi"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
