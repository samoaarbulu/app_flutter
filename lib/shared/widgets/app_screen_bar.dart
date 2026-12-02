import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';

/// AppBar interna estándar reutilizable (`← / ‹` + título centrado + acciones opcionales).
class AppScreenBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final VoidCallback? onBack;
  final bool showBack;
  final bool useChevron;
  final List<Widget>? actions;

  const AppScreenBar({
    super.key,
    this.title,
    this.onBack,
    this.showBack = true,
    this.useChevron = false,
    this.actions,
  });

  @override
  Size get preferredSize => const Size.fromHeight(52.0);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      leading: showBack
          ? IconButton(
              tooltip: 'Back',
              icon: Icon(
                useChevron
                    ? Icons.chevron_left_rounded
                    : Icons.arrow_back_rounded,
                color: AppColors.textPrimary,
                size: useChevron ? 28 : 22,
              ),
              onPressed: onBack ?? () => Navigator.of(context).maybePop(),
            )
          : null,
      title: title != null
          ? Text(
              title!,
              style: GoogleFonts.poppins(
                fontSize: 1.0625.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            )
          : null,
      actions: actions != null
          ? [
              ...actions!,
              SizedBox(width: 0.5.rem),
            ]
          : null,
    );
  }
}
