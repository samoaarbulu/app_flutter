import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_button.dart';

/// Modal bottom sheet para reportar información de un lugar (`06 Detalle del lugar/03.png`)
/// seguido del diálogo de confirmación (`06 Detalle del lugar/04.png`).
class ReportPlaceSheet extends StatefulWidget {
  final String? placeId;
  final String placeName;

  const ReportPlaceSheet({
    super.key,
    this.placeId,
    required this.placeName,
  });

  static Future<void> show(
    BuildContext context, {
    String? placeId,
    required String placeName,
  }) async {
    final reported = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ReportPlaceSheet(placeId: placeId, placeName: placeName),
    );

    if (reported == true && context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.0),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(1.5.rem, 1.0.rem, 1.5.rem, 2.0.rem),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                  ),
                ),
                SizedBox(height: 0.5.rem),
                const Icon(
                  Icons.check_rounded,
                  size: 36,
                  color: AppColors.textPrimary,
                ),
                SizedBox(height: 1.0.rem),
                Text(
                  'Thanks for the heads-up',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 1.25.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.5.rem),
                Text(
                  'We’ll review $placeName’s information shortly.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  @override
  State<ReportPlaceSheet> createState() => _ReportPlaceSheetState();
}

class _ReportPlaceSheetState extends State<ReportPlaceSheet> {
  static const List<String> _reasons = [
    'Incorrect information',
    'This place is closed',
    'Duplicate place',
    'Inappropriate photos or content',
    'Other reason',
  ];

  String _selectedReason = _reasons.first;
  final TextEditingController _detailsController = TextEditingController();

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final maxHeight = MediaQuery.of(context).size.height * 0.88;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.5.rem),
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
              SizedBox(height: 0.5.rem),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(false),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textPrimary,
                    size: 22,
                  ),
                ),
              ),
              Text(
                'What should we review?',
                style: GoogleFonts.poppins(
                  fontSize: 1.375.rem,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 0.25.rem),
              Text(
                '${widget.placeName} · Your report is private.',
                style: GoogleFonts.poppins(
                  fontSize: 0.875.rem,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 1.0.rem),
              ..._reasons.map((reason) {
                final isSelected = _selectedReason == reason;
                return Padding(
                  padding: EdgeInsets.only(bottom: 0.625.rem),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14.0),
                    onTap: () => setState(() => _selectedReason = reason),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 1.0.rem,
                        vertical: 0.875.rem,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.inputSurface
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            size: 20,
                            color: isSelected
                                ? AppColors.primaryAction
                                : AppColors.textSecondary,
                          ),
                          SizedBox(width: 0.75.rem),
                          Expanded(
                            child: Text(
                              reason,
                              style: GoogleFonts.poppins(
                                fontSize: 0.875.rem,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              SizedBox(height: 0.5.rem),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tell us more',
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Optional',
                    style: GoogleFonts.poppins(
                      fontSize: 0.8125.rem,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 0.5.rem),
              Container(
                height: 6.5.rem,
                padding: EdgeInsets.all(0.875.rem),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14.0),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: _detailsController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    color: AppColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText:
                        'The Sunday hours don’t match the hours posted at the entrance.',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      color: AppColors.textMuted,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              SizedBox(height: 1.25.rem),
              AppButton(
                text: 'Report',
                onPressed: () async {
                  if (widget.placeId != null &&
                      CredsApiService.instance.hasSession) {
                    try {
                      final reasonCode = switch (_selectedReason.toLowerCase()) {
                        String s when s.contains('closed') => 'closed',
                        String s when s.contains('duplicate') => 'duplicate',
                        _ => 'incorrect_info',
                      };
                      await CredsApiService.instance.reportPlace(
                        placeId: widget.placeId!,
                        reason: reasonCode,
                        details: _detailsController.text.trim(),
                      );
                    } catch (_) {}
                  }
                  if (!context.mounted) return;
                  Navigator.of(context).pop(true);
                },
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
