import 'package:flutter/material.dart';

import '../presentation/ui_message.dart';
import '../theme/app_colors.dart';

abstract final class AppSnackbar {
  static void show(BuildContext context, UiMessage message) {
    final (color, icon) = switch (message.type) {
      UiMessageType.success => (
        AppColors.sagePrimary,
        Icons.check_circle_outline,
      ),
      UiMessageType.info => (AppColors.inkPrimary, Icons.info_outline),
      UiMessageType.error => (AppColors.errorColor, Icons.error_outline),
    };
    final label = message.actionLabel;
    _show(
      context,
      message.text,
      color,
      icon,
      action: label == null
          ? null
          : SnackBarAction(
              label: label,
              textColor: Colors.white,
              onPressed: message.onAction ?? () {},
            ),
    );
  }

  static void showSuccess(BuildContext context, String message) => _show(
    context,
    message,
    AppColors.sagePrimary,
    Icons.check_circle_outline,
  );

  static void showInfo(BuildContext context, String message) =>
      _show(context, message, AppColors.inkPrimary, Icons.info_outline);

  static void showError(BuildContext context, String message) =>
      _show(context, message, AppColors.errorColor, Icons.error_outline);

  static void _show(
    BuildContext context,
    String message,
    Color backgroundColor,
    IconData icon, {
    SnackBarAction? action,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: backgroundColor,
          action: action,
          margin: const EdgeInsets.all(14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
