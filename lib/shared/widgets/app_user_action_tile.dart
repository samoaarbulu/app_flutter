import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';
import 'user_avatar.dart';

/// Fila reutilizable de usuario (`UserAvatar + Nombre + @handle + botón de acción opcional`).
class AppUserActionTile extends StatelessWidget {
  final String initials;
  final String? photoUrl;
  final String name;
  final String subtitle;
  final String? extraLine;
  final String? actionLabel;
  final bool isActionFilled;
  final bool isActionDisabled;
  final VoidCallback? onActionTap;

  const AppUserActionTile({
    super.key,
    required this.initials,
    this.photoUrl,
    required this.name,
    required this.subtitle,
    this.extraLine,
    this.actionLabel,
    this.isActionFilled = false,
    this.isActionDisabled = false,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isActionDisabled
        ? AppColors.inputSurface
        : (isActionFilled ? AppColors.primaryAction : AppColors.surface);
    final borderColor =
        isActionFilled && !isActionDisabled ? AppColors.primaryAction : AppColors.border;
    final textColor = isActionDisabled
        ? AppColors.textSecondary
        : (isActionFilled ? AppColors.onPrimary : AppColors.textPrimary);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.75.rem),
      child: Row(
        children: [
          UserAvatar(
            size: 2.75.rem, // 44 px
            initials: initials,
            photoUrl: photoUrl,
          ),
          SizedBox(width: 0.875.rem),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    fontSize: 0.75.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (extraLine != null && extraLine!.isNotEmpty)
                  Text(
                    extraLine!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 0.75.rem,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          if (actionLabel != null) ...[
            SizedBox(width: 0.5.rem),
            InkWell(
              onTap: isActionDisabled ? null : onActionTap,
              borderRadius: BorderRadius.circular(10.0),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 0.9375.rem,
                  vertical: 0.4375.rem,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  actionLabel!,
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
