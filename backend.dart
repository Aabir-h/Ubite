import '../models/cafe.dart';
import '../providers/cart_provider.dart';

class AppException implements Exception {
  final String message;
  AppException(this.message);
  @override
  String toString() => message;
}

String errText(Object e) => e is AppException ? e.message : e.toString();

/// One interface, two implementations:
///  - FirebaseBackend (Firebase Auth + Cloud Firestore)
///  - LocalBackend    (browser storage, used when Firebase is not configured)
abstract class Backend {
  bool get isFirebase;
  String? get currentUid;

  /// Emits the current user id (or null) immediately, then on every change.
  Stream<String?> authChanges();

  Future<void> register({
    required String name,
    required String rollNo,
    required String email,
    required String phone,
    required String password,
  });
  Future<void> login(String email, String password);
  Future<void> logout();

  Stream<List<Cafe>> cafes();

  /// Saves the order. Card number / CVV are never stored.
  Future<String> placeOrder({
    required CartProvider cart,
    required String paymentMethod,
    String? paymentReference,
  });

  /// Orders of the signed-in user, newest first. Each map has 'createdAtMs'.
  Future<List<Map<String, dynamic>>> myOrders();
}

/// Set once in main().
late Backend backend;
