import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final String content;
  final String confirmText;
  final String cancelText;
  final VoidCallback onConfirm;
  final Color confirmColor;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.content,
    required this.onConfirm,
    this.confirmText = 'تأكيد', // Default to Arabic
    this.cancelText = 'إلغاء', // Default to Arabic
    this.confirmColor = AppColors.primaryRed,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      // ✅ 1. WRAPPED WITH DIRECTIONALITY FOR PROPER RTL LAYOUT
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        // ✅ 2. ALIGNED TEXT TO THE RIGHT
        title: Text(title, textAlign: TextAlign.right),
        content: Text(content, textAlign: TextAlign.right),
        actionsAlignment: MainAxisAlignment.center,
        actions: <Widget>[
          // ✅ 3. BUTTON ORDER IS NOW CORRECT FOR RTL (Cancel on the right, Confirm on the left)
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmColor,
            ),
            child: Text(confirmText),
            onPressed: () {
              onConfirm();
              Navigator.of(context).pop(true); // Return true on confirm
            },
          ),
          const SizedBox(width: 16),
          TextButton(
            child: Text(cancelText),
            onPressed: () {
              Navigator.of(context).pop(false); // Return false on cancel
            },
          ),
        ],
      ),
    );
  }
}
