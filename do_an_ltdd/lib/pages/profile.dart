import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'edit_profile.dart';
import 'login.dart';
import 'dart:convert';


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text('Thông tin tài khoản', style: TextStyle(color: Colors.white)),
        centerTitle: true,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, authSnap) {
          final user = authSnap.data;

          if (authSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (user == null) {
            return const Center(
              child: Text('Chưa đăng nhập', style: TextStyle(fontSize: 18)),
            );
          }

          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance.collection('users').doc(user.uid).get(),
            builder: (context, docSnap) {
              if (docSnap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final userData =
                  docSnap.data?.data() as Map<String, dynamic>? ?? {};

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // Avatar + Name + Email
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12.withOpacity(0.05),
                            blurRadius: 10,
                            spreadRadius: 4,
                          )
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 45,
                            backgroundColor: Colors.blue[200],
                            backgroundImage: (userData['avatar'] != null && userData['avatar'] != "")
                                ? MemoryImage(
                                    base64Decode(
                                      userData['avatar'].split(',').last, // xử lý cả base64 có prefix
                                    ),
                                  )
                                : (user.photoURL != null
                                    ? NetworkImage(user.photoURL!)
                                    : null),
                            child: (userData['avatar'] == null || userData['avatar'] == "") &&
                                    user.photoURL == null
                                ? const Icon(Icons.person, size: 45, color: Colors.white)
                                : null,
                          ),

                          const SizedBox(height: 12),
                          Text(
                            userData['fullName'] ??
                                user.displayName ??
                                "Tên người dùng",
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email ?? '',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Info
                    if ((userData['role'] ?? 'user').toLowerCase() == 'admin')
                        buildInfoCard(
                          "Vai trò",
                          "Admin", // Viết hoa chữ A
                          Icons.verified_user,
                        ),

                    buildInfoCard(
                      "Số điện thoại",
                      userData['phone'] ?? 'Chưa cập nhật',
                      Icons.phone,
                    ),
                    buildInfoCard(
                      "Ngày sinh",
                      userData['date'] ?? 'Chưa cập nhật',
                      Icons.cake,
                    ),
                    buildInfoCard(
                      "Địa chỉ",
                      userData['address'] ?? 'Chưa cập nhật',
                      Icons.home_filled,
                    ),

                    const SizedBox(height: 30),

                    // Edit button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context)
                          .push(MaterialPageRoute(builder: (_) => const EditProfilePage()))
                          .then((_) => setState(() {}));
                        },
                        icon: const Icon(Icons.edit),
                        label: const Text("Chỉnh sửa thông tin"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Logout
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          await FirebaseAuth.instance.signOut();
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(builder: (_) => const LoginPage()),
                          );
                        },
                        icon: const Icon(Icons.logout),
                        label: const Text("Đăng xuất"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // 🔹 Widget hiển thị từng dòng thông tin
  Widget buildInfoCard(String title, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: Colors.grey[50],
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueAccent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              "$title: $value",
              style: const TextStyle(fontSize: 16),
            ),
          )
        ],
      ),
    );
  }
}
