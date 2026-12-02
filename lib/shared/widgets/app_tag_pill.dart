import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';

/// Pill compacto con borde para etiquetas de solo lectura o removibles (`Fun`, `Great service`, `Pilates`).
class AppTagPill extends StatelessWidget {
  final String label;
  final VoidCallback? onRemove;
  final bool dense;

  const AppTagPill({
    super.key,
    required this.label,
    this.onRemove,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 0.625.rem,
        vertical: dense ? 0.1875.rem : 0.25.rem,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(100.0),
        border: Border.all(color: AppColors.border),
      ),
      child: onRemove == null
          ? Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: dense ? 0.6875.rem : 0.75.rem,
                fontWeight: dense ? FontWeight.w500 : FontWeight.w400,
                color: AppColors.textSecondary,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 0.75.rem,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(width: 0.25.rem),
                GestureDetector(
                  onTap: onRemove,
                  child: const Icon(
                    Icons.close_rounded,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
    );
  }
}
