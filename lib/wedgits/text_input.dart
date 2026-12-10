import 'package:flutter/material.dart';

class TextInput extends StatefulWidget {
  final String hintTextValue;
  final Icon? prefixIcon;
  final Icon? suffixIcon;
  final bool isPassword;
  final bool readOnly;
  final TextInputType? keyboardType;
  final VoidCallback? onTap;
  final TextEditingController? controller;
  final String? Function(String?)? validator;

  const TextInput({
    super.key,
    required this.hintTextValue,
    this.prefixIcon,
    this.suffixIcon,
    this.isPassword = false,
    this.readOnly = false,
    this.keyboardType,
    this.onTap,
    this.controller,
    this.validator,
  });

  @override
  State<TextInput> createState() => _TextInputState();
}

class _TextInputState extends State<TextInput> {
  bool isObscure = true;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: widget.validator,
      controller: widget.controller,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      keyboardType: widget.keyboardType,
      obscureText: widget.isPassword ? isObscure : false,
      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
      decoration: InputDecoration(
        errorBorder: _border(Colors.red),
        focusedErrorBorder: _border(Colors.red),
        border: _border(Color(0xFFE8EAED)),
        focusedBorder: _border(Color(0xFF1F2A3C)),
        enabledBorder: _border(Color(0xFFE8EAED)),
        fillColor: Color(0xFFF7F8FA),
        filled: true,
        hintText: widget.hintTextValue,
        hintStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: Color(0xFF9AA0A6),
        ),
        prefixIcon: widget.prefixIcon,
        suffixIcon: widget.isPassword
            ? GestureDetector(
                onTap: () {
                  setState(() {
                    isObscure = !isObscure;
                  });
                },
                child: Icon(
                  isObscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 20,
                ),
              )
            : widget.suffixIcon,
      ),
    );
  }
}
