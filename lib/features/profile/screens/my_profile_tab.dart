import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_feed_post_card.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../home/models/home_feed_item.dart';
import '../../home/widgets/add_favorite_sheet.dart';
import '../../home/widgets/add_visit_sheet.dart';
import '../../places/widgets/post_comments_sheet.dart';
import 'edit_profile_screen.dart';
import 'profile_settings_screens.dart';
import 'profile_social_screens.dart';

/// Vista principal de Mi Perfil (`07 Mi perfil/01.png` Activity y `02.png` Monthly summary).
class MyProfileTab extends StatefulWidget {
  final String userName;
  final String handle;
  final String initials;
  final PickedImage? customPhoto;
  final String? photoUrl;

  const MyProfileTab({
    super.key,
    required this.userName,
    required this.handle,
    required this.initials,
    this.customPhoto,
    this.photoUrl,
  });

  @override
  State<MyProfileTab> createState() => _MyProfileTabState();
}

class _MyProfileTabState extends State<MyProfileTab> {
  int _selectedSubTab = 0; // 0 = Activity, 1 = Monthly summary
  late String _displayName;
  late String _handle;
  String? _photoUrl;
  int _visitedCount = 36;
  int _favoritesCount = 18;
  Map<String, dynamic>? _monthlySummary;
  late List<HomeFeedItem> _myActivityItems;

  @override
  void initState() {
    super.initState();
    _displayName = widget.userName;
    _handle = widget.handle;
    _photoUrl = widget.photoUrl;
    _myActivityItems = [
      HomeFeedItem(
        id: 'profile_act_1',
        authorName: 'You',
        authorInitials: widget.initials,
        actionVerb: 'rated',
        placeName: 'Atlas Fitness',
        rating: 8.5,
        location: 'Jesús María, Lima, Peru',
        tags: const ['Fun', 'Great service', 'TOP classes'],
        notes:
            'I left feeling energized. The strength class had great pacing and motivating coaches.',
        activitiesText: 'Pilates, exercise',
        likesCount: 24,
        commentsCount: 12,
        timestampLabel: 'Yesterday 9:20 PM · 1 visit',
        category: 'All',
      ),
    ];
    if (CredsApiService.instance.hasSession) {
      _loadProfileCounters();
    }
  }

  Future<void> _loadProfileCounters() async {
    try {
      final results = await Future.wait([
        CredsApiService.instance.getUserRanking(),
        CredsApiService.instance.getFavorites(),
        CredsApiService.instance.getMonthlySummary(),
        CredsApiService.instance.getMyActivity(),
      ]);
      if (!mounted) return;
      final ranking = results[0] as CredsUserRankingResponse;
      final favs = results[1] as List<CredsFavoriteItem>;
      final summary = results[2] as Map<String, dynamic>;
      final activities = results[3] as List<Map<String, dynamic>>;
      setState(() {
        _visitedCount = ranking.items.length;
        _favoritesCount = favs.length;
        _monthlySummary = summary;
        if (activities.isNotEmpty) {
          _myActivityItems = activities
              .map(
                (a) => HomeFeedItem(
                  id: (a['id'] ?? '') as String,
                  authorName: _displayName,
                  authorInitials: widget.initials,
                  actionVerb: (a['type'] ?? 'visit') as String,
                  placeName: (a['placeName'] ?? 'Spot') as String,
                  rating: (a['score'] as num?)?.toDouble() ?? 8.5,
                  location: CredsApiService.instance.currentUser?.primaryCity ?? 'Miami',
                  tags: const <String>[],
                  notes: '',
                  activitiesText: '',
                  likesCount: 0,
                  commentsCount: 0,
                  timestampLabel: 'Recent',
                  category: 'All',
                ),
              )
              .toList();
        }
      });
    } on CredsApiException {
      // Conserva contadores de respaldo si está offline
    }
  }

