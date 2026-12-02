import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';

/// Caja gris dividida en 2 puntajes grandes con separador vertical
/// (`06 Detalle del lugar` y `09 Mis clubes`).
class AppDualScoreBox extends StatelessWidget {
  final double leftScore;
  final String leftTitle;
  final String? leftSubtitle;
  final double rightScore;
  final String rightTitle;
  final String? rightSubtitle;

  const AppDualScoreBox({
    super.key,
    required this.leftScore,
    required this.leftTitle,
    this.leftSubtitle,
    required this.rightScore,
    required this.rightTitle,
    this.rightSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 1.0.rem,
        vertical: 0.875.rem,
      ),
      decoration: BoxDecoration(
        color: AppColors.inputSurface,
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _ScoreHalf(
                score: leftScore,
                title: leftTitle,
                subtitle: leftSubtitle,
              ),
            ),
            Container(
              width: 1.0,
              margin: EdgeInsets.symmetric(horizontal: 0.75.rem),
              color: AppColors.border,
            ),
            Expanded(
              child: _ScoreHalf(
                score: rightScore,
                title: rightTitle,
                subtitle: rightSubtitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreHalf extends StatelessWidget {
  final double score;
  final String title;
  final String? subtitle;

  const _ScoreHalf({
    required this.score,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          score.toStringAsFixed(1),
          style: GoogleFonts.poppins(
            fontSize: 1.375.rem, // 22 px
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(width: 0.5.rem),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 0.6875.rem,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 0.625.rem,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
