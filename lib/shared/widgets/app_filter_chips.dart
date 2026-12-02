import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';

/// Fila horizontal deslizable de chips de filtro o selección de categoría/lista.
class AppFilterChips extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final bool compact;

  const AppFilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: options.map((option) {
            final isSelected = option == selected;
            return Padding(
              padding: EdgeInsets.only(right: 0.5.rem),
              child: ChoiceChip(
                label: Text(option),
                selected: isSelected,
                showCheckmark: false,
                onSelected: (_) {
                  HapticFeedback.selectionClick();
                  onSelected(option);
                },
                labelStyle: GoogleFonts.poppins(
                  fontSize: 0.75.rem,
                  fontWeight: FontWeight.w500,
                  color: isSelected
                      ? AppColors.onPrimary
                      : AppColors.textPrimary,
                ),
                backgroundColor: AppColors.surface,
                selectedColor: AppColors.primaryAction,
                side: BorderSide(
                  color: isSelected
                      ? AppColors.primaryAction
                      : AppColors.border,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            );
          }).toList(),
        ),
      );
    }

    return SizedBox(
      height: 2.25.rem, // 36 px
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: options.length,
        separatorBuilder: (_, _) => SizedBox(width: 0.5.rem),
        itemBuilder: (context, index) {
          final option = options[index];
          final isSelected = option == selected;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onSelected(option);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: EdgeInsets.symmetric(
                horizontal: 0.9375.rem,
                vertical: 0.4375.rem,
              ),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryAction : AppColors.surface,
                borderRadius: BorderRadius.circular(20.0),
                border: Border.all(
                  color:
                      isSelected ? AppColors.primaryAction : AppColors.border,
                  width: 1.0,
                ),
              ),
              child: Center(
                child: Text(
                  option,
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem, // 13 px
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? AppColors.onPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
