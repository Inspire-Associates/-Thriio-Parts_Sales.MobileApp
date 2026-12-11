import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class AppSecondaryButton extends StatelessWidget {
  const AppSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
    this.width = double.infinity,
    this.height = 54,
  });

  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,

      child: OutlinedButton(
        onPressed: onPressed,

        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,

          backgroundColor: AppColors.white,

          side: const BorderSide(color: AppColors.secondary, width: 1.6),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),

          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),

        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            if (icon != null) ...[
              Icon(icon, size: 25, color: AppColors.darkPurple),

              const SizedBox(width: 12),
            ],

            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,

                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
