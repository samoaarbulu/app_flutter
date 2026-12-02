import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';

/// Campo de formulario interno con etiqueta superior en negrita (`Optional` opcional a la derecha)
/// sobre superficie gris redondeada (`AppColors.inputSurface`).
class AppSurfaceField extends StatelessWidget {
  final String label;
  final String? trailingLabel;
  final TextEditingController? controller;
  final String? hintText;
  final int maxLines;
  final int? minLines;
  final ValueChanged<String>? onChanged;
  final TextCapitalization textCapitalization;

  const AppSurfaceField({
    super.key,
    required this.label,
    this.trailingLabel,
    this.controller,
    this.hintText,
    this.maxLines = 1,
    this.minLines,
    this.onChanged,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 0.8125.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (trailingLabel != null && trailingLabel!.isNotEmpty)
              Text(
                trailingLabel!,
                style: GoogleFonts.poppins(
                  fontSize: 0.8125.rem,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
        SizedBox(height: 0.375.rem),
        TextField(
          controller: controller,
          maxLines: maxLines,
          minLines: minLines,
          onChanged: onChanged,
          textCapitalization: textCapitalization,
          style: GoogleFonts.poppins(
            fontSize: 0.875.rem,
            color: AppColors.textPrimary,
            height: maxLines > 1 ? 1.45 : null,
          ),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              color: AppColors.textMuted,
            ),
            filled: true,
            fillColor: AppColors.inputSurface,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 1.0.rem,
              vertical: 0.875.rem,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14.0),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
