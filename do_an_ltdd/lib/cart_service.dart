import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> addToCart(Map<String, dynamic> product) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final cartRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('cart');

    final existing = await cartRef
        .where('productId', isEqualTo: product['productId'])
        .get();

    if (existing.docs.isNotEmpty) {
      final doc = existing.docs.first;
      int currentQty = doc['quantity'] ?? 1;
      await doc.reference.update({'quantity': currentQty + 1});
    } else {
      await cartRef.add({
        'productId': product['productId'],
        'name': product['name'],
        'price': product['price'],
        'imageUrl': product['imageUrl'],
        'quantity': 1,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
