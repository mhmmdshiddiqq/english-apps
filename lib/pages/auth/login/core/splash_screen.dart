import 'package:aplikasi_bahasa_inggris/pages/auth/login/login_page.dart';
import 'package:aplikasi_bahasa_inggris/pages/core/onboarding_page.dart';
import 'package:aplikasi_bahasa_inggris/widgets/shared_bottom_navigation_bar.dart';
import 'package:aplikasi_bahasa_inggris/services/authentications_services.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final AuthenticationsServices _authService = AuthenticationsServices();

  @override
  void initState() {
    super.initState();
    _startSplashScreen();
  }

  Future<void> _startSplashScreen() async {
    await Future.delayed(const Duration(seconds: 3));
    await _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    try {
      final autoSignInSuccess = await _authService.autoSignIn();

      if (autoSignInSuccess) {
        if (mounted) {
          _navigateToMainPage();
        }
      } else {
        final hasSeenOnboarding = await _checkOnboardingStatus();

        if (mounted) {
          if (hasSeenOnboarding) {
            _navigateToLoginPage();
          } else {
            _navigateToOnboardingPage();
          }
        }
      }
    } catch (e) {
      if (mounted) {
        _navigateToLoginPage();
      }
    }
  }

  Future<bool> _checkOnboardingStatus() async {
    final prefs = await _authService.prefs;
    return prefs.getBool('has_seen_onboarding') ?? false;
  }

  void _navigateToMainPage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const SharedBottomNavigationBar(),
      ),
    );
  }

  void _navigateToLoginPage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _navigateToOnboardingPage() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const OnboardingPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/pattern_bg.png'),
                repeat: ImageRepeat.repeat,
                opacity: 0.5,
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 200,
                  width: 200,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/splash_screen.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
