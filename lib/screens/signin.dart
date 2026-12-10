import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import '../network/auth_navigation.dart';
import '../network/firebase_auth_service.dart';
import '../network/user_service.dart';
import '../utills/snackbar_service.dart';
import '../wedgits/button_wedgit.dart';
import '../wedgits/text_input.dart';
import 'fill_profile.dart';
import 'home.dart';
import 'signup.dart';
import 'forget_password.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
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
              spacing: 20,
              children: [
                Image.asset('assets/images/logo.png', width: 80, height: 80),
                Text(
                  'HealthPal',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
                ),
                Text(
                  "Hi, Welcome Back!",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                Text(
                  "Hope you're doing fine.",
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

                    final email = value.trim();

                    final emailRegex = RegExp(
                      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                    );

                    if (!emailRegex.hasMatch(email)) {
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
                    return null;
                  },
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ForgetPassword(),
                        ),
                      );
                    },
                    child: Text(
                      "Forgot password?",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xff1C64F2),
                      ),
                    ),
                  ),
                ),
                ButtonWidget(
                  btnText: "Sign In",
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      EasyLoading.show();
                      final value = await FirebaseAuthService.login(
                        _emailController.text.trim(),
                        _passwordController.text.trim(),
                      );
                      EasyLoading.dismiss();
                      if (value) {
                        final completed =
                            await UserService.isProfileCompleted();
                        if (!context.mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => completed
                                ? const HomeScreen()
                                : const FillProfile(),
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
                  btnText: "Sign In with Google",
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

                      debugPrint("Google Sign In Error: $e");

                      BotToastService.showErrorMessage("Google sign in failed");
                    }
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account yet?  ",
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
                            builder: (context) => const Signup(),
                          ),
                        );
                      },
                      child: Text(
                        "Sign up",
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
