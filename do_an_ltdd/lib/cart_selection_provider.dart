import 'package:flutter/material.dart';
import '../models/cart.dart';

class CartSelectionProvider extends ChangeNotifier {
  final Map<String, CartItem> _selectedItems = {};

  Map<String, CartItem> get selectedItems => _selectedItems;

  double get total => _selectedItems.values
      .fold(0, (sum, item) => sum + item.price * item.quantity);

  void toggleSelection(CartItem item) {
    if (_selectedItems.containsKey(item.id)) {
      _selectedItems.remove(item.id);
    } else {
      _selectedItems[item.id] = item;
    }
    notifyListeners();
  }

  void updateQuantity(String id, int quantity) {
    if (_selectedItems.containsKey(id)) {
      _selectedItems[id]!.quantity = quantity;
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _selectedItems.remove(id);
    notifyListeners();
  }

  void clearSelection() {
    _selectedItems.clear();
    notifyListeners();
  }

  void removePaidItems(List<CartItem> paidItems) {
    for (var item in paidItems) {
      _selectedItems.remove(item.id);
    }
    notifyListeners();
  }

  bool isSelected(String id) => _selectedItems.containsKey(id);
}
