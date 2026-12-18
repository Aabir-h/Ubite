import 'package:flutter/foundation.dart';
import '../models/cafe.dart';

class CartLine {
  final MenuItem item;
  int qty;
  CartLine(this.item, this.qty);
}

class CartProvider extends ChangeNotifier {
  Cafe? cafe;
  final Map<String, CartLine> _lines = {};

  List<CartLine> get lines => _lines.values.toList();
  int get count => _lines.values.fold(0, (s, l) => s + l.qty);
  int get total => _lines.values.fold(0, (s, l) => s + l.item.price * l.qty);
  bool get isEmpty => _lines.isEmpty;

  /// Returns true if the cart was cleared because it held another cafe's items.
  bool add(Cafe c, MenuItem item) {
    var cleared = false;
    if (cafe != null && cafe!.id != c.id) {
      _lines.clear();
      cleared = true;
    }
    cafe = c;
    _lines.update(item.name, (l) => l..qty += 1, ifAbsent: () => CartLine(item, 1));
    notifyListeners();
    return cleared;
  }

  void decrease(String name) {
    final l = _lines[name];
    if (l == null) return;
    l.qty -= 1;
    if (l.qty <= 0) _lines.remove(name);
    if (_lines.isEmpty) cafe = null;
    notifyListeners();
  }

  void increase(String name) {
    _lines[name]?.qty += 1;
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    cafe = null;
    notifyListeners();
  }
}
