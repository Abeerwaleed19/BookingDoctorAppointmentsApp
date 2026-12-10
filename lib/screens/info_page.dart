import 'package:flutter/material.dart';

class InfoPage extends StatelessWidget {
  final String title;
  final String body;
  const InfoPage({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Text(
          body,
          style: TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF9AA0A6)),
        ),
      ),
    );
  }
}
