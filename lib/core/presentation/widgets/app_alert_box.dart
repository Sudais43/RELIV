import 'package:material_ui/material_ui.dart';
import 'package:reliv/core/presentation/theme/app_theme.dart';

class AppAlertBox {
  static Future<void> showSuccessDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    final palette = AppTheme.colors(context);

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(
        milliseconds: 400,
      ), // Speed of animation
      pageBuilder: (context, anim1, anim2) => const SizedBox(), // Placeholder
      transitionBuilder: (context, anim1, anim2, child) {
        // Curves.bounceOut creates a slight "bounce" at the end
        final curve = Curves.bounceOut.transform(anim1.value);

        return Transform.scale(
          scale: curve,
          child: Opacity(
            opacity: anim1.value,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: Column(
                // Column looks "cooler" for success icons
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: palette.success,
                    size: 60,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: AppTheme.subHeader(color: palette.textPrimary),
                  ),
                ],
              ),
              content: Text(
                message,
                textAlign: TextAlign.center,
                style: AppTheme.body(color: palette.textSecondary),
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Awesome',
                      style: TextStyle(color: Colors.white),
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
