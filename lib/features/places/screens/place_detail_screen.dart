import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_action_row.dart';
import '../../../shared/widgets/app_dual_score_box.dart';
import '../../../shared/widgets/app_feed_post_card.dart';
import '../../../shared/widgets/app_place_quick_actions.dart';
import '../../../shared/widgets/app_rating_badge.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_tag_pill.dart';
import '../../home/models/home_feed_item.dart';
import '../../home/widgets/add_favorite_sheet.dart';
import '../../home/widgets/add_visit_sheet.dart';
import '../widgets/post_comments_sheet.dart';
import '../widgets/report_place_sheet.dart';

/// Pantalla de Detalle del Lugar (`06 Detalle del lugar/01.png` y `02.png`).
class PlaceDetailScreen extends StatefulWidget {
  final String? placeId;
  final String placeName;
  final String categorySubtitle;
  final String location;
  final double overallRating;
  final double friendsRating;
  final bool initiallyBookmarked;

  const PlaceDetailScreen({
    super.key,
    this.placeId,
    required this.placeName,
    this.categorySubtitle = 'Gym · Pilates · Functional training',
    this.location = 'Jesús María, Lima',
    this.overallRating = 8.6,
    this.friendsRating = 8.8,
    this.initiallyBookmarked = false,
  });

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  late bool _isBookmarked;
  late double _overallRating;
  late double _friendsRating;
  String _notes = '';
  List<String> _activities = const [];
  final List<PickedImage> _photos = [];

  late HomeFeedItem _friendReview;

  @override
  void initState() {
    super.initState();
    _isBookmarked = widget.initiallyBookmarked;
    _overallRating = widget.overallRating;
    _friendsRating = widget.friendsRating;
    _friendReview = HomeFeedItem(
      id: 'place_review_1',
      authorName: 'Alison Ferrera',
      authorInitials: 'AF',
      actionVerb: 'ranked',
      placeName: widget.placeName,
      rating: 8.5,
      location: widget.location,
      tags: const ['Fun', 'Great service', 'TOP classes'],
      notes: 'I left feeling energized. The strength class was super dynamic and the coaches paid attention to form.',
      activitiesText: 'Pilates, exercise',
      likesCount: 24,
      commentsCount: 12,
      timestampLabel: 'November 8',
      category: 'Following',
    );
    if (widget.placeId != null && CredsApiService.instance.hasSession) {
      _loadPlaceDetail();
    }
  }

