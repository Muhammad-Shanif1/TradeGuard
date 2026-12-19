import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'trading_constants.dart';
import 'trading_widgets.dart';
import 'main.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  bool _isGuestLoading = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      if (kIsWeb) {
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');
        await FirebaseAuth.instance.signInWithPopup(googleProvider);
      } else {
        final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) {
          setState(() => _isLoading = false);
          return;
        }

        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        await FirebaseAuth.instance.signInWithCredential(credential);
      }
    } catch (e) {
      if (mounted) {
        String msg = e.toString();
        if (msg.contains('popup-closed-by-user')) {
          msg = 'Sign-in popup was closed.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $msg'), backgroundColor: C.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInAsGuest() async {
    setState(() => _isGuestLoading = true);
    try {
      await FirebaseAuth.instance.signInAnonymously();
    } catch (e) {
      // Fallback directly to Guest Mode if Firebase Anonymous Auth is disabled in Firebase Console
      if (mounted) {
        AuthWrapper.enterGuestMode(context);
      }
    } finally {
      if (mounted) setState(() => _isGuestLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              const TradingLabel('WELCOME BACK'),
              const SizedBox(height: 8),
              const Text(
                'Access your\nTrading Terminal',
                style: TextStyle(
                  color: C.text,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Sign in to sync your trading rules, journal and performance across all devices.',
                style: TextStyle(
                  color: C.sub,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 48),
              _buildGoogleButton(context),
              const SizedBox(height: 12),
              _buildGuestButton(context),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'By signing in, you agree to our Terms of Service',
                  style: TextStyle(color: C.muted, fontSize: 11),
                ),
              ),
              const Spacer(),
              const Center(
                child: TradingLabel(
                  'DISCIPLINE OVER GREED',
                  color: C.gold,
                  letterSpacing: 3,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoogleButton(BuildContext context) {
    return InkWell(
      onTap: (_isLoading || _isGuestLoading) ? null : _signInWithGoogle,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: C.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: C.gold),
              )
            else ...[
              const Icon(Icons.login, color: C.gold, size: 20),
              const SizedBox(width: 12),
              const Text(
                'Sign in with Google',
                style: TextStyle(
                  color: C.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildGuestButton(BuildContext context) {
    return InkWell(
      onTap: (_isLoading || _isGuestLoading) ? null : _signInAsGuest,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: C.deep,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: C.border),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isGuestLoading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: C.sub),
              )
            else ...[
              const Icon(Icons.person_outline, color: C.sub, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Continue as Guest',
                style: TextStyle(
                  color: C.sub,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
