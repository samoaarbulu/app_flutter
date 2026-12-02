import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';

/// Fila de acción reutilizable (`Ícono + Título en negrita + →`) con preview opcional debajo
/// (`AddVisitSheet`, `AddFavoriteSheet`, `Detalle del lugar`, `Clubes`).
class AppActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? preview;
  final bool showArrow;

  const AppActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.preview,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.0),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 0.625.rem),
            child: Row(
              children: [
                Icon(icon, size: 18, color: AppColors.textPrimary),
                SizedBox(width: 0.625.rem),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (showArrow)
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
              ],
            ),
          ),
        ),
        if (preview != null)
          Padding(
            padding: EdgeInsets.only(bottom: 0.5.rem),
            child: preview,
          ),
      ],
    );
  }
}
