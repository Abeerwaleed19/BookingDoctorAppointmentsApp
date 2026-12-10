import 'dart:convert';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:image_picker/image_picker.dart';
import '../network/user_service.dart';
import '../utills/snackbar_service.dart';
import '../wedgits/button_wedgit.dart';
import '../wedgits/status_dialog.dart';
import '../wedgits/text_input.dart';
import 'home.dart';
import '../network/firebase_auth_service.dart';
import 'signin.dart';

class FillProfile extends StatefulWidget {
  final bool isEdit;
  final String initialEmail;
  final String initialName;

  const FillProfile({
    super.key,
    this.isEdit = false,
    this.initialEmail = "",
    this.initialName = "",
  });
  @override
  State<FillProfile> createState() => _FillProfileState();
}

class _FillProfileState extends State<FillProfile> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();
  final _dobController = TextEditingController();
  final _cityController = TextEditingController();
  final List<String> genders = ["Male", "Female"];
  String? selectedGender;
  File? imageFile;
  String? currentImage;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    _nameController.text = widget.initialName.isNotEmpty
        ? widget.initialName
        : user?.displayName ?? "";

    _emailController.text = widget.initialEmail.isNotEmpty
        ? widget.initialEmail
        : user?.email ?? "";
    _loadEmailFromFirestore();

    if (widget.isEdit) _loadProfile();
  }

  Future<void> _loadEmailFromFirestore() async {
    if (_emailController.text.isNotEmpty) return;

    final data = await UserService.getProfile();

    if (!mounted || data == null) return;

    final email = data['email']?.toString() ?? '';

    if (email.isNotEmpty) {
      setState(() {
        _emailController.text = email;
      });
    }

    debugPrint("Email loaded from Firestore: $email");
  }

  Future<void> _loadProfile() async {
    final data = await UserService.getProfile();
    if (data == null || !mounted) return;
    setState(() {
      _nameController.text = data['name'] ?? _nameController.text;
      _nicknameController.text = data['nickname'] ?? '';
      _emailController.text = data['email'] ?? _emailController.text;
      _cityController.text = data['city'] ?? '';
      _dobController.text = data['dateOfBirth'] ?? '';
      if (genders.contains(data['gender'])) selectedGender = data['gender'];
      currentImage= data['image'];
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicknameController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 60,
    );
    if (picked != null) {
      setState(() {
        imageFile = File(picked.path);
      });
    }
  }

  ImageProvider? _profileImage() {
    if (imageFile != null) return FileImage(imageFile!);
    final img = currentImage;
    if (img == null || img.isEmpty) return null;
    try {
      return MemoryImage(base64Decode(img));
    } catch (_) {
      return null;
    }
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (date != null) {
      setState(() {
        _dobController.text =
            "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
      });
    }
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;

    EasyLoading.show();
    final value = await UserService.saveProfile(
      fullName: _nameController.text.trim(),
      nickname: _nicknameController.text.trim(),
      email: _emailController.text.trim(),
      dateOfBirth: _dobController.text.trim(),
      gender: selectedGender!,
      city: _cityController.text.trim(),
      image: imageFile,
    );
    EasyLoading.dismiss();

    if (!value || !mounted) return;

    if (widget.isEdit) {
      BotToastService.showSuccessMessage("Profile updated");
      Navigator.pop(context);
      return;
    }

    StatusDialog.show(
      context: context,
      title: "Congratulations!",
      message:
          "Your account is ready to use. You will be redirected to the Home Page in a few seconds...",
      showLoader: true,
    );

    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileImage = _profileImage();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: widget.isEdit
            ? null
            : IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            await FirebaseAuthService.logout();
            if (!context.mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const SignIn()),
                  (route) => false,
            );
          },
        ),
        title: Text(widget.isEdit ? "Edit Profile" : "Fill Your Profile"),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            key: _formKey,
            child: Column(
              spacing: 16,
              children: [
                GestureDetector(
                  onTap: pickImage,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: const Color(0xFFF7F8FA),
                        backgroundImage: profileImage,
                        child: profileImage == null
                            ? Icon(
                                Icons.person,
                                size: 60,
                                color: Color(0xFFE8EAED),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: Color(0xff2C3A52),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                TextInput(
                  controller: _nameController,
                  hintTextValue: "Full Name",
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please Enter Your Name";
                    }
                    return null;
                  },
                ),
                TextInput(
                  controller: _nicknameController,
                  hintTextValue: "Nickname",
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please Enter Your Nickname";
                    }
                    return null;
                  },
                ),
                TextInput(
                  controller: _emailController,
                  hintTextValue: "name@example.com",
                  readOnly: true,
                  suffixIcon: Icon(Icons.mail_outline, size: 20),
                ),
                TextInput(
                  controller: _cityController,
                  hintTextValue: "City (e.g. Cairo, Egypt)",
                  suffixIcon: Icon(Icons.location_on_outlined, size: 20),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please Enter Your City";
                    }
                    return null;
                  },
                ),
                TextInput(
                  controller: _dobController,
                  hintTextValue: "Date of Birth",
                  readOnly: true,
                  onTap: pickDate,
                  suffixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: 20,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please Select Your Date of Birth";
                    }
                    return null;
                  },
                ),
                DropdownButtonFormField<String>(
                  value: selectedGender,
                  hint: Text(
                    "Gender",
                    style: TextStyle(fontSize: 14, color: Color(0xFF9AA0A6)),
                  ),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Color(0xFFF7F8FA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Color(0xFFE8EAED)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Color(0xFFE8EAED)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Color(0xff2C3A52)),
                    ),
                  ),
                  items: genders
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedGender = value;
                    });
                  },
                  validator: (value) =>
                      value == null ? "Please Select Your Gender" : null,
                ),
                SizedBox(height: 16),
                ButtonWidget(btnText: "Save", onPressed: save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
