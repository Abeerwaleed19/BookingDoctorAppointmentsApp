import 'package:flutter/material.dart';
class ButtonWidget extends StatelessWidget {
  final String btnText;
  final VoidCallback? onPressed;
  final Widget? img;
  final Color? btnColor;
  final Color? btnTextColor;
  final Color? borderColor;
  final double? btnTextFontSize;

  const ButtonWidget({
    super.key,
    required this.btnText,
    this.onPressed,
    this.img,
    this.btnTextColor = Colors.white,
    this.btnColor = const Color(0xFF1F2A3C),
    this.btnTextFontSize = 17,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          padding: EdgeInsets.zero,
        ),
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            color: btnColor,
            border: Border.all(
              color: borderColor ?? Colors.transparent,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (img != null) ...[
                SizedBox(
                  width: 20,
                  height: 20,
                  child: img!,
                ),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  btnText,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: btnTextFontSize,
                    fontWeight: FontWeight.w500,
                    color: btnTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
