import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'models/app_user.dart';
import 'services/auth_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/dealer_home_screen.dart';
import 'screens/pending_screen.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(ChangeNotifierProvider(
      create: (_) => CartProvider(), child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Califnco Water Store',
    theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
    darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
        useMaterial3: true),
    home: const AuthGate(),
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return StreamBuilder(
      stream: auth.authChanges,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final user = snap.data;
        if (user == null) return const LoginScreen();

        return StreamBuilder<AppUser?>(
          stream: auth.userStream(user.uid),
          builder: (context, s) {
            if (s.hasError) {
              return Scaffold(body: Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Error: ${s.error}'))));
            }
            if (s.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            final u = s.data;
            if (u == null) {
              return Scaffold(body: Center(child: Column(
                  mainAxisSize: MainAxisSize.min, children: [
                const Text('Profile not found'),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: () => auth.logout(), child: const Text('Logout')),
              ])));
            }
            if (u.role == 'dealer') {
              return u.status == 'active'
                  ? const DealerHomeScreen()
                  : PendingScreen(rejected: u.status == 'rejected');
            }
            if (u.role == 'customer') return const HomeScreen();
            return const Scaffold(body: Center(child: Text('Admins use the web admin panel.')));
          },
        );
      },
    );
  }
}

