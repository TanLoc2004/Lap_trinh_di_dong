import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../cart_selection_provider.dart';
import '../checkout_service.dart';
import 'payment_qr.dart';
import 'phone_verification.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  String _paymentMethod = 'Tiền mặt';
  bool _isPhoneVerified = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  Future<void> _loadUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final data = userDoc.data()!;
        _nameController.text = data['fullName'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        _addressController.text = data['address'] ?? '';
        _isPhoneVerified = data['isPhoneVerified'] ?? false;
      }
    }
    setState(() => _isLoading = false);
  }


  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartSelectionProvider>(context);
    final selectedItems = cartProvider.selectedItems.values.toList();

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Thông tin người nhận
            Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text('Tên: ${_nameController.text}'),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Số điện thoại: ${_phoneController.text} ${_isPhoneVerified ? "(Đã xác thực)" : "(Chưa xác thực)"}'),
                    Text('Địa chỉ: ${_addressController.text}'),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () async {
                    // Mở trang chỉnh sửa
                    // await Navigator.push(
                    //   context,
                    //   MaterialPageRoute(builder: (_) => const ()),
                    // );
                    // Tải lại thông tin sau khi chỉnh sửa
                    _loadUserInfo();
                  },
                ),
              ),
            ),


            const SizedBox(height: 16),

            // Danh sách sản phẩm
            Expanded(
              child: ListView.builder(
                itemCount: selectedItems.length,
                itemBuilder: (context, index) {
                  final item = selectedItems[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      leading: item.imageUrl.isNotEmpty
                          ? (item.imageUrl.startsWith('http')
                              ? Image.network(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover)
                              : Image.asset(item.imageUrl, width: 50, height: 50, fit: BoxFit.cover))
                          : const Icon(Icons.image, size: 50),
                      title: Text(item.name),
                      subtitle: Text('Số lượng: ${item.quantity}'),
                      trailing: Text('${(item.price * item.quantity).toStringAsFixed(0)} VNĐ'),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Chọn phương thức thanh toán
            DropdownButtonFormField<String>(
              value: _paymentMethod,
              items: const [
                DropdownMenuItem(value: 'Tiền mặt', child: Text('Tiền mặt')),
                DropdownMenuItem(value: 'Chuyển khoản', child: Text('Chuyển khoản')),
                DropdownMenuItem(value: 'Ví Momo', child: Text('Ví Momo')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _paymentMethod = value);
              },
              decoration: const InputDecoration(
                labelText: 'Phương thức thanh toán',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            // Tổng tiền
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tổng cộng:',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text('${cartProvider.total.toStringAsFixed(0)} VNĐ',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent)),
              ],
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: selectedItems.isEmpty ||
              _nameController.text.trim().isEmpty ||
              _phoneController.text.trim().isEmpty ||
              _addressController.text.trim().isEmpty
          ? null
          : () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) return;

              // Kiểm tra xác thực SĐT
              if (!_isPhoneVerified) {
                final action = await showDialog<String>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Số điện thoại chưa xác thực'),
                    content: const Text('Bạn cần xác thực số điện thoại trước khi thanh toán.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, 'cancel'),
                        child: const Text('Hủy'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, 'verify'),
                        child: const Text('Xác thực'),
                      ),
                    ],
                  ),
                );

                if (action == 'verify') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PhoneVerificationPage(
                        phoneNumber: _phoneController.text.trim(),
                        userId: user.uid,
                      ),
                    ),
                  );
                }
                return;
              }

              // ✅ Đã xác thực → xử lý thanh toán
              try {
                final checkoutService = CheckoutService();

                final orderId = await checkoutService.createOrder(
                  userId: user.uid,
                  items: selectedItems,
                  receiverName: _nameController.text.trim(),
                  phone: _phoneController.text.trim(),
                  address: _addressController.text.trim(),
                  paymentMethod: _paymentMethod,
                  totalPrice: cartProvider.total,
                );
                if (_paymentMethod == 'Chuyển khoản') {
            // 👉 Chuyển sang trang QR (auto-check xác nhận sau)
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentQRPage(
                      orderId: orderId,                   // ID đơn hàng vừa tạo
                      userId: user.uid,                   // ID user hiện tại
                      items: selectedItems,               // Danh sách sản phẩm đã chọn
                      totalAmount: cartProvider.total,    // Tổng tiền đơn hàng
                    ),
                  ),
                );
              } else {
                // ✅ Thanh toán tiền mặt / ví → Trừ tồn kho n
                await checkoutService.updateStockAfterCheckout(selectedItems);
                await checkoutService.removeCartItems(user.uid, selectedItems);

                // ✅ Xóa luôn trong Provider
                cartProvider.clearSelection();
                if (!mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Đặt hàng thành công!')),
                );
              }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Lỗi thanh toán: $e')),
                );
              }
            },

              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.deepPurple,
                disabledBackgroundColor: Colors.grey,
              ),
              child: const Text('Thanh toán ngay', style: TextStyle(fontSize: 16)),
            )



          ],
        ),
      ),
    );
  }
}
