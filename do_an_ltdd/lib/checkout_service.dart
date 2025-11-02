import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart.dart';

class CheckoutService {
  final _firestore = FirebaseFirestore.instance;

  Future<void> updateStockAfterCheckout(List<CartItem> items) async {
    final batch = _firestore.batch();

    for (var item in items) {
      final phoneId = item.phone.id;     // ✅ Lấy ID đúng
      final qty = item.quantity;         // ✅ Lấy đúng quantity

      final productRef = _firestore.collection('products').doc(phoneId);
      final productSnapshot = await productRef.get();

      if (!productSnapshot.exists) {
        throw Exception("Sản phẩm ${item.phone.name} không tồn tại nữa!");
      }

      final currentStock = productSnapshot.data()?['stock'] ?? 0;

      if (currentStock < qty) {
        throw Exception("Sản phẩm ${item.phone.name} không đủ số lượng tồn!");
      }

      batch.update(productRef, {
        'stock': currentStock - qty,
      });
    }

    await batch.commit();
  }



  /// ✅ Lưu đơn hàng vào Firestore
  Future<String> createOrder({
    required String userId,
    required List<CartItem> items,
    required String receiverName,
    required String phone,
    required String address,
    required double totalPrice,
    required String paymentMethod,
    String paymentStatus = "pending",
  }) async {
    final orderRef = _firestore.collection('orders').doc();

    await orderRef.set({
      'orderId': orderRef.id,
      'userId': userId,
      'items': items.map((e) => {
            'phoneId': e.phone.id,
            'name': e.phone.name,
            'imageUrl': e.phone.imageUrl,
            'price': e.phone.price,
            'quantity': e.quantity
          }).toList(),
      'receiverName': receiverName,
      'phone': phone,
      'address': address,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'totalPrice': totalPrice,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return orderRef.id; // ✅ Trả về ID đơn hàng
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firestore.collection('orders').doc(orderId).update({
      'paymentStatus': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeCartItems(String userId, List<CartItem> items) async {
    final cartRef = _firestore.collection('users').doc(userId).collection('cart');

    final batch = _firestore.batch();

    for (var item in items) {
      final existing = await cartRef.where('productId', isEqualTo: item.phone.id).get();

      for (var doc in existing.docs) {
        batch.delete(doc.reference);
      }
    }

    await batch.commit();
  }

}
