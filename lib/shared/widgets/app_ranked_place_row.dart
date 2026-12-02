import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';
import 'app_place_quick_actions.dart';
import 'app_rating_badge.dart';

/// Fila reutilizable de lugar clasificado o guardado (`08 Mi lista`, `06 Guias`, `05 Exploracion`).
///
/// Soporta posición opcional de 2 dígitos (`01`..`99`), título en negrita, subtítulo
/// principal, línea secundaria opcional, `AppRatingBadge` y acciones rápidas (`🔖` / `⊕`).
class AppRankedPlaceRow extends StatelessWidget {
  final int? rank;
  final String title;
  final String subtitle;
  final String? secondaryLine;
  final double? rating;
  final bool isBookmarked;
  final VoidCallback? onTap;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onAddVisitTap;
  final bool showDivider;

  const AppRankedPlaceRow({
    super.key,
    this.rank,
    required this.title,
    required this.subtitle,
    this.secondaryLine,
    this.rating,
    this.isBookmarked = false,
    this.onTap,
    this.onBookmarkTap,
    this.onAddVisitTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasQuickActions = onBookmarkTap != null || onAddVisitTap != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.0),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 0.875.rem),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (rank != null) ...[
                  SizedBox(
                    width: 2.0.rem,
                    child: Padding(
                      padding: EdgeInsets.only(top: 0.125.rem),
                      child: Text(
                        rank!.toString().padLeft(2, '0'),
                        style: GoogleFonts.poppins(
                          fontSize: 0.875.rem,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 0.5.rem),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 0.9375.rem,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 0.1875.rem),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 0.75.rem,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (secondaryLine != null &&
                          secondaryLine!.trim().isNotEmpty) ...[
                        SizedBox(height: 0.125.rem),
                        Text(
                          secondaryLine!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            fontSize: 0.75.rem,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: 0.625.rem),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (rating != null) AppRatingBadge(rating: rating!),
                    if (rating != null && hasQuickActions)
                      SizedBox(width: 0.375.rem),
                    if (hasQuickActions)
                      AppPlaceQuickActions(
                        isBookmarked: isBookmarked,
                        onBookmarkTap: onBookmarkTap,
                        onAddVisitTap: onAddVisitTap,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      ],
    );
  }
}
