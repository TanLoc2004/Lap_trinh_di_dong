import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Thêm sản phẩm vào giỏ hàng
  Future<void> addToCart(Map<String, dynamic> product) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final cartRef = _firestore.collection('users').doc(user.uid).collection('cart');

    // Kiểm tra xem sản phẩm đã có trong giỏ chưa
    final existing = await cartRef.where('productId', isEqualTo: product['id']).get();

    if (existing.docs.isNotEmpty) {
      // Nếu có → tăng số lượng
      final doc = existing.docs.first;
      int currentQty = doc['quantity'] ?? 1;
      await doc.reference.update({'quantity': currentQty + 1});
    } else {
      // Nếu chưa có → thêm mới
      await cartRef.add({
        'productId': product['id'],
        'name': product['name'],
        'price': product['price'],
        'imageUrl': product['imageUrl'],
        'quantity': 1,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
