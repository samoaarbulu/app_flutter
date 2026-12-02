import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';

/// Cabecera reutilizable de asistentes paso a paso (`STEP X OF Y` + barra segmentada + título/subtítulo).
class AppWizardStepHeader extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final String title;
  final String? subtitle;

  const AppWizardStepHeader({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STEP $currentStep OF $totalSteps',
          style: GoogleFonts.poppins(
            fontSize: 0.6875.rem,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(height: 0.5.rem),
        Row(
          children: List.generate(totalSteps, (index) {
            final isActive = index < currentStep;
            return Expanded(
              child: Container(
                height: 4.0,
                margin: EdgeInsets.only(
                  right: index == totalSteps - 1 ? 0 : 0.375.rem,
                ),
                decoration: BoxDecoration(
                  color:
                      isActive ? AppColors.primaryAction : AppColors.border,
                  borderRadius: BorderRadius.circular(2.0),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: 1.25.rem),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 1.375.rem, // 22 px
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            height: 1.25,
          ),
        ),
        if (subtitle != null && subtitle!.trim().isNotEmpty) ...[
          SizedBox(height: 0.375.rem),
          Text(
            subtitle!,
            style: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}
