import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/app_rem.dart';
import '../../features/home/models/home_feed_item.dart';
import 'app_place_quick_actions.dart';
import 'app_rating_badge.dart';
import 'app_tag_pill.dart';
import 'user_avatar.dart';

/// Tarjeta reutilizable de publicación/reseña (`Home`, `Detalle del lugar`, `Mi perfil`, `Clubes`).
class AppFeedPostCard extends StatefulWidget {
  final HomeFeedItem item;
  final VoidCallback onLikeTap;
  final VoidCallback? onBookmarkTap;
  final VoidCallback? onAddTap;
  final VoidCallback? onPlaceTap;
  final VoidCallback onCommentTap;
  final VoidCallback onShareTap;

  const AppFeedPostCard({
    super.key,
    required this.item,
    required this.onLikeTap,
    this.onBookmarkTap,
    this.onAddTap,
    this.onPlaceTap,
    required this.onCommentTap,
    required this.onShareTap,
  });

  @override
  State<AppFeedPostCard> createState() => _AppFeedPostCardState();
}

class _AppFeedPostCardState extends State<AppFeedPostCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Container(
      padding: EdgeInsets.all(1.0.rem),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: AppColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Cabecera: Avatar, título, AppRatingBadge y botón '+'
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserAvatar(
                size: 2.5.rem, // 40 px
                initials: item.authorInitials,
              ),
              SizedBox(width: 0.75.rem),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onPlaceTap,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${item.authorName} ${item.actionVerb} ${item.placeName}',
                        style: GoogleFonts.poppins(
                          fontSize: 0.875.rem, // 14 px
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (item.rating > 0) ...[
                        SizedBox(height: 0.25.rem),
                        AppRatingBadge(rating: item.rating),
                      ],
                    ],
                  ),
                ),
              ),
              if (widget.onAddTap != null)
                AppPlaceQuickActions(onAddVisitTap: widget.onAddTap),
            ],
          ),

          SizedBox(height: 0.75.rem),

          // 2. Ubicación
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 15,
                color: AppColors.textSecondary,
              ),
              SizedBox(width: 0.25.rem),
              Expanded(
                child: Text(
                  item.location,
                  style: GoogleFonts.poppins(
                    fontSize: 0.75.rem, // 12 px
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 0.625.rem),

          // 3. Tags
          Wrap(
            spacing: 0.375.rem,
            runSpacing: 0.375.rem,
            children: item.tags
                .map((tag) => AppTagPill(label: tag))
                .toList(),
          ),

          SizedBox(height: 0.75.rem),

          // 4. Activities
          RichText(
            text: TextSpan(
              style: GoogleFonts.poppins(
                fontSize: 0.8125.rem,
                color: AppColors.textPrimary,
              ),
              children: [
                const TextSpan(
                  text: 'Activities: ',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: item.activitiesText),
              ],
            ),
          ),

          SizedBox(height: 0.5.rem),

          // 5. Notas con See more / See less
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: RichText(
              maxLines: _isExpanded ? null : 2,
              overflow:
                  _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              text: TextSpan(
                style: GoogleFonts.poppins(
                  fontSize: 0.8125.rem, // 13 px
                  color: AppColors.textPrimary,
                  height: 1.4,
                ),
                children: [
                  const TextSpan(
                    text: 'Notes: ',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: '${item.notes} '),
                  TextSpan(
                    text: _isExpanded ? 'See less' : 'See more',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 0.75.rem),

          // 6. Galería horizontal de fotos
          SizedBox(
            height: 5.25.rem, // 84 px
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (_, _) => SizedBox(width: 0.5.rem),
              itemBuilder: (_, _) => Container(
                width: 7.75.rem, // 124 px
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ),

          SizedBox(height: 0.75.rem),

          // 7. Barra de interacción social + bookmark
          Row(
            children: [
              InkWell(
                onTap: widget.onLikeTap,
                borderRadius: BorderRadius.circular(8.0),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 0.25.rem),
                  child: Row(
                    children: [
                      Icon(
                        item.isLiked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        size: 20,
                        color: item.isLiked
                            ? AppColors.error
                            : AppColors.textPrimary,
                      ),
                      SizedBox(width: 0.375.rem),
                      Text(
                        '${item.likesCount}',
                        style: GoogleFonts.poppins(
                          fontSize: 0.8125.rem,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 1.0.rem),
              InkWell(
                onTap: widget.onCommentTap,
                borderRadius: BorderRadius.circular(8.0),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 0.25.rem),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 19,
                        color: AppColors.textPrimary,
                      ),
                      SizedBox(width: 0.375.rem),
                      Text(
                        '${item.commentsCount}',
                        style: GoogleFonts.poppins(
                          fontSize: 0.8125.rem,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 1.0.rem),
              InkWell(
                onTap: widget.onShareTap,
                borderRadius: BorderRadius.circular(8.0),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 0.25.rem),
                  child: const Icon(
                    Icons.ios_share_rounded,
                    size: 19,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const Spacer(),
              if (widget.onBookmarkTap != null)
                AppPlaceQuickActions(
                  isBookmarked: item.isBookmarked,
                  onBookmarkTap: widget.onBookmarkTap,
                ),
            ],
          ),

          SizedBox(height: 0.375.rem),

          // 8. Timestamp
          Text(
            item.timestampLabel,
            style: GoogleFonts.poppins(
              fontSize: 0.75.rem, // 12 px
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
