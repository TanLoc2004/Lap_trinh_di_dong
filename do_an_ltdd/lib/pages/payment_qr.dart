import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../checkout_service.dart';
import '../models/cart.dart';
import 'orders.dart';

class PaymentQRPage extends StatefulWidget {
  final String orderId;
  final String userId;
  final List<CartItem> items;
  final double totalAmount;

  const PaymentQRPage({
    super.key,
    required this.orderId,
    required this.userId,
    required this.items,
    required this.totalAmount,
  });

  @override
  State<PaymentQRPage> createState() => _PaymentQRPageState();
}

class _PaymentQRPageState extends State<PaymentQRPage> {
  Timer? paymentCheckTimer;

  @override
  void initState() {
    super.initState();
    autoCheckPaymentStatus();
  }

  @override
  void dispose() {
    paymentCheckTimer?.cancel();
    super.dispose();
  }

  void autoCheckPaymentStatus() {
    paymentCheckTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      final snapshot = await FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .get();

      if (snapshot.exists) {
        final status = snapshot['paymentStatus'] ?? 'pending';
        if (status == 'paid') {
          timer.cancel();

          // Xóa sản phẩm khỏi giỏ hàng
          final checkoutService = CheckoutService();
          await checkoutService.removeCartItems(widget.userId, widget.items);

          if (!mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const OrdersPage()),
            (route) => false,
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const bankCode = "970422"; // Ví dụ MB BANK
    const accountNumber = "0862682611";
    const accountName = "VO NGUYEN TAN LOC";

    final String qrUrl =
        "https://img.vietqr.io/image/$bankCode-$accountNumber-print.png"
        "?amount=${widget.totalAmount.toStringAsFixed(0)}"
        "&addInfo=ORDER_${widget.orderId}"
        "&accountName=$accountName";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Quét QR chuyển khoản"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Vui lòng quét mã VietQR để thanh toán",
              style: TextStyle(fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),

            // QR VietQR thật
            Image.network(qrUrl, width: 250, height: 250),

            const SizedBox(height: 20),
            Text(
              "Mã đơn hàng: ${widget.orderId}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              "Sau khi chuyển khoản, hệ thống sẽ tự động xác nhận.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // DEMO: đánh dấu đã thanh toán
            ElevatedButton(
              onPressed: () async {
                final checkoutService = CheckoutService();

                // Cập nhật trạng thái thanh toán
                await checkoutService.updateOrderStatus(widget.orderId, 'paid');

                // Xóa sản phẩm khỏi giỏ hàng
                await checkoutService.removeCartItems(widget.userId, widget.items);

                if (!mounted) return;

                // Chuyển về trang đơn hàng
                await FirebaseFirestore.instance
                  .collection('orders')
                  .doc(widget.orderId)
                  .update({'status': 'paid'});

              // Tìm MainPage state
              if (!mounted) return;
                Navigator.popUntil(context, (route) => route.isFirst);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Thanh toán thành công, giỏ hàng đã được cập nhật!')),
              );
              
              },
              child: const Text("✅ Đánh dấu đã thanh toán "),
            )
          ],
        ),
      ),
    );
  }
}