  Future<void> _loadPlaceDetail() async {
    try {
      final detail = await CredsApiService.instance.getPlaceDetail(widget.placeId!);
      if (!mounted) return;
      final overall = (detail['overallRating'] as num?)?.toDouble();
      final friends = (detail['friendsRating'] as num?)?.toDouble();
      final reviews = (detail['recentReviews'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          const <Map<String, dynamic>>[];

      setState(() {
        if (overall != null) _overallRating = overall;
        if (friends != null) _friendsRating = friends;
        _isBookmarked = detail['isSavedByMe'] == true;
        if (reviews.isNotEmpty) {
          final r = reviews.first;
          final name = (r['displayName'] ?? 'CREDS User') as String;
          _friendReview = HomeFeedItem(
            id: (r['id'] ?? 'place_review_1') as String,
            authorName: name,
            authorInitials: name.isNotEmpty ? name[0].toUpperCase() : 'C',
            actionVerb: 'ranked',
            placeName: widget.placeName,
            rating: (r['score'] as num?)?.toDouble() ?? _overallRating,
            location: widget.location,
            tags: const <String>[],
            notes: (r['notes'] as String?) ?? '',
            activitiesText: widget.categorySubtitle,
            likesCount: 0,
            commentsCount: 0,
            timestampLabel: 'Recent',
            category: 'Following',
          );
        }
      });
    } catch (_) {
      // Mantiene datos iniciales si está offline
    }
  }

  Future<void> _handleBookmark() async {
    final result = await AddFavoriteSheet.show(
      context,
      placeId: widget.placeId,
      placeName: widget.placeName,
      placeCategory: widget.categorySubtitle.split('·').first.trim(),
      fullLocation: widget.location,
      isEditing: _isBookmarked,
    );
    if (result == null || !mounted) return;
    setState(() => _isBookmarked = !result.removed);
    AppFeedback.showSuccess(
      context,
      result.removed
          ? '${widget.placeName} removed from favorites'
          : '${widget.placeName} saved to ${result.listName}',
    );
  }

  Future<void> _handleAddVisit() async {
    final result = await AddVisitSheet.show(
      context,
      placeId: widget.placeId,
      placeName: widget.placeName,
      placeSubtitle:
          '${widget.categorySubtitle.split('·').first.trim()} · ${widget.location.split(',').first.trim()}',
      fullLocation: widget.location,
    );
    if (result == null || !mounted) return;
    setState(() {
      if (result.notes.isNotEmpty) _notes = result.notes;
      if (result.activities.isNotEmpty) _activities = result.activities;
      if (result.photos.isNotEmpty) {
        _photos
          ..clear()
          ..addAll(result.photos);
      }
    });
    AppFeedback.showSuccess(context, 'Visit added for ${widget.placeName}');
  }

  Future<void> _editQuickNotes() async {
    final controller = TextEditingController(text: _notes);
    final saved = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          1.5.rem,
          1.0.rem,
          1.5.rem,
          MediaQuery.of(ctx).viewInsets.bottom + 1.5.rem,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add notes',
                  style: GoogleFonts.poppins(
                    fontSize: 1.0.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(ctx).pop(controller.text.trim()),
                  child: Text(
                    'Done',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 0.5.rem),
            Container(
              height: 8.0.rem,
              padding: EdgeInsets.all(0.875.rem),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14.0),
                border: Border.all(color: AppColors.border),
              ),
              child: TextField(
                controller: controller,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: 'What should your friends know?',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    color: AppColors.textSecondary,
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (saved != null && mounted) {
      setState(() => _notes = saved);
      if (widget.placeId != null && CredsApiService.instance.hasSession) {
        try {
          final visits = await CredsApiService.instance.getMyVisits();
          final match = visits
              .where((v) => v['placeId'] == widget.placeId)
              .firstOrNull;
          final visitId = match?['id'] as String?;
          if (visitId != null) {
            await CredsApiService.instance.updateVisit(
              visitId: visitId,
              notes: saved,
            );
          }
        } catch (_) {}
      }
    }
  }

  Future<void> _pickPhoto() async {
    final picked = await MediaService.instance.pickImageFromGallery();
    if (!mounted) return;
    if (picked != null) {
      setState(() => _photos.add(picked));
    } else {
      AppFeedback.show(context, 'No photo selected');
    }
  }

  @override
  Widget build(BuildContext context) {
    const externalChips = ['Call', 'Hours', 'Google Maps ↗', 'Web ↗'];
    const similarPlaces = [
      (
        name: 'Lucas Fitness',
        rating: 8.5,
        subtitle: 'Gym · Pilates · Functional',
      ),
      (name: 'Studio Flow', rating: 8.8, subtitle: 'Pilates · Yoga · Barre'),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(
        actions: [
          IconButton(
            tooltip: 'More options',
            icon: const Icon(
              Icons.more_horiz_rounded,
              color: AppColors.textPrimary,
              size: 24,
            ),
            onPressed: () =>
                ReportPlaceSheet.show(context, placeId: widget.placeId, placeName: widget.placeName),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 2.0.rem),
        children: [
          // 1. Cabecera del lugar + Share / Bookmark / Add visit
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  widget.placeName,
                  style: GoogleFonts.poppins(
                    fontSize: 1.5.rem, // 24 px
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              AppPlaceQuickActions(
                isBookmarked: _isBookmarked,
                onShareTap: () {
                  Clipboard.setData(
                    ClipboardData(
                      text: '${widget.placeName} on Creds (${widget.location})',
                    ),
                  );
                  AppFeedback.showSuccess(context, 'Place link copied');
                },
                onBookmarkTap: _handleBookmark,
                onAddVisitTap: _handleAddVisit,
              ),
            ],
          ),
          SizedBox(height: 0.375.rem),
          Text(
            widget.categorySubtitle,
            style: GoogleFonts.poppins(
              fontSize: 0.8125.rem,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 0.125.rem),
          Text(
            '${widget.location} · 3 km',
            style: GoogleFonts.poppins(
              fontSize: 0.8125.rem,
              color: AppColors.textSecondary,
            ),
          ),

          SizedBox(height: 0.875.rem),

          // 2. Chips externos: Call | Hours | Google Maps ↗ | Web ↗
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: externalChips
                  .map(
                    (chip) => Padding(
                      padding: EdgeInsets.only(right: 0.5.rem),
                      child: InkWell(
                        onTap: () =>
                            AppFeedback.show(context, '$chip coming soon'),
                        borderRadius: BorderRadius.circular(10.0),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 0.875.rem,
                            vertical: 0.5.rem,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            chip,
                            style: GoogleFonts.poppins(
                              fontSize: 0.75.rem,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          SizedBox(height: 0.875.rem),

          // 3. AppDualScoreBox (Overall rating | Friends' rating)
          AppDualScoreBox(
            leftScore: _overallRating,
            leftTitle: 'Overall rating',
            leftSubtitle: '(500 ratings)',
            rightScore: _friendsRating,
            rightTitle: 'Friends’ rating',
            rightSubtitle: '(10 ratings)',
          ),

          SizedBox(height: 0.625.rem),

          // 4. Match % pill bar
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 1.0.rem,
              vertical: 0.625.rem,
            ),
            decoration: BoxDecoration(
              color: AppColors.inputSurface,
              borderRadius: BorderRadius.circular(12.0),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'For you · Strength & Pilates',
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '100%',
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 0.625.rem),

          // 5. Social proof
          Row(
            children: [
              Container(
                width: 1.375.rem,
                height: 1.375.rem,
                decoration: const BoxDecoration(
                  color: AppColors.badgeSurface,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 0.5.rem),
              Text(
                '2 friends saved this place',
                style: GoogleFonts.poppins(
                  fontSize: 0.75.rem,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          SizedBox(height: 1.25.rem),

          // 6. Place & friends' photos
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Place & friends’ photos',
                style: GoogleFonts.poppins(
                  fontSize: 0.9375.rem,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'See more',
                style: GoogleFonts.poppins(
                  fontSize: 0.8125.rem,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.625.rem),
          SizedBox(
            height: 5.5.rem,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (_, _) => SizedBox(width: 0.5.rem),
              itemBuilder: (_, _) => Container(
                width: 7.5.rem,
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(14.0),
                  border: Border.all(color: AppColors.border),
                ),
              ),
            ),
          ),

          SizedBox(height: 1.0.rem),

          // 7. Quick Action Rows (reutilizando AppActionRow del Grupo 1)
          AppActionRow(
            icon: Icons.article_outlined,
            label: 'Add notes',
            onTap: _editQuickNotes,
            preview: _notes.isNotEmpty
                ? Text(
                    _notes,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 0.75.rem,
                      color: AppColors.textSecondary,
                    ),
                  )
                : null,
          ),
          AppActionRow(
            icon: Icons.fitness_center_outlined,
            label: 'Add activities',
            onTap: _handleAddVisit,
            preview: _activities.isNotEmpty
                ? Wrap(
                    spacing: 0.375.rem,
                    runSpacing: 0.375.rem,
                    children: _activities
                        .map((act) => AppTagPill(label: act, dense: true))
                        .toList(),
                  )
                : null,
          ),
          AppActionRow(
            icon: Icons.camera_alt_outlined,
            label: 'Add photos',
            onTap: _pickPhoto,
            preview: _photos.isNotEmpty
                ? SizedBox(
                    height: 3.75.rem,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _photos.length,
                      separatorBuilder: (_, _) => SizedBox(width: 0.5.rem),
                      itemBuilder: (_, idx) => ClipRRect(
                        borderRadius: BorderRadius.circular(10.0),
                        child: Image.memory(
                          _photos[idx].bytes,
                          width: 3.75.rem,
                          height: 3.75.rem,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  )
                : null,
          ),

          SizedBox(height: 1.25.rem),

          // 8. Friends' reviews (reutilizando AppFeedPostCard del Grupo 1)
          Row(
            children: [
              const Icon(
                Icons.groups_outlined,
                size: 18,
                color: AppColors.textPrimary,
              ),
              SizedBox(width: 0.375.rem),
              Expanded(
                child: Text(
                  'Friends’ reviews',
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                'See all',
                style: GoogleFonts.poppins(
                  fontSize: 0.8125.rem,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.625.rem),
          AppFeedPostCard(
            item: _friendReview,
            onLikeTap: () async {
              final next = !_friendReview.isLiked;
              setState(() {
                _friendReview = _friendReview.copyWith(
                  isLiked: next,
                  likesCount: next
                      ? _friendReview.likesCount + 1
                      : _friendReview.likesCount - 1,
                );
              });
              if (!CredsApiService.instance.hasSession) return;
              try {
                if (next) {
                  await CredsApiService.instance.likeFeedItem(
                    targetType: _friendReview.targetType,
                    targetId: _friendReview.id,
                  );
                } else {
                  await CredsApiService.instance.unlikeFeedItem(
                    targetType: _friendReview.targetType,
                    targetId: _friendReview.id,
                  );
                }
              } on CredsApiException {
                // Mantiene estado optimista en modo demo/offline
              }
            },
            onCommentTap: () async {
              final added = await PostCommentsSheet.show(
                context,
                item: _friendReview,
              );
              if (added > 0 && mounted) {
                setState(() {
                  _friendReview = _friendReview.copyWith(
                    commentsCount: _friendReview.commentsCount + added,
                  );
                });
              }
            },
            onShareTap: () => AppFeedback.showSuccess(context, 'Review shared'),
          ),

          SizedBox(height: 1.5.rem),

          // 9. Similar places (reutilizando AppRatingBadge + AppPlaceQuickActions)
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 17,
                color: AppColors.textPrimary,
              ),
              SizedBox(width: 0.375.rem),
              Text(
                'Similar places',
                style: GoogleFonts.poppins(
                  fontSize: 0.875.rem,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.625.rem),
          Row(
            children: similarPlaces
                .map(
                  (similar) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: similar == similarPlaces.first ? 0.625.rem : 0,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16.0),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PlaceDetailScreen(
                              placeName: similar.name,
                              categorySubtitle: similar.subtitle,
                              location: widget.location,
                            ),
                          ),
                        ),
                        child: Container(
                          padding: EdgeInsets.all(0.75.rem),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(16.0),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 5.0.rem,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: AppColors.inputSurface,
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                              ),
                              SizedBox(height: 0.625.rem),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      similar.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.poppins(
                                        fontSize: 0.8125.rem,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  AppRatingBadge(rating: similar.rating),
                                ],
                              ),
                              SizedBox(height: 0.25.rem),
                              Text(
                                similar.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 0.6875.rem,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              SizedBox(height: 0.5.rem),
                              Align(
                                alignment: Alignment.centerRight,
                                child: AppPlaceQuickActions(
                                  onBookmarkTap: () => AppFeedback.showSuccess(
                                    context,
                                    '${similar.name} saved to favorites',
                                  ),
                                  onAddVisitTap: () => AddVisitSheet.show(
                                    context,
                                    placeName: similar.name,
                                    placeSubtitle: similar.subtitle,
                                    fullLocation: widget.location,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
