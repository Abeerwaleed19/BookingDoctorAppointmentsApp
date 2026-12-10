import 'package:flutter/material.dart';
import 'button_wedgit.dart';

class StatusDialog {
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String message,
    bool showLoader = false,
    bool dismissible = false,
    String? btnText,
    VoidCallback? onBtnPressed,
    String? linkText,
    VoidCallback? onLinkPressed,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: dismissible,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.verified_user_rounded,
                    color: Colors.white,
                    size: 44,
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Color(0xFF9AA0A6)),
                ),
                if (showLoader)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: Color(0xFF1F2A3C),
                      ),
                    ),
                  ),
                if (btnText != null)
                  ButtonWidget(btnText: btnText, onPressed: onBtnPressed),
                if (linkText != null)
                  GestureDetector(
                    onTap: onLinkPressed,
                    child: Text(
                      linkText,
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF9AA0A6),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
