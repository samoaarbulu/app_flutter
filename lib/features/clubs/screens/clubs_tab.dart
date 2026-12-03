import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_action_row.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_dual_score_box.dart';
import '../../../shared/widgets/app_feed_post_card.dart';
import '../../../shared/widgets/app_filter_chips.dart';
import '../../../shared/widgets/app_place_quick_actions.dart';
import '../../../shared/widgets/app_rating_badge.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/app_surface_field.dart';
import '../../../shared/widgets/app_tag_pill.dart';
import '../../../shared/widgets/app_user_action_tile.dart';
import '../../home/models/home_feed_item.dart';
import '../../places/widgets/post_comments_sheet.dart';
import '../../profile/screens/create_club_wizard_screen.dart';
import 'club_events_screens.dart';

enum ClubRole { nonMember, member, admin }

class ClubModel {
  final String id;
  final String initials;
  final String name;
  final String description;
  final String category;
  final String area;
  final int membersCount;
  final double averageRating;
  final double friendsRating;
  final List<String> tags;
  final ClubRole role;
  final List<ClubEventModel> events;

  const ClubModel({
    required this.id,
    required this.initials,
    required this.name,
    required this.description,
    required this.category,
    required this.area,
    required this.membersCount,
    required this.averageRating,
    required this.friendsRating,
    required this.tags,
    required this.role,
    required this.events,
  });

  ClubModel copyWith({
    String? name,
    String? description,
    String? category,
    String? area,
    int? membersCount,
    ClubRole? role,
    List<ClubEventModel>? events,
  }) {
    return ClubModel(
      id: id,
      initials: initials,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      area: area ?? this.area,
      membersCount: membersCount ?? this.membersCount,
      averageRating: averageRating,
      friendsRating: friendsRating,
      tags: tags,
      role: role ?? this.role,
      events: events ?? this.events,
    );
  }
}

/// Pestaña principal `09 Mis clubes` (`01.png` Search for clubs y `07.png` My Clubs).
class ClubsTab extends StatefulWidget {
  final String currentUserName;
  final String currentUserInitials;

  const ClubsTab({
    super.key,
    this.currentUserName = 'Ana Torres',
    this.currentUserInitials = 'AT',
  });

  @override
  State<ClubsTab> createState() => _ClubsTabState();
}

class _ClubsTabState extends State<ClubsTab> {
  static const List<String> _categories = [
    'All',
    'Strength',
    'Running',
    'Yoga',
  ];

  final TextEditingController _searchController = TextEditingController();
  int _modeIndex = 0; // 0: Search for clubs, 1: My Clubs
  String _selectedCategory = 'All';

  late ClubModel _foundedClub;
  late List<ClubModel> _discoverClubs;

