import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';

enum SnackbarType { success, warning, error, info }

class CustomSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    SnackbarType type = SnackbarType.info,
  }) {
    HapticFeedback.lightImpact();

    final colors = AppTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color accentColor = switch (type) {
      SnackbarType.success => colors.statusOnline,
      SnackbarType.warning => colors.statusWarning,
      SnackbarType.error => colors.statusDanger,
      SnackbarType.info => colors.inkPrimary,
    };

    final IconData icon = switch (type) {
      SnackbarType.success => Icons.check_circle_outline_rounded,
      SnackbarType.warning => Icons.warning_amber_rounded,
      SnackbarType.error => Icons.error_outline_rounded,
      SnackbarType.info => Icons.info_outline_rounded,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          padding: EdgeInsets.zero,
          content: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppTheme.borderRadiusCard,
              border: Border.all(color: colors.hairlineBorder, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: accentColor, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: AppTextStyles.body(
                      fontSize: 13.5,
                      color: colors.inkPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }
}
