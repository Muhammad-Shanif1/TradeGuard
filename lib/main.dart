import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'splash_screen.dart';
import 'login_screen.dart';
import 'trading_rulebook_screen.dart';
import 'trading_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool firebaseInitialized = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseInitialized = true;
  } catch (e) {
    debugPrint("Firebase not initialized: $e");
  }
  runApp(MyApp(firebaseInitialized: firebaseInitialized));
}

class MyApp extends StatelessWidget {
  final bool firebaseInitialized;
  const MyApp({super.key, required this.firebaseInitialized});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TradeGuard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: C.bg,
        primaryColor: C.gold,
        fontFamily: 'Segoe UI',
        colorScheme: const ColorScheme.dark(
          primary: C.gold,
          secondary: C.gold,
          surface: C.card,
        ),
        useMaterial3: true,
      ),
      home: firebaseInitialized 
          ? const SplashScreen()
          : const InitializationErrorScreen(),
    );
  }
}

class InitializationErrorScreen extends StatefulWidget {
  const InitializationErrorScreen({super.key});

  @override
  State<InitializationErrorScreen> createState() => _InitializationErrorScreenState();
}

class _InitializationErrorScreenState extends State<InitializationErrorScreen> {
  bool _isRetrying = false;

  Future<void> _retryInitialization() async {
    setState(() => _isRetrying = true);
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const SplashScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Retry failed: $e'),
            backgroundColor: C.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isRetrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: C.red, size: 64),
              const SizedBox(height: 16),
              const Text(
                'Initialization Failed',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: C.text),
              ),
              const SizedBox(height: 8),
              const Text(
                'Could not connect to Firebase services. Please check your internet connection and tap retry.',
                textAlign: TextAlign.center,
                style: TextStyle(color: C.sub),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isRetrying ? null : _retryInitialization,
                style: ElevatedButton.styleFrom(
                  backgroundColor: C.gold,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
                child: _isRetrying
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black),
                      )
                    : const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  static void enterGuestMode(BuildContext context) {
    _AuthWrapperState? state = context.findAncestorStateOfType<_AuthWrapperState>();
    state?.enableGuestMode();
  }

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isGuestMode = false;

  void enableGuestMode() {
    setState(() => _isGuestMode = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_isGuestMode) {
      return const TradingRulebookScreen();
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: C.bg,
            body: Center(
              child: CircularProgressIndicator(color: C.gold),
            ),
          );
        }
        if (snapshot.hasData) {
          return const TradingRulebookScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