  @override
  void initState() {
    super.initState();
    _foundedClub = const ClubModel(
      id: 'club_creds_move',
      initials: 'CM',
      name: 'Creds on the Move',
      description:
          'Weekly hybrid sessions, social 5K runs and recovery mornings across Lima.',
      category: 'Running',
      area: 'Jesús María, Lima',
      membersCount: 24,
      averageRating: 8.8,
      friendsRating: 9.0,
      tags: ['Running', 'Strength', 'Community'],
      role: ClubRole.admin,
      events: [
        ClubEventModel(
          id: 'ev_cm_1',
          title: 'Sunrise 5K & Coffee',
          description: 'Easy social pace around Campo de Marte.',
          activity: 'Running',
          dateLabel: 'Sat, Nov 30',
          timeRangeLabel: '07:30 AM – 09:00 AM',
          locationLabel: 'Campo de Marte · Jesús María, Lima',
          attendeesCount: 19,
          isRegistered: true,
        ),
        ClubEventModel(
          id: 'ev_cm_past',
          title: 'Mobility & Ice Plunge',
          description: 'Guided breathwork and recovery session.',
          activity: 'Yoga',
          dateLabel: 'Sat, Nov 16',
          timeRangeLabel: '09:00 AM – 10:30 AM',
          locationLabel: 'Estudio Flow · Jesús María, Lima',
          attendeesCount: 14,
          isPast: true,
        ),
      ],
    );

    _discoverClubs = [
      const ClubModel(
        id: 'club_pause_move',
        initials: 'PM',
        name: 'Pause and Movement',
        description:
            'Strength, mindful mobility and functional group workouts for all levels.',
        category: 'Strength',
        area: 'Jesús María, Lima',
        membersCount: 32,
        averageRating: 8.8,
        friendsRating: 9.0,
        tags: ['Strength', 'Motivation'],
        role: ClubRole.nonMember,
        events: [
          ClubEventModel(
            id: 'ev_pm_1',
            title: 'Full Body Kettlebell Flow',
            description: '45-minute strength block + 15-minute cooldown.',
            activity: 'Strength',
            dateLabel: 'Sun, Dec 1',
            timeRangeLabel: '09:00 AM – 10:15 AM',
            locationLabel: 'Atlas Fitness · Jesús María, Lima',
            attendeesCount: 16,
          ),
        ],
      ),
      const ClubModel(
        id: 'club_runners_jm',
        initials: 'RJ',
        name: 'Runners Jesús María',
        description:
            'Tuesday track intervals and Saturday long runs starting at Campo de Marte.',
        category: 'Running',
        area: 'Jesús María, Lima',
        membersCount: 48,
        averageRating: 9.4,
        friendsRating: 9.6,
        tags: ['Running', '5K & 10K'],
        role: ClubRole.member,
        events: [
          ClubEventModel(
            id: 'ev_rj_1',
            title: 'Tempo Tuesday 6K',
            description: 'Warm-up drills + 6K paced groups.',
            activity: 'Running',
            dateLabel: 'Tue, Dec 3',
            timeRangeLabel: '06:30 AM – 07:45 AM',
            locationLabel: 'Campo de Marte · Jesús María, Lima',
            attendeesCount: 28,
          ),
        ],
      ),
      const ClubModel(
        id: 'club_yoga_dawn',
        initials: 'YA',
        name: 'Yoga al Amanecer',
        description:
            'Outdoor vinyasa, breathwork and soundbath sessions in green parks.',
        category: 'Yoga',
        area: 'San Isidro, Lima',
        membersCount: 26,
        averageRating: 9.1,
        friendsRating: 9.2,
        tags: ['Yoga', 'Breathwork'],
        role: ClubRole.member,
        events: [
          ClubEventModel(
            id: 'ev_ya_1',
            title: 'Park Vinyasa & Soundbath',
            description: 'Bring your own mat and water bottle.',
            activity: 'Yoga',
            dateLabel: 'Sat, Dec 7',
            timeRangeLabel: '08:00 AM – 09:30 AM',
            locationLabel: 'Parque El Olivar · San Isidro, Lima',
            attendeesCount: 21,
          ),
        ],
      ),
    ];
    if (CredsApiService.instance.hasSession) {
      _loadClubsFromBackend();
    }
  }

