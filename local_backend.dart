import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cafes_data.dart';
import '../models/cafe.dart';
import '../providers/cart_provider.dart';
import 'backend.dart';

/// Browser-storage database (localStorage via shared_preferences).
/// Works with zero setup. Data stays in this browser.
class LocalBackend implements Backend {
  final SharedPreferences _p;
  String? _uid;
  final _ctrl = StreamController<String?>.broadcast();

  LocalBackend._(this._p) {
    _uid = _p.getString('session_uid');
  }

  static Future<LocalBackend> create() async =>
      LocalBackend._(await SharedPreferences.getInstance());

  @override
  bool get isFirebase => false;

  @override
  String? get currentUid => _uid;

  @override
  Stream<String?> authChanges() async* {
    yield _uid;
    yield* _ctrl.stream;
  }

  List<Map<String, dynamic>> _read(String key) {
    final raw = _p.getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  Future<void> _write(String key, List<Map<String, dynamic>> v) =>
      _p.setString(key, jsonEncode(v));

  String _hash(String email, String pw) =>
      sha256.convert(utf8.encode('${email.trim().toLowerCase()}:$pw')).toString();

  @override
  Future<void> register({
    required String name,
    required String rollNo,
    required String email,
    required String phone,
    required String password,
  }) async {
    final users = _read('users');
    final mail = email.trim().toLowerCase();
    if (users.any((u) => u['email'] == mail)) {
      throw AppException('This email is already registered.');
    }
    if (password.length < 6) {
      throw AppException('Password must be at least 6 characters.');
    }
    users.add({
      'uid': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name.trim(),
      'rollNo': rollNo.trim(),
      'email': mail,
      'phone': phone.trim(),
      'passwordHash': _hash(mail, password),
      'createdAtMs': DateTime.now().millisecondsSinceEpoch,
    });
    await _write('users', users);
  }

  @override
  Future<void> login(String email, String password) async {
    final mail = email.trim().toLowerCase();
    final matches = _read('users').where(
        (u) => u['email'] == mail && u['passwordHash'] == _hash(mail, password));
    if (matches.isEmpty) throw AppException('Incorrect email or password.');
    _uid = matches.first['uid'] as String;
    await _p.setString('session_uid', _uid!);
    _ctrl.add(_uid);
  }

  @override
  Future<void> logout() async {
    _uid = null;
    await _p.remove('session_uid');
    _ctrl.add(null);
  }

  @override
  Stream<List<Cafe>> cafes() => Stream.value(seedCafes);

  @override
  Future<String> placeOrder({
    required CartProvider cart,
    required String paymentMethod,
    String? paymentReference,
  }) async {
    final id = 'UB${DateTime.now().millisecondsSinceEpoch}';
    final orders = _read('orders');
    orders.add({
      'id': id,
      'uid': _uid,
      'cafeId': cart.cafe?.id,
      'cafeName': cart.cafe?.name,
      'items': cart.lines
          .map((l) => {'name': l.item.name, 'price': l.item.price, 'qty': l.qty})
          .toList(),
      'total': cart.total,
      'orderType': 'takeaway',
      'paymentMethod': paymentMethod,
      'paymentReference': paymentReference,
      'status': 'paid',
      'createdAtMs': DateTime.now().millisecondsSinceEpoch,
    });
    await _write('orders', orders);
    return id;
  }

  @override
  Future<List<Map<String, dynamic>>> myOrders() async {
    final list = _read('orders').where((o) => o['uid'] == _uid).toList();
    list.sort((a, b) => (b['createdAtMs'] as int).compareTo(a['createdAtMs'] as int));
    return list;
  }
}
