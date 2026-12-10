import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/booking_service.dart';
import '../network/user_service.dart';
import 'fill_profile.dart';
import 'home.dart';
import 'onboarding_screen.dart';
import 'signin.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkUser();
  }

  Future<void> checkUser() async {
    await Future.delayed(const Duration(seconds: 3));

    final prefs = await SharedPreferences.getInstance();
    final bool onboardingSeen = prefs.getBool('onboardingSeen') ?? false;
    final user = FirebaseAuth.instance.currentUser;

    if (!mounted) return;
    Widget next;
    if (user != null) {
      BookingService.updatePastBookingsOnStartup().catchError(
        (e) => debugPrint('UPDATE PAST BOOKINGS ERROR: $e'),
      );

      bool isCompleted = true;
      try {
        isCompleted = await UserService.isProfileCompleted();
      } catch (e) {
        debugPrint('PROFILE CHECK ERROR: $e');
      }
      next = isCompleted ? const HomeScreen() : const FillProfile();
    } else if (onboardingSeen) {
      next = const SignIn();
    } else {
      next = const OnboardingScreen();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1F2A3C),
      body: SizedBox.expand(
        child: Image.asset('assets/images/Splash.png', fit: BoxFit.cover),
      ),
    );
  }
}
