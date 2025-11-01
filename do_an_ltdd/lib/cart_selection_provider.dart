import 'package:flutter/material.dart';

class CartSelectionProvider extends ChangeNotifier {
  final Set<String> _selectedItems = {};
  double _total = 0;

  Set<String> get selectedItems => _selectedItems;
  double get total => _total;

  void toggleSelection(String id, double price, int quantity) {
    if (_selectedItems.contains(id)) {
      _selectedItems.remove(id);
      _total -= price * quantity;
    } else {
      _selectedItems.add(id);
      _total += price * quantity;
    }
    notifyListeners();
  }

  void removeItem(String id) {
    _selectedItems.remove(id);
    notifyListeners();
  }

  void updateTotal(double newTotal) {
    _total = newTotal;
    notifyListeners();
  }

  void clearSelection() {
    _selectedItems.clear();
    _total = 0;
    notifyListeners();
  }

  bool isSelected(String id) => _selectedItems.contains(id);
}
