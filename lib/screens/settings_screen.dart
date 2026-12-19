import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("Settings")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.info_outline),
            SizedBox(width: 12),
            Text("App Version", style: TextStyle(fontSize: 14)),
            Spacer(),
            Text(
              "1.0.0",
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF9AA0A6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
