import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../utills/snackbar_service.dart';
import '../wedgits/button_wedgit.dart';
import 'signin.dart';
import '../network/firebase_auth_service.dart';
class CheckEmail extends StatefulWidget {
  final String email;
  const CheckEmail({super.key, required this.email});

  @override
  State<CheckEmail> createState() => _CheckEmailState();
}

class _CheckEmailState extends State<CheckEmail> {
  int seconds = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    seconds = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (seconds == 0) {
        t.cancel();
      } else {
        setState(() {
          seconds--;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> resend() async {
    try {
      await FirebaseAuthService.sendPasswordResetEmail(widget.email);
      BotToastService.showSuccessMessage("Link sent again");
      _startTimer();
    } on FirebaseAuthException catch (e) {
      BotToastService.showErrorMessage(e.message ?? "Failed");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 20,
            children: [
              SizedBox(height: 40),
              Icon(
                Icons.mark_email_read_outlined,
                size: 80,
                color: Color(0xFF1F2A3C),
              ),
              Text(
                "Check your email",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              Text(
                "We sent a password reset link to\n${widget.email}\n\n"
                    "Open it, create a new password, then sign in.\n"
                    "If you can't find it, check your Spam folder.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xff6B7280),
                  height: 1.5,
                ),
              ),
              SizedBox(height: 8),
              ButtonWidget(
                btnText: "Back to Sign In",
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const SignIn()),
                        (route) => false,
                  );
                },
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't get the email?  ",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Color(0xff6B7280),
                    ),
                  ),
                  GestureDetector(
                    onTap: seconds == 0 ? resend : null,
                    child: Text(
                      seconds == 0 ? "Resend" : "Resend in ${seconds}s",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: seconds == 0
                            ? Color(0xff1C64F2)
                            : Color(0xFF9AA0A6),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}