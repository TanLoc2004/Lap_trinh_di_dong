import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../cart_selection_provider.dart';
import '../models/cart.dart';
import '../models/phone.dart';
import 'check_out.dart'; 

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("Vui lòng đăng nhập để xem giỏ hàng")),
      );
    }

    final cartRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cart');

    return Scaffold(
      appBar: AppBar(title: const Text("🛒 Giỏ hàng")),
      body: StreamBuilder<QuerySnapshot>(
        stream: cartRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("🛍 Giỏ hàng trống"));
          }

          final cartItems = snapshot.data!.docs;
          final cartProvider =
              Provider.of<CartSelectionProvider>(context, listen: true);

          return Column(
            children: [
              // Danh sách sản phẩm
              Expanded(
                child: ListView.builder(
                  itemCount: cartItems.length,
                  itemBuilder: (context, index) {
                    final item = cartItems[index];
                    final data = item.data() as Map<String, dynamic>;
                    final productId = data['productId']; // ✅ ID sản phẩm thật trong products
                    final isSelected = cartProvider.isSelected(productId);


                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      child: ListTile(
                        leading: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: isSelected,
                              onChanged: (value) {
                                Phone phone = Phone.fromMap(data, productId);

                                final cartItem = CartItem(
                                  phone: phone,
                                  quantity: data['quantity'] ?? 1,
                                );

                                cartProvider.toggleSelection(cartItem);
                              },

                            ),
                            data['imageUrl'] != null
                                ? (data['imageUrl'].toString().startsWith('http')
                                    ? Image.network(
                                        data['imageUrl'],
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.asset(
                                        data['imageUrl'],
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                      ))
                                : const Icon(Icons.image, size: 40),
                          ],
                        ),
                        title: Text(data['name'] ?? 'Sản phẩm'),
                        subtitle: Text(
                            "Giá: ${(data['price'] ?? 0).toString()} VNĐ"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () async {
                                int current = data['quantity'] ?? 1;
                                if (current > 1) {
                                  await item.reference
                                      .update({'quantity': current - 1});
                                  if (isSelected) {
                                    cartProvider.updateQuantity(productId, current - 1);
                                  }
                                } else {
                                  await item.reference.delete();
                                  cartProvider.removeItem(productId);
                                }
                              },
                            ),
                            Text('${data['quantity']}'),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () async {
                                int current = data['quantity'] ?? 1;
                                await item.reference
                                    .update({'quantity': current + 1});
                                if (isSelected) {
                                  cartProvider.updateQuantity(productId, current + 1);
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () async {
                                await item.reference.delete();
                                cartProvider.removeItem(productId);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Tổng tiền
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey.shade200,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Tổng cộng:",
                        style: TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    Text(
                      cartProvider.total.toStringAsFixed(0) + " VNĐ",
                      style: const TextStyle(
                          color: Colors.redAccent, fontSize: 18),
                    ),
                  ],
                ),
              ),

              // Nút thanh toán
              Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: cartProvider.selectedItems.isEmpty
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const CheckoutPage(),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.deepPurple,
                    disabledBackgroundColor: Colors.grey,
                  ),
                  child: const Text("Thanh toán",
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
