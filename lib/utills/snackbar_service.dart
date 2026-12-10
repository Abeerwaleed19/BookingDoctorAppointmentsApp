import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';

class BotToastService {
  static void _show(String msg, Color color, IconData icon) {
    BotToast.showCustomNotification(
      align: Alignment.topCenter,
      toastBuilder: (cancelFunc) {
        return Material(
          color: Colors.transparent,
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    msg,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: cancelFunc,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
        );
      },
      duration: const Duration(seconds: 3),
      dismissDirections: const [DismissDirection.endToStart],
    );
  }

  static void showSuccessMessage(String msg) =>
      _show(msg, Colors.green, Icons.check_circle);
  static void showWarningMessage(String msg) =>
      _show(msg, Colors.orange, Icons.warning_rounded);
  static void showErrorMessage(String msg) =>
      _show(msg, Colors.red, Icons.error_rounded);
  static void showInfoMessage(String msg) =>
      _show(msg, Colors.blue, Icons.info_rounded);
}
