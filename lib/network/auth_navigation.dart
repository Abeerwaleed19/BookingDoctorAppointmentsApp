import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../network/user_service.dart';
import '../screens/home.dart';
import '../screens/fill_profile.dart';

class AuthNavigation {
  static Future<void> goAfterGoogle(
    BuildContext context,
    UserCredential userCredential,
  ) async {
    final user = userCredential.user;
    final completed = await UserService.isProfileCompleted();
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => completed
            ? const HomeScreen()
            : FillProfile(
                initialEmail: user?.email ?? "",
                initialName: user?.displayName ?? "",
              ),
      ),
      (route) => false,
    );
  }
}
