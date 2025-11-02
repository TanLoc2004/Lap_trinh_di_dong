import 'phone.dart';

class CartItem {
  final Phone phone;
  int quantity;

  CartItem({
    required this.phone,
    this.quantity = 1,
  });

  String get id => phone.id;
  String get name => phone.name;
  double get price => phone.price;
  String get imageUrl => phone.imageUrl;

  Map<String, dynamic> toMap() {
    return {
      'phoneId': phone.id,
      'quantity': quantity,
    };
  }

  static CartItem fromPhone(Phone phone, {int quantity = 1}) {
    return CartItem(phone: phone, quantity: quantity);
  }
}
