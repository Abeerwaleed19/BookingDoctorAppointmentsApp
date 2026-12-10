import 'package:flutter/material.dart';
import 'button_wedgit.dart';

class ConfirmBottomSheet {
  static Future<bool> show({
    required BuildContext context,
    required String title,
    String? message,
    Widget? child,
    String cancelText = "Cancel",
    String confirmText = "Yes",
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 14,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Color(0xFFE8EAED),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Divider(color: Color(0xFFE8EAED), height: 1),
                if (message != null)
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF9AA0A6)),
                  ),
                if (child != null) child,
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: ButtonWidget(
                        btnText: cancelText,
                        btnColor: Color(0xFFF7F8FA),
                        btnTextColor: Color(0xFF1F2A3C),
                        btnTextFontSize: 14,
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ),
                    Expanded(
                      child: ButtonWidget(
                        btnText: confirmText,
                        btnTextFontSize: 14,
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
    return result ?? false;
  }
}
