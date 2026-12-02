import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';
import 'app_button.dart';

/// Modal bottom sheet reutilizable de selección única con tarjetas bordeada
/// (`02 Recomendacion/02.png` - Select activity, `08 Mi lista/03.png` - Sort by).
class AppSingleSelectSheet extends StatefulWidget {
  final String title;
  final String? subtitle;
  final List<String> options;
  final String? initialValue;
  final String confirmText;

  const AppSingleSelectSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.options,
    this.initialValue,
    this.confirmText = 'Apply',
  });

  /// Muestra el bottom sheet y retorna la opción confirmada o `null` si se cierra.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    String? subtitle,
    required List<String> options,
    String? initialValue,
    String confirmText = 'Apply',
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AppSingleSelectSheet(
        title: title,
        subtitle: subtitle,
        options: options,
        initialValue: initialValue,
        confirmText: confirmText,
      ),
    );
  }

  @override
  State<AppSingleSelectSheet> createState() => _AppSingleSelectSheetState();
}

class _AppSingleSelectSheetState extends State<AppSingleSelectSheet> {
  late String? _tempSelected;

  @override
  void initState() {
    super.initState();
    _tempSelected = widget.initialValue ??
        (widget.options.isNotEmpty ? widget.options.first : null);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          1.5.rem,
          0.75.rem,
          1.5.rem,
          1.25.rem,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 2.5.rem,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: 0.75.rem),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: 'Close',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(
                  Icons.close_rounded,
                  color: AppColors.textPrimary,
                  size: 22,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Text(
              widget.title,
              style: GoogleFonts.poppins(
                fontSize: 1.25.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (widget.subtitle != null &&
                widget.subtitle!.trim().isNotEmpty) ...[
              SizedBox(height: 0.25.rem),
              Text(
                widget.subtitle!,
                style: GoogleFonts.poppins(
                  fontSize: 0.875.rem,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            SizedBox(height: 1.0.rem),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.42,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: widget.options.length,
                separatorBuilder: (_, _) => SizedBox(height: 0.625.rem),
                itemBuilder: (_, index) {
                  final option = widget.options[index];
                  final isSelected = _tempSelected == option;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14.0),
                    onTap: () => setState(() => _tempSelected = option),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 1.0.rem,
                        vertical: 0.9375.rem,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.inputSurface
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(
                          color: AppColors.border,
                          width: 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              option,
                              style: GoogleFonts.poppins(
                                fontSize: 0.9375.rem,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: AppColors.textSecondary,
                            )
                          else
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1.5,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 1.25.rem),
            AppButton(
              text: widget.confirmText,
              variant: AppButtonVariant.primary,
              onPressed: _tempSelected != null
                  ? () => Navigator.of(context).pop(_tempSelected)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
