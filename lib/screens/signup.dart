import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../network/auth_navigation.dart';
import '../network/firebase_auth_service.dart';
import '../utills/snackbar_service.dart';
import '../wedgits/button_wedgit.dart';
import '../wedgits/text_input.dart';
import 'fill_profile.dart';
import 'signin.dart';

class Signup extends StatefulWidget {
  const Signup({super.key});

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            key: _formKey,
            child: Column(
              spacing: 16,
              children: [
                Image.asset('assets/images/logo.png', width: 80, height: 80),
                Text(
                  'HealthPal',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
                Text(
                  "Create Account",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                Text(
                  "We are here to help you!",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xff6B7280),
                  ),
                ),
                TextInput(
                  controller: _nameController,
                  hintTextValue: "Your Name",
                  prefixIcon: Icon(Icons.person_outline, size: 20),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please Enter Your Name";
                    }
                    return null;
                  },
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
                TextInput(
                  controller: _passwordController,
                  hintTextValue: "Password",
                  isPassword: true,
                  prefixIcon: Icon(Icons.lock_outline, size: 20),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please Enter Your Password";
                    }
                    if (value.trim().length < 6) {
                      return "Password must be at least 6 characters";
                    }
                    return null;
                  },
                ),
                ButtonWidget(
                  btnText: "Create Account",
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      EasyLoading.show();
                      final value = await FirebaseAuthService.createAccount(
                        _emailController.text.trim(),
                        _passwordController.text.trim(),
                        _nameController.text.trim(),
                      );
                      EasyLoading.dismiss();
                      if (value) {
                        if (!context.mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FillProfile(),
                          ),
                          (route) => false,
                        );
                      }
                    }
                  },
                ),
                Row(
                  children: [
                    const Expanded(child: Divider(color: Color(0xFFE8EAED))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        "or",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF9AA0A6),
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: Color(0xFFE8EAED))),
                  ],
                ),
                ButtonWidget(
                  btnText: "Continue with Google",
                  btnColor: Colors.white,
                  btnTextColor: Colors.black,
                  borderColor: Color(0xFFE8EAED),
                  img: Image.asset("assets/images/Google-Original.png"),
                  onPressed: () async {
                    try {
                      EasyLoading.show();

                      final userCredential =
                          await FirebaseAuthService.signInWithGoogle();

                      EasyLoading.dismiss();

                      if (!context.mounted) return;

                      await AuthNavigation.goAfterGoogle(
                        context,
                        userCredential,
                      );
                    } catch (e) {
                      EasyLoading.dismiss();

                      debugPrint("Google Sign Up Error: $e");

                      BotToastService.showErrorMessage("Google sign up failed");
                    }
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Do you have an account ?  ",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xff6B7280),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SignIn(),
                          ),
                        );
                      },
                      child: Text(
                        "Sign In",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xff1C64F2),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
