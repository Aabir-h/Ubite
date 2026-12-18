
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/backend.dart';
import 'services/firebase_backend.dart';
import 'services/local_backend.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase if configured in firebase_options.dart, otherwise local storage.
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      backend = await FirebaseBackend.create();
    } catch (e) {
      debugPrint('Firebase init failed, using local mode: $e');
      backend = await LocalBackend.create();
    }
  } else {
    backend = await LocalBackend.create();
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: const UBiteApp(),
    ),
  );
}

class UBiteApp extends StatelessWidget {
  const UBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UBite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFFFF6B00),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      ),
      home: const AuthGate(),
    );
  }
}

/// Stored session -> Home, otherwise -> Login. This is what makes the user
/// log in only once.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: backend.authChanges(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return snap.data != null ? const HomeScreen() : const LoginScreen();
      },
    );
  }
}
