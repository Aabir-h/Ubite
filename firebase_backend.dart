import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../data/cafes_data.dart';
import '../firebase_options.dart';
import '../models/cafe.dart';
import '../providers/cart_provider.dart';
import 'backend.dart';

class FirebaseBackend implements Backend {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;
  bool _seeded = false;

  static Future<FirebaseBackend> create() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // Keep the user signed in across browser restarts (login once in a lifetime).
    if (kIsWeb) await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    return FirebaseBackend();
  }

  @override
  bool get isFirebase => true;

  @override
  String? get currentUid => _auth.currentUser?.uid;

  @override
  Stream<String?> authChanges() => _auth.authStateChanges().map((u) => u?.uid);

  @override
  Future<void> register({
    required String name,
    required String rollNo,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      try {
        await _db.collection('users').doc(cred.user!.uid).set({
          'name': name.trim(),
          'rollNo': rollNo.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (e) {
        await _auth.signOut();
        throw AppException(
            'Account created but the profile could not be saved. Check that Firestore is created and the rules are published. ($e)');
      }
      await _auth.signOut(); // user logs in from the login screen
    } on FirebaseAuthException catch (e) {
      throw AppException(_authMessage(e));
    }
  }

  @override
  Future<void> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } on FirebaseAuthException catch (e) {
      throw AppException(_authMessage(e));
    }
  }

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Stream<List<Cafe>> cafes() async* {
    if (!_seeded) {
      final snap = await _db.collection('cafes').limit(1).get();
      if (snap.docs.isEmpty) {
        final batch = _db.batch();
        for (final c in seedCafes) {
          batch.set(_db.collection('cafes').doc(c.id), c.toMap());
        }
        await batch.commit();
      }
      _seeded = true;
    }
    yield* _db.collection('cafes').snapshots().map((s) =>
        s.docs.map((d) => Cafe.fromMap(d.id, d.data())).toList()
          ..sort((a, b) => a.name.compareTo(b.name)));
  }

  @override
  Future<String> placeOrder({
    required CartProvider cart,
    required String paymentMethod,
    String? paymentReference,
  }) async {
    final ref = await _db.collection('orders').add({
      'uid': currentUid,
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
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  @override
  Future<List<Map<String, dynamic>>> myOrders() async {
    final snap =
        await _db.collection('orders').where('uid', isEqualTo: currentUid).get();
    final list = snap.docs.map((d) {
      final m = Map<String, dynamic>.from(d.data());
      m['id'] = d.id;
      m['createdAtMs'] = (m['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
          DateTime.now().millisecondsSinceEpoch;
      m.remove('createdAt');
      return m;
    }).toList();
    list.sort((a, b) => (b['createdAtMs'] as int).compareTo(a['createdAtMs'] as int));
    return list;
  }

  String _authMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'This email is already registered.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase.';
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Incorrect email or password.';
      default:
        return '${e.code}: ${e.message}';
    }
  }
}