  Future<void> _loadClubsFromBackend() async {
    try {
      final res = await CredsApiService.instance.getClubs(mode: 'discover');
      final items = (res['items'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          const <Map<String, dynamic>>[];
      if (!mounted || items.isEmpty) return;
      setState(() {
        _discoverClubs = items
            .map(
              (c) => ClubModel(
                id: (c['id'] ?? '') as String,
                initials: (c['initials'] ?? 'CLB') as String,
                name: (c['name'] ?? 'Club') as String,
                description: (c['description'] ?? '') as String,
                category: (c['category'] ?? 'Gym') as String,
                area: (c['areaLabel'] ?? 'Miami') as String,
                membersCount: (c['membersCount'] as num?)?.toInt() ?? 1,
                averageRating: 8.8,
                friendsRating: 9.0,
                tags: ((c['tags'] as List?) ?? const []).map((e) => e.toString()).toList(),
                role: c['isMember'] == true ? ClubRole.member : ClubRole.nonMember,
                events: const <ClubEventModel>[],
              ),
            )
            .toList();
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openClubDetail(ClubModel club, {required bool isFounded}) async {
    final updated = await Navigator.of(context).push<ClubModel>(
      MaterialPageRoute(
        builder: (_) => ClubDetailScreen(
          club: club,
          currentUserName: widget.currentUserName,
          currentUserInitials: widget.currentUserInitials,
        ),
      ),
    );
    if (updated == null || !mounted) return;
    setState(() {
      if (isFounded) {
        _foundedClub = updated;
      } else {
        _discoverClubs = _discoverClubs
            .map((c) => c.id == updated.id ? updated : c)
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 0.75.rem),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Clubs',
                style: GoogleFonts.poppins(
                  fontSize: 1.5.rem,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 0.75.rem),
              Container(
                padding: EdgeInsets.all(0.25.rem),
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(14.0),
                ),
                child: Row(
                  children: [
                    _buildTopTab(index: 0, label: 'Search for clubs'),
                    _buildTopTab(index: 1, label: 'My Clubs'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _modeIndex == 0
              ? _buildSearchForClubsView()
              : _buildMyClubsView(),
        ),
      ],
    );
  }

  Widget _buildTopTab({required int index, required String label}) {
    final active = _modeIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _modeIndex = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(vertical: 0.625.rem),
          decoration: BoxDecoration(
            color: active ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(11.0),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 0.8125.rem,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                color: active ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchForClubsView() {
    final query = _searchController.text.trim().toLowerCase();
    final visible = _discoverClubs.where((club) {
      final matchesCat =
          _selectedCategory == 'All' || club.category == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          club.name.toLowerCase().contains(query) ||
          club.category.toLowerCase().contains(query);
      return matchesCat && matchesQuery;
    }).toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
      children: [
        AppSearchBar(
          controller: _searchController,
          hintText: 'Search by name or activity',
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(height: 0.75.rem),
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 16,
              color: AppColors.textSecondary,
            ),
            SizedBox(width: 0.25.rem),
            Text(
              'Jesús María, Lima · Near You',
              style: GoogleFonts.poppins(
                fontSize: 0.75.rem,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: 0.75.rem),
        AppFilterChips(
          options: _categories,
          selected: _selectedCategory,
          onSelected: (cat) => setState(() => _selectedCategory = cat),
        ),
        SizedBox(height: 1.0.rem),
        ...visible.map((club) {
          final isMember = club.role != ClubRole.nonMember;
          return Padding(
            padding: EdgeInsets.only(bottom: 0.875.rem),
            child: InkWell(
              onTap: () => _openClubDetail(club, isFounded: false),
              borderRadius: BorderRadius.circular(16.0),
              child: Container(
                padding: EdgeInsets.all(1.0.rem),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _ClubSquareAvatar(initials: club.initials),
                        SizedBox(width: 0.75.rem),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                club.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 0.9375.rem,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                '${club.membersCount} members · ${club.area}',
                                style: GoogleFonts.poppins(
                                  fontSize: 0.75.rem,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AppRatingBadge(rating: club.averageRating),
                        SizedBox(width: 0.25.rem),
                        AppPlaceQuickActions(
                          onShareTap: () =>
                              AppFeedback.show(context, 'Club link copied'),
                        ),
                      ],
                    ),
                    SizedBox(height: 0.75.rem),
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 0.375.rem,
                            runSpacing: 0.375.rem,
                            children: club.tags
                                .map((t) => AppTagPill(label: t, dense: true))
                                .toList(),
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              _discoverClubs = _discoverClubs.map((c) {
                                if (c.id != club.id) return c;
                                final nextRole = c.role == ClubRole.nonMember
                                    ? ClubRole.member
                                    : ClubRole.nonMember;
                                return c.copyWith(
                                  role: nextRole,
                                  membersCount: nextRole == ClubRole.member
                                      ? c.membersCount + 1
                                      : c.membersCount - 1,
                                );
                              }).toList();
                            });
                          },
                          borderRadius: BorderRadius.circular(10.0),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 1.0.rem,
                              vertical: 0.4375.rem,
                            ),
                            decoration: BoxDecoration(
                              color: isMember
                                  ? AppColors.surface
                                  : AppColors.primaryAction,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(
                                color: isMember
                                    ? AppColors.border
                                    : AppColors.primaryAction,
                              ),
                            ),
                            child: Text(
                              isMember ? 'Member' : 'Join',
                              style: GoogleFonts.poppins(
                                fontSize: 0.8125.rem,
                                fontWeight: FontWeight.w600,
                                color: isMember
                                    ? AppColors.textPrimary
                                    : AppColors.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMyClubsView() {
    final memberClubs = _discoverClubs
        .where((c) => c.role != ClubRole.nonMember)
        .toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
      children: [
        Text(
          'Club founded',
          style: GoogleFonts.poppins(
            fontSize: 1.0.rem,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 0.625.rem),
        Container(
          padding: EdgeInsets.all(1.125.rem),
          decoration: BoxDecoration(
            color: AppColors.inputSurface,
            borderRadius: BorderRadius.circular(18.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _ClubSquareAvatar(
                    initials: _foundedClub.initials,
                    dark: true,
                  ),
                  SizedBox(width: 0.75.rem),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _foundedClub.name,
                          style: GoogleFonts.poppins(
                            fontSize: 1.0.rem,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Founder · ${_foundedClub.membersCount} members · ${_foundedClub.area}',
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
              SizedBox(height: 0.875.rem),
              AppButton(
                text: 'View club',
                onPressed: () =>
                    _openClubDetail(_foundedClub, isFounded: true),
              ),
            ],
          ),
        ),
        SizedBox(height: 1.5.rem),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Your clubs',
              style: GoogleFonts.poppins(
                fontSize: 1.0.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${memberClubs.length} clubs',
              style: GoogleFonts.poppins(
                fontSize: 0.8125.rem,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        SizedBox(height: 0.75.rem),
        ...memberClubs.map(
          (club) => Padding(
            padding: EdgeInsets.only(bottom: 0.75.rem),
            child: InkWell(
              onTap: () => _openClubDetail(club, isFounded: false),
              borderRadius: BorderRadius.circular(16.0),
              child: Container(
                padding: EdgeInsets.all(1.0.rem),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    _ClubSquareAvatar(initials: club.initials),
                    SizedBox(width: 0.75.rem),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            club.name,
                            style: GoogleFonts.poppins(
                              fontSize: 0.9375.rem,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            '${club.membersCount} members · ${club.area}',
                            style: GoogleFonts.poppins(
                              fontSize: 0.75.rem,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 0.75.rem),
        AppButton(
          text: '+ Create another club',
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const CreateClubWizardScreen(),
            ),
          ),
        ),
      ],
    );
  }
}

class _ClubSquareAvatar extends StatelessWidget {
  final String initials;
  final bool dark;
  final double size;

  const _ClubSquareAvatar({
    required this.initials,
    this.dark = false,
    this.size = 44.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: dark ? AppColors.primaryAction : AppColors.inputSurface,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Center(
        child: Text(
          initials,
          style: GoogleFonts.poppins(
            fontSize: 0.875.rem,
            fontWeight: FontWeight.w700,
            color: dark ? AppColors.onPrimary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Detalle completo de Club en modo no miembro (`02.png`), miembro (`03–05.png`) o admin (`08.png`).
class ClubDetailScreen extends StatefulWidget {
  final ClubModel club;
  final String currentUserName;
  final String currentUserInitials;

  const ClubDetailScreen({
    super.key,
    required this.club,
    this.currentUserName = 'Ana Torres',
    this.currentUserInitials = 'AT',
  });

  @override
  State<ClubDetailScreen> createState() => _ClubDetailScreenState();
}

class _ClubDetailScreenState extends State<ClubDetailScreen> {
  final TextEditingController _commentController = TextEditingController();
  late ClubModel _club;
  late List<HomeFeedItem> _clubComments;

  @override
  void initState() {
    super.initState();
    _club = widget.club;
    _clubComments = [
      HomeFeedItem(
        id: 'club_post_1',
        authorName: 'Sofía Martínez',
        authorInitials: 'SM',
        actionVerb: 'posted in',
        placeName: _club.name,
        rating: _club.averageRating,
        location: _club.area,
        tags: _club.tags,
        notes:
            'Loved the energy at Saturday’s session! Everyone stayed for coffee afterwards.',
        activitiesText: _club.category,
        likesCount: 14,
        commentsCount: 3,
        timestampLabel: '2 days ago',
        category: 'Following',
      ),
    ];
    if (CredsApiService.instance.hasSession && _club.id.contains('-')) {
      _loadClubDetailAndPosts();
    }
  }

  Future<void> _loadClubDetailAndPosts() async {
    try {
      final results = await Future.wait([
        CredsApiService.instance.getClubDetail(_club.id),
        CredsApiService.instance.getClubPosts(_club.id),
      ]);
      if (!mounted) return;
      final detail = results[0] as Map<String, dynamic>;
      final posts = results[1] as List<Map<String, dynamic>>;
      setState(() {
        _club = _club.copyWith(
          membersCount: (detail['membersCount'] as num?)?.toInt() ?? _club.membersCount,
        );
        if (posts.isNotEmpty) {
          _clubComments = posts
              .map(
                (p) => HomeFeedItem(
                  id: (p['id'] ?? '') as String,
                  authorName: (p['authorName'] ?? 'Member') as String,
                  authorInitials: 'CM',
                  actionVerb: 'posted in',
                  placeName: _club.name,
                  rating: _club.averageRating,
                  location: _club.area,
                  tags: _club.tags,
                  notes: (p['content'] ?? '') as String,
                  activitiesText: _club.category,
                  likesCount: 0,
                  commentsCount: 0,
                  timestampLabel: 'Recent',
                  category: 'Following',
                ),
              )
              .toList();
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _postComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    if (CredsApiService.instance.hasSession && _club.id.contains('-')) {
      CredsApiService.instance.createClubPost(
        clubId: _club.id,
        content: text,
      ).catchError((_) => const <String, dynamic>{});
    }
    setState(() {
      _clubComments.insert(
        0,
        HomeFeedItem(
          id: 'club_post_${DateTime.now().millisecondsSinceEpoch}',
          authorName: widget.currentUserName,
          authorInitials: widget.currentUserInitials,
          actionVerb: 'posted in',
          placeName: _club.name,
          rating: _club.friendsRating,
          location: _club.area,
          tags: _club.tags,
          notes: text,
          activitiesText: _club.category,
          likesCount: 0,
          commentsCount: 0,
          timestampLabel: 'Just now',
          category: 'Following',
        ),
      );
      _commentController.clear();
    });
    AppFeedback.showSuccess(context, 'Comment posted to ${_club.name}');
  }

  @override
  Widget build(BuildContext context) {
    final activeEvents = _club.events.where((e) => !e.isPast).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(
        onBack: () => Navigator.of(context).pop(_club),
        actions: [
          IconButton(
            tooltip: 'Share club',
            icon: const Icon(
              Icons.ios_share_rounded,
              color: AppColors.textPrimary,
              size: 20,
            ),
            onPressed: () => AppFeedback.showSuccess(
              context,
              '${_club.name} link copied',
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
          children: [
            Row(
              children: [
                _ClubSquareAvatar(
                  initials: _club.initials,
                  dark: _club.role == ClubRole.admin,
                  size: 56,
                ),
                SizedBox(width: 0.875.rem),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _club.name,
                        style: GoogleFonts.poppins(
                          fontSize: 1.25.rem,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ClubMembersScreen(clubName: _club.name),
                          ),
                        ),
                        child: Text(
                          '${_club.membersCount} members · ${_club.area}',
                          style: GoogleFonts.poppins(
                            fontSize: 0.8125.rem,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 0.875.rem),
            Text(
              _club.description,
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            SizedBox(height: 0.75.rem),
            Wrap(
              spacing: 0.375.rem,
              runSpacing: 0.375.rem,
              children: _club.tags.map((t) => AppTagPill(label: t)).toList(),
            ),
            SizedBox(height: 1.0.rem),
            AppDualScoreBox(
              leftScore: _club.averageRating,
              leftTitle: 'Average',
              leftSubtitle: 'Club score',
              rightScore: _club.friendsRating,
              rightTitle: 'Your friends',
              rightSubtitle: '6 ratings',
            ),
            SizedBox(height: 1.125.rem),

            // Acciones según el rol (nonMember, member, admin)
            if (_club.role == ClubRole.nonMember)
              AppButton(
                text: 'Join the club',
                onPressed: () async {
                  HapticFeedback.selectionClick();
                  if (CredsApiService.instance.hasSession &&
                      _club.id.contains('-')) {
                    try {
                      await CredsApiService.instance.joinClub(_club.id);
                    } catch (_) {}
                  }
                  if (!mounted) return;
                  setState(() {
                    _club = _club.copyWith(
                      role: ClubRole.member,
                      membersCount: _club.membersCount + 1,
                    );
                  });
                  AppFeedback.showSuccess(
                    context,
                    'Welcome to ${_club.name}!',
                  );
                },
              )
            else if (_club.role == ClubRole.member) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        if (CredsApiService.instance.hasSession &&
                            _club.id.contains('-')) {
                          try {
                            await CredsApiService.instance.leaveClub(_club.id);
                          } catch (_) {}
                        }
                        if (!mounted) return;
                        setState(() {
                          _club = _club.copyWith(
                            role: ClubRole.nonMember,
                            membersCount: _club.membersCount - 1,
                          );
                        });
                        AppFeedback.show(context, 'Left ${_club.name}');
                      },
                      icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      label: const Text('You are a member'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.border),
                        padding: EdgeInsets.symmetric(vertical: 0.75.rem),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 0.625.rem),
                  OutlinedButton(
                    onPressed: () => AppFeedback.showSuccess(
                      context,
                      '${_club.name} link copied',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      padding: EdgeInsets.symmetric(
                        horizontal: 1.125.rem,
                        vertical: 0.75.rem,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    child: const Text('Share'),
                  ),
                ],
              ),
              SizedBox(height: 1.0.rem),
              AppActionRow(
                icon: Icons.notes_rounded,
                label: 'Add notes',
                onTap: () =>
                    AppFeedback.show(context, 'Club note saved to your log'),
              ),
              const Divider(height: 1, color: AppColors.border),
              AppActionRow(
                icon: Icons.fitness_center_rounded,
                label: 'Add activities',
                onTap: () => AppFeedback.show(context, 'Activities updated'),
              ),
              const Divider(height: 1, color: AppColors.border),
              AppActionRow(
                icon: Icons.photo_camera_outlined,
                label: 'Add photos',
                onTap: () => AppFeedback.show(context, 'Photo picker ready'),
              ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Edit club',
                      variant: AppButtonVariant.secondary,
                      onPressed: () async {
                        final edited = await Navigator.of(context)
                            .push<ClubModel>(
                              MaterialPageRoute(
                                builder: (_) => EditClubScreen(club: _club),
                              ),
                            );
                        if (edited != null && mounted) {
                          setState(() => _club = edited);
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 0.75.rem),
                  Expanded(
                    child: AppButton(
                      text: 'Invite',
                      variant: AppButtonVariant.secondary,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ClubMembersScreen(clubName: _club.name),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 0.75.rem),
              AppButton(
                text: '+ Add event',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AddEventWizardScreen(
                      onEventCreated: (newEvent) {
                        if (!mounted) return;
                        setState(() {
                          _club = _club.copyWith(
                            events: [newEvent, ..._club.events],
                          );
                        });
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(height: 0.75.rem),
              AppActionRow(
                icon: Icons.groups_outlined,
                label: 'Club members (${_club.membersCount})',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ClubMembersScreen(clubName: _club.name),
                  ),
                ),
              ),
            ],

            SizedBox(height: 1.5.rem),

            // Sección de eventos del club
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _club.role == ClubRole.admin
                      ? 'Created events'
                      : 'Upcoming Events',
                  style: GoogleFonts.poppins(
                    fontSize: 1.0.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (_club.role == ClubRole.admin)
                  InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CreatedEventsScreen(events: _club.events),
                      ),
                    ),
                    child: Text(
                      'View all',
                      style: GoogleFonts.poppins(
                        fontSize: 0.8125.rem,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 0.625.rem),
            ...activeEvents.map((ev) {
              return Padding(
                padding: EdgeInsets.only(bottom: 0.75.rem),
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => EventDetailScreen(
                        event: ev,
                        isAdmin: _club.role == ClubRole.admin,
                      ),
                    ),
                  ),
                  borderRadius: BorderRadius.circular(14.0),
                  child: Container(
                    padding: EdgeInsets.all(1.0.rem),
                    decoration: BoxDecoration(
                      color: AppColors.inputSurface,
                      borderRadius: BorderRadius.circular(14.0),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ev.title,
                                style: GoogleFonts.poppins(
                                  fontSize: 0.9375.rem,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 0.1875.rem),
                              Text(
                                '${ev.dateLabel} · ${ev.timeRangeLabel}',
                                style: GoogleFonts.poppins(
                                  fontSize: 0.75.rem,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                ev.locationLabel,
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
                        SizedBox(width: 0.625.rem),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 0.75.rem,
                            vertical: 0.4375.rem,
                          ),
                          decoration: BoxDecoration(
                            color: ev.isRegistered
                                ? AppColors.surface
                                : AppColors.primaryAction,
                            borderRadius: BorderRadius.circular(10.0),
                            border: Border.all(
                              color: ev.isRegistered
                                  ? AppColors.border
                                  : AppColors.primaryAction,
                            ),
                          ),
                          child: Text(
                            ev.isRegistered ? 'Going' : 'Sign Up',
                            style: GoogleFonts.poppins(
                              fontSize: 0.75.rem,
                              fontWeight: FontWeight.w600,
                              color: ev.isRegistered
                                  ? AppColors.textPrimary
                                  : AppColors.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            SizedBox(height: 1.25.rem),
            Text(
              'Leave a comment',
              style: GoogleFonts.poppins(
                fontSize: 1.0.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.625.rem),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      color: AppColors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Share an update with the club...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 0.875.rem,
                        color: AppColors.textMuted,
                      ),
                      filled: true,
                      fillColor: AppColors.inputSurface,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 1.0.rem,
                        vertical: 0.75.rem,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14.0),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 0.5.rem),
                IconButton(
                  tooltip: 'Send comment',
                  onPressed: _postComment,
                  icon: const Icon(
                    Icons.send_rounded,
                    color: AppColors.primaryAction,
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.25.rem),
            Text(
              'Club comments',
              style: GoogleFonts.poppins(
                fontSize: 1.0.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.75.rem),
            ..._clubComments.map(
              (post) => Padding(
                padding: EdgeInsets.only(bottom: 0.875.rem),
                child: AppFeedPostCard(
                  item: post,
                  onLikeTap: () {
                    setState(() {
                      _clubComments = _clubComments.map((p) {
                        if (p.id != post.id) return p;
                        final liked = !p.isLiked;
                        return p.copyWith(
                          isLiked: liked,
                          likesCount: liked
                              ? p.likesCount + 1
                              : p.likesCount - 1,
                        );
                      }).toList();
                    });
                  },
                  onCommentTap: () {
                    PostCommentsSheet.show(
                      context,
                      item: post,
                      currentUserInitials: widget.currentUserInitials,
                      currentUserName: widget.currentUserName,
                    );
                  },
                  onShareTap: () =>
                      AppFeedback.show(context, 'Comment link copied'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lista de Eventos Creados (`Active events` y `Past events` — `09 Mis clubes/09.png`).
class CreatedEventsScreen extends StatelessWidget {
  final List<ClubEventModel> events;

  const CreatedEventsScreen({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final active = events.where((e) => !e.isPast).toList();
    final past = events.where((e) => e.isPast).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(title: 'Created events'),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.5.rem),
          children: [
            Text(
              'Active events',
              style: GoogleFonts.poppins(
                fontSize: 1.0.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.625.rem),
            ...active.map((e) => _buildEventTile(context, e)),
            SizedBox(height: 1.25.rem),
            Text(
              'Past events',
              style: GoogleFonts.poppins(
                fontSize: 1.0.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.625.rem),
            ...past.map((e) => _buildEventTile(context, e)),
          ],
        ),
      ),
    );
  }

  Widget _buildEventTile(BuildContext context, ClubEventModel event) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.75.rem),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => EventDetailScreen(event: event, isAdmin: true),
          ),
        ),
        borderRadius: BorderRadius.circular(14.0),
        child: Container(
          padding: EdgeInsets.all(1.0.rem),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14.0),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: GoogleFonts.poppins(
                        fontSize: 0.9375.rem,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.1875.rem),
                    Text(
                      '${event.dateLabel} · ${event.attendeesCount} attendees',
                      style: GoogleFonts.poppins(
                        fontSize: 0.75.rem,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pantalla de Miembros del Club (`09 Mis clubes/10.png`).
class ClubMembersScreen extends StatefulWidget {
  final String clubName;

  const ClubMembersScreen({super.key, required this.clubName});

  @override
  State<ClubMembersScreen> createState() => _ClubMembersScreenState();
}

class _ClubMembersScreenState extends State<ClubMembersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _followingIds = {'m_1'};

  static const _members = [
    (
      id: 'm_1',
      initials: 'AT',
      name: 'Ana Torres',
      subtitle: '@ana.torres · Founder',
    ),
    (
      id: 'm_2',
      initials: 'SM',
      name: 'Sofía Martínez',
      subtitle: '@sofi.m · 24 places',
    ),
    (
      id: 'm_3',
      initials: 'LM',
      name: 'Luis Méndez',
      subtitle: '@luis.mueve · 12 places',
    ),
    (
      id: 'm_4',
      initials: 'DP',
      name: 'Diego Pérez',
      subtitle: '@diego.activo · 15 places',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchController.text.trim().toLowerCase();
    final visible = _members
        .where((m) => q.isEmpty || m.name.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(title: 'Club members'),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.5.rem),
          children: [
            AppSearchBar(
              controller: _searchController,
              hintText: 'Search members',
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: 0.875.rem),
            AppButton(
              text: '+ Invite members',
              variant: AppButtonVariant.secondary,
              onPressed: () => AppFeedback.showSuccess(
                context,
                'Invite link copied for ${widget.clubName}',
              ),
            ),
            SizedBox(height: 0.75.rem),
            ...visible.map((member) {
              final following = _followingIds.contains(member.id);
              return Column(
                children: [
                  AppUserActionTile(
                    initials: member.initials,
                    name: member.name,
                    subtitle: member.subtitle,
                    actionLabel: following ? 'Following' : 'Follow',
                    isActionFilled: !following,
                    onActionTap: () {
                      setState(() {
                        if (!_followingIds.remove(member.id)) {
                          _followingIds.add(member.id);
                        }
                      });
                    },
                  ),
                  const Divider(height: 1, color: AppColors.border),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Pantalla para Editar Club (`09 Mis clubes/12.png`).
class EditClubScreen extends StatefulWidget {
  final ClubModel club;

  const EditClubScreen({super.key, required this.club});

  @override
  State<EditClubScreen> createState() => _EditClubScreenState();
}

class _EditClubScreenState extends State<EditClubScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _categoryController;
  late final TextEditingController _areaController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.club.name);
    _descController = TextEditingController(text: widget.club.description);
    _categoryController = TextEditingController(text: widget.club.category);
    _areaController = TextEditingController(text: widget.club.area);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _categoryController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(title: 'Edit club'),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  1.5.rem,
                  0.75.rem,
                  1.5.rem,
                  1.5.rem,
                ),
                children: [
                  Center(
                    child: Stack(
                      children: [
                        _ClubSquareAvatar(
                          initials: widget.club.initials,
                          dark: true,
                          size: 76,
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.border),
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              size: 15,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 1.5.rem),
                  AppSurfaceField(
                    label: 'Name',
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: 1.0.rem),
                  AppSurfaceField(
                    label: 'Description *',
                    controller: _descController,
                    maxLines: 3,
                    minLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  SizedBox(height: 1.0.rem),
                  AppSurfaceField(
                    label: 'Category *',
                    controller: _categoryController,
                    textCapitalization: TextCapitalization.words,
                  ),
                  SizedBox(height: 1.0.rem),
                  AppSurfaceField(
                    label: 'Area *',
                    controller: _areaController,
                    textCapitalization: TextCapitalization.words,
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
              child: AppButton(
                text: 'Save changes',
                onPressed: () {
                  final updated = widget.club.copyWith(
                    name: _nameController.text.trim(),
                    description: _descController.text.trim(),
                    category: _categoryController.text.trim(),
                    area: _areaController.text.trim(),
                  );
                  AppFeedback.showSuccess(context, 'Club updated');
                  Navigator.of(context).pop(updated);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
