import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';

/// Acciones rápidas sobre un lugar: marcador de favoritos (`🔖`) y agregar visita (`⊕`).
/// Si solo se provee uno de los callbacks, renderiza únicamente ese botón.
class AppPlaceQuickActions extends StatelessWidget {
  final bool isBookmarked;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onAddVisitTap;
  final VoidCallback? onShareTap;

  const AppPlaceQuickActions({
    super.key,
    this.isBookmarked = false,
    this.onBookmarkTap,
    this.onAddVisitTap,
    this.onShareTap,
  });

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];

    if (onShareTap != null) {
      children.add(
        InkWell(
          onTap: onShareTap,
          borderRadius: BorderRadius.circular(8.0),
          child: Padding(
            padding: EdgeInsets.all(0.25.rem),
            child: const Icon(
              Icons.ios_share_rounded,
              size: 21,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      );
    }

    if (onBookmarkTap != null) {
      if (children.isNotEmpty) {
        children.add(SizedBox(width: 0.375.rem));
      }
      children.add(
        InkWell(
          onTap: onBookmarkTap,
          borderRadius: BorderRadius.circular(8.0),
          child: Padding(
            padding: EdgeInsets.all(0.25.rem),
            child: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              size: 21,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      );
    }

    if (onAddVisitTap != null) {
      if (children.isNotEmpty) {
        children.add(SizedBox(width: 0.375.rem));
      }
      children.add(
        IconButton(
          onPressed: onAddVisitTap,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          icon: const Icon(
            Icons.add_circle_outline_rounded,
            color: AppColors.textPrimary,
            size: 24,
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}
