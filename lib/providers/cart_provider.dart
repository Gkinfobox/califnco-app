import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int qty;
  CartItem(this.product, this.qty);
}

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  int get count => _items.values.fold(0, (s, i) => s + i.qty);
  int total(bool isDealer) => _items.values
      .fold(0, (s, i) => s + i.product.priceFor(isDealer) * i.qty);

  void add(Product p, int qty) {
    if (_items.containsKey(p.id)) {
      _items[p.id]!.qty += qty;
    } else {
      _items[p.id] = CartItem(p, qty);
    }
    notifyListeners();
  }

  void setQty(String id, int qty) {
    if (_items.containsKey(id) && qty > 0) {
      _items[id]!.qty = qty;
      notifyListeners();
    }
  }

  void remove(String id) {
    _items.remove(id);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}