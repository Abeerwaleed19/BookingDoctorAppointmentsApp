import 'package:flutter/material.dart';
class InfoPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("Help and Support",)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Text(
          "Need help? Contact us at support@healthpal.app\n\nWe usually reply within 24 hours.",
          style: TextStyle(fontSize: 15, height: 1.6, color: Color(0xFF9AA0A6)),
        ),
      ),
    );
  }
}
