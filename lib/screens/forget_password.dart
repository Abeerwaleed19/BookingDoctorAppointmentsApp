import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../utills/snackbar_service.dart';
import '../wedgits/button_wedgit.dart';
import '../wedgits/text_input.dart';
import 'check_email.dart';
import '../network/firebase_auth_service.dart';
class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> sendLink() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _emailController.text.trim();

    try {
      EasyLoading.show();
      await FirebaseAuthService.sendPasswordResetEmail(email);
      EasyLoading.dismiss();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => CheckEmail(email: email)),
      );
    } on FirebaseAuthException catch (e) {
      EasyLoading.dismiss();
      debugPrint("RESET ERROR: ${e.code} - ${e.message}");
      if (e.code == 'user-not-found') {
        BotToastService.showErrorMessage('No user found for that email.');
      } else if (e.code == 'invalid-email') {
        BotToastService.showErrorMessage('The email address is not valid.');
      } else if (e.code == 'too-many-requests') {
        BotToastService.showErrorMessage('Too many requests. Try again later.');
      } else if (e.code == 'network-request-failed') {
        BotToastService.showErrorMessage('No internet connection.');
      } else {
        BotToastService.showErrorMessage(e.message ?? 'Something Went Wrong.');
      }
    } catch (e) {
      EasyLoading.dismiss();
      BotToastService.showErrorMessage('Something Went Wrong.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("Forgot Password"),),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              spacing: 20,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 80,
                  height: 80,
                ),
                Text(
                  'HealthPal',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
                Text(
                  "Forgot Password?",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                Text(
                  "Enter your email and we will send you a link to reset your password.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xff6B7280),
                  ),
                ),
                TextInput(
                  controller: _emailController,
                  hintTextValue: "Your Email",
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icon(Icons.mail_outline, size: 20),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please Enter Your Email";
                    }
                    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    if (!emailRegex.hasMatch(value.trim())) {
                      return "Please Enter a Valid Email";
                    }
                    return null;
                  },
                ),
                ButtonWidget(btnText: "Send Link", onPressed: sendLink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}