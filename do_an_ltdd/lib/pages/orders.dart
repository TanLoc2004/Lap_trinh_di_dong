import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Bạn cần đăng nhập")),
      );
    }

    final ordersRef = FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: user.uid);

    return Scaffold(
      appBar: AppBar(title: const Text("Đơn hàng của tôi")),
      body: StreamBuilder<QuerySnapshot>(
        stream: ordersRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Bạn chưa có đơn hàng nào"));
          }

          // Lấy dữ liệu và sắp xếp theo createdAt nếu có, tránh lỗi null
          final orders = snapshot.data!.docs.toList();
          orders.sort((a, b) {
            final aTime = (a['createdAt'] as Timestamp?)?.toDate() ?? DateTime(1970);
            final bTime = (b['createdAt'] as Timestamp?)?.toDate() ?? DateTime(1970);
            return bTime.compareTo(aTime); // mới nhất lên trên
          });

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final items = order['items'] as List<dynamic>? ?? [];
              final status = order['paymentStatus'] ?? 'pending';
              final totalPrice = order['totalPrice'] ?? 0;
              final createdAt = (order['createdAt'] as Timestamp?)?.toDate();

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                child: ExpansionTile(
                  title: Text("Đơn hàng #${order['orderId']}"),
                  subtitle: Text(
                    "Trạng thái: $status\nTổng: ${totalPrice.toStringAsFixed(0)} VNĐ",
                  ),
                  children: [
                    ...items.map((item) {
                      return ListTile(
                        leading: (item['imageUrl'] != null && item['imageUrl'].toString().isNotEmpty)
                            ? Image.network(item['imageUrl'], width: 50, height: 50, fit: BoxFit.cover)
                            : const Icon(Icons.image, size: 50),
                        title: Text(item['name'] ?? "Không tên"),
                        subtitle: Text("Số lượng: ${item['quantity'] ?? 0}"),
                        trailing: Text("${((item['price'] ?? 0) * (item['quantity'] ?? 0)).toStringAsFixed(0)} VNĐ"),
                      );
                    }).toList(),
                    if (createdAt != null)
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text("Ngày đặt: ${createdAt.toLocal()}"),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