  @override
  Widget build(BuildContext context) {
    final cleanHandle = _handle.replaceFirst(RegExp(r'^@+'), '');

    return Column(
      children: [
        // Top header bar: "My profile" + hamburger menu (Settings)
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.0.rem, 0.25.rem),
          child: Row(
            children: [
              const SizedBox(width: 40),
              Expanded(
                child: Text(
                  'My profile',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 1.0625.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Settings',
                icon: const Icon(
                  Icons.menu_rounded,
                  color: AppColors.textPrimary,
                  size: 24,
                ),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => SettingsScreen(
                      userName: _displayName,
                      handle: cleanHandle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 2.0.rem),
            children: [
              // 1. Avatar + Nombre + @handle · On Creds since 2024
              Row(
                children: [
                  UserAvatar(
                    size: 4.5.rem, // 72 px
                    initials: widget.initials,
                    customPhoto: widget.customPhoto,
                    photoUrl: _photoUrl ?? widget.photoUrl,
                  ),
                  SizedBox(width: 1.0.rem),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _displayName,
                          style: GoogleFonts.poppins(
                            fontSize: 1.375.rem,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 0.125.rem),
                        Text(
                          '@$cleanHandle · On Creds since 2024',
                          style: GoogleFonts.poppins(
                            fontSize: 0.75.rem,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              SizedBox(height: 1.25.rem),

              // 2. Stats row: 248 Followers | 180 Following | #128 Creds ranking
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8.0),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              const FollowersFollowingScreen(initialTab: 0),
                        ),
                      ),
                      child: const _StatColumn(
                        value: '248',
                        label: 'Followers',
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8.0),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              const FollowersFollowingScreen(initialTab: 1),
                        ),
                      ),
                      child: const _StatColumn(
                        value: '180',
                        label: 'Following',
                      ),
                    ),
                  ),
                  const Expanded(
                    child: _StatColumn(
                      value: '#128',
                      label: 'Creds ranking',
                    ),
                  ),
                ],
              ),

              SizedBox(height: 1.125.rem),

              // 3. Edit profile | Share profile
              Row(
                children: [
                  Expanded(
                    child: _OutlinedHeaderButton(
                      label: 'Edit profile',
                      onTap: () async {
                        final updatedName =
                            await Navigator.of(context).push<String>(
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(
                              initialName: _displayName,
                              initialUsername: cleanHandle,
                              initials: widget.initials,
                              photoUrl: _photoUrl ?? widget.photoUrl,
                            ),
                          ),
                        );
                        if (!mounted) return;
                        final apiUser = CredsApiService.instance.currentUser;
                        setState(() {
                          if (updatedName != null && updatedName.isNotEmpty) {
                            _displayName = updatedName;
                          } else if (apiUser != null) {
                            _displayName = apiUser.displayName;
                          }
                          if (apiUser?.username?.isNotEmpty == true) {
                            _handle = apiUser!.username!;
                          }
                          if (apiUser != null) {
                            _photoUrl = apiUser.avatarUrl;
                          }
                        });
                      },
                    ),
                  ),
                  SizedBox(width: 0.625.rem),
                  Expanded(
                    child: _OutlinedHeaderButton(
                      label: 'Share profile',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ShareProfileScreen(
                            userName: _displayName,
                            handle: cleanHandle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 0.875.rem),

              // 4. Places visited & Favorite places
              _QuickNavRow(
                icon: Icons.check_rounded,
                label: 'Places visited',
                count: '$_visitedCount',
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          const ProfilePlacesScreen(isFavorites: false),
                    ),
                  );
                  if (CredsApiService.instance.hasSession) {
                    _loadProfileCounters();
                  }
                },
              ),
              SizedBox(height: 0.5.rem),
              _QuickNavRow(
                icon: Icons.favorite_border_rounded,
                label: 'Favorite places',
                count: '$_favoritesCount',
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          const ProfilePlacesScreen(isFavorites: true),
                    ),
                  );
                  if (CredsApiService.instance.hasSession) {
                    _loadProfileCounters();
                  }
                },
              ),

              SizedBox(height: 1.125.rem),

              // 5. Segmented control: Activity | Monthly summary
              Container(
                padding: EdgeInsets.all(0.25.rem),
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _SegmentPill(
                        label: 'Activity',
                        isSelected: _selectedSubTab == 0,
                        onTap: () => setState(() => _selectedSubTab = 0),
                      ),
                    ),
                    SizedBox(width: 0.375.rem),
                    Expanded(
                      child: _SegmentPill(
                        label: 'Monthly summary',
                        isSelected: _selectedSubTab == 1,
                        onTap: () => setState(() => _selectedSubTab = 1),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 1.0.rem),

              if (_selectedSubTab == 0)
                ..._myActivityItems.map(
                  (item) => Padding(
                    padding: EdgeInsets.only(bottom: 1.0.rem),
                    child: AppFeedPostCard(
                      item: item,
                      onLikeTap: () {
                        setState(() {
                          _myActivityItems = _myActivityItems.map((it) {
                            if (it.id != item.id) return it;
                            final next = !it.isLiked;
                            return it.copyWith(
                              isLiked: next,
                              likesCount:
                                  next ? it.likesCount + 1 : it.likesCount - 1,
                            );
                          }).toList();
                        });
                      },
                      onBookmarkTap: () async {
                        final res = await AddFavoriteSheet.show(
                          context,
                          placeName: item.placeName,
                          placeCategory: 'Gym',
                          fullLocation: item.location,
                          isEditing: item.isBookmarked,
                        );
                        if (res != null && mounted) {
                          setState(() {
                            _myActivityItems = _myActivityItems.map((it) {
                              if (it.id != item.id) return it;
                              return it.copyWith(isBookmarked: !res.removed);
                            }).toList();
                          });
                        }
                      },
                      onAddTap: () => AddVisitSheet.show(
                        context,
                        placeName: item.placeName,
                        placeSubtitle: 'Gym · Jesús María',
                        fullLocation: item.location,
                      ),
                      onCommentTap: () => PostCommentsSheet.show(
                        context,
                        item: item,
                        currentUserInitials: widget.initials,
                        currentUserName: _displayName,
                      ),
                      onShareTap: () =>
                          AppFeedback.showSuccess(context, 'Activity shared'),
                    ),
                  ),
                )
              else
                _buildMonthlySummary(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlySummary() {
    final monthLabel = (_monthlySummary?['month'] as String?) ?? 'November 2026';
    final topPlace = (_monthlySummary?['topPlaceName'] as String?) ?? 'Jesús María';
    final visitsCount = (_monthlySummary?['visitsThisMonth'] as num?)?.toInt() ?? 12;
    final rankedCount = (_monthlySummary?['newPlacesRanked'] as num?)?.toInt() ?? 7;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          monthLabel,
          style: GoogleFonts.poppins(
            fontSize: 1.0.rem,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 0.75.rem),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: 1.25.rem,
            vertical: 1.375.rem,
          ),
          decoration: BoxDecoration(
            color: AppColors.inputSurface,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Column(
            children: [
              Text(
                'Your top spot',
                style: GoogleFonts.poppins(
                  fontSize: 0.75.rem,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: 0.25.rem),
              Text(
                topPlace,
                style: GoogleFonts.poppins(
                  fontSize: 1.375.rem,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 0.25.rem),
              Text(
                '$rankedCount ranked · $visitsCount visits this month',
                style: GoogleFonts.poppins(
                  fontSize: 0.75.rem,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 0.75.rem),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.all(1.125.rem),
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '12',
                      style: GoogleFonts.poppins(
                        fontSize: 1.5.rem,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.25.rem),
                    Text(
                      'Visits this month',
                      style: GoogleFonts.poppins(
                        fontSize: 0.75.rem,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 0.75.rem),
            Expanded(
              child: Container(
                padding: EdgeInsets.all(1.125.rem),
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '7',
                      style: GoogleFonts.poppins(
                        fontSize: 1.5.rem,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.25.rem),
                    Text(
                      'Recommendations answered',
                      style: GoogleFonts.poppins(
                        fontSize: 0.75.rem,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;

  const _StatColumn({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.25.rem),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 1.125.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 0.75.rem,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OutlinedHeaderButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _OutlinedHeaderButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 0.6875.rem),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 0.8125.rem,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickNavRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String count;
  final VoidCallback onTap;

  const _QuickNavRow({
    required this.icon,
    required this.label,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 0.875.rem,
          vertical: 0.75.rem,
        ),
        decoration: BoxDecoration(
          color: AppColors.inputSurface,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: AppColors.textPrimary),
            SizedBox(width: 0.625.rem),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 0.8125.rem,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(
              count,
              style: GoogleFonts.poppins(
                fontSize: 0.8125.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(width: 0.25.rem),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SegmentPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.0),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 0.625.rem),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAction : AppColors.surface,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(
            color: isSelected ? AppColors.primaryAction : AppColors.border,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 0.8125.rem,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.onPrimary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
