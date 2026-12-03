import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_filter_chips.dart';
import '../../../shared/widgets/app_ranked_place_row.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/app_single_select_sheet.dart';
import '../../../shared/widgets/app_switch_card.dart';
import '../../home/models/home_feed_item.dart';
import '../../home/widgets/add_favorite_sheet.dart';
import '../../home/widgets/add_visit_sheet.dart';
import '../../places/screens/place_detail_screen.dart';
import 'guides_screens.dart';

/// Pestaña principal `08 Mi lista` (`01.png` Visited, `02.png` Favorites, `03.png` Sort by, `04.png` Guides).
class MyListsTab extends StatefulWidget {
  final List<HomeFeedItem> bookmarkedFeedItems;
  final ValueChanged<HomeFeedItem>? onToggleFeedBookmark;

  const MyListsTab({
    super.key,
    this.bookmarkedFeedItems = const [],
    this.onToggleFeedBookmark,
  });

  @override
  State<MyListsTab> createState() => _MyListsTabState();
}

class _MyListsTabState extends State<MyListsTab> {
  static const List<String> _subTabs = ['Visited', 'Favorites', 'Guides'];
  static const List<String> _quickFilters = ['Place', 'Category', 'Place type'];
  static const List<String> _sortOptions = [
    'Highest rated',
    'Lowest rated',
    'Nearest',
    'Recently visited',
  ];

  int _subTabIndex = 0;
  String _selectedQuickFilter = 'Place';
  String _sortBy = 'Highest rated';

  late List<_ListPlaceRecord> _visitedPlaces;
  late List<_ListPlaceRecord> _apiFavorites;
  late List<GuideModel> _myGuides;
  late List<GuideModel> _top10Guides;
  late List<GuideModel> _updatedGuides;
  late List<GuideModel> _moreGuides;

  @override
  void initState() {
    super.initState();
    _visitedPlaces = [
      const _ListPlaceRecord(
        id: 'atlas_fitness',
        name: 'Atlas Fitness',
        subtitle: 'Gym · Strength & Pilates',
        location: 'Jesús María, Lima',
        rating: 9.8,
        distanceMeters: 450,
      ),
      const _ListPlaceRecord(
        id: 'forma_studio',
        name: 'Forma Studio',
        subtitle: 'Studio · Reformer Pilates',
        location: 'Jesús María, Lima',
        rating: 9.5,
        distanceMeters: 620,
      ),
      const _ListPlaceRecord(
        id: 'estudio_flow',
        name: 'Estudio Flow',
        subtitle: 'Studio · Yoga & Breathwork',
        location: 'San Isidro, Lima',
        rating: 9.2,
        distanceMeters: 890,
      ),
      const _ListPlaceRecord(
        id: 'urban_gym',
        name: 'Urban Gym',
        subtitle: 'Gym · Functional & HIIT',
        location: 'Jesús María, Lima',
        rating: 8.8,
        distanceMeters: 740,
      ),
      const _ListPlaceRecord(
        id: 'tempo_cycling',
        name: 'Tempo Cycling',
        subtitle: 'Studio · Indoor Cycling',
        location: 'Miraflores, Lima',
        rating: 8.4,
        distanceMeters: 1500,
      ),
      const _ListPlaceRecord(
        id: 'bunker_crossfit',
        name: 'Bunker CrossFit',
        subtitle: 'Box · CrossFit & Conditioning',
        location: 'San Isidro, Lima',
        rating: 8.0,
        distanceMeters: 1850,
      ),
    ];

    _apiFavorites = [
      const _ListPlaceRecord(
        id: 'koa_studio',
        name: 'Koa Studio',
        subtitle: 'Studio · Pilates & Mobility',
        location: 'San Isidro, Lima',
        rating: 9.3,
        listLabel: 'Want to try',
      ),
      const _ListPlaceRecord(
        id: 'norte_club',
        name: 'Norte Club',
        subtitle: 'Club · Cardio & Classes',
        location: 'Jesús María, Lima',
        rating: 8.9,
        listLabel: 'Favorites',
      ),
    ];

    _myGuides = [
      GuideModel(
        id: 'g_nearby',
        title: 'Nearby workouts',
        description: 'Quick sessions within walking distance in Jesús María.',
        places: GuideModel.samplePlacesPool.take(6).toList(),
      ),
      GuideModel(
        id: 'g_studios',
        title: 'My favorite studios',
        description: 'Top reformer pilates and breathwork spaces.',
        places: GuideModel.samplePlacesPool.take(4).toList(),
      ),
    ];

    _top10Guides = [
      GuideModel(
        id: 'g_top_strength',
        title: 'Top 10 Strength Gyms',
        description: 'Community-ranked heavy lifting and functional gyms.',
        places: GuideModel.samplePlacesPool,
      ),
      GuideModel(
        id: 'g_top_pilates',
        title: 'Top 10 Reformer Studios',
        description: 'Highest rated reformer classes in Lima.',
        places: GuideModel.samplePlacesPool.reversed.toList(),
      ),
    ];

    _updatedGuides = [
      GuideModel(
        id: 'g_weekend',
        title: 'Weekend recovery spots',
        description: 'Sauna, ice plunge and mobility clubs updated this week.',
        places: GuideModel.samplePlacesPool.take(5).toList(),
      ),
    ];

    _moreGuides = [
      GuideModel(
        id: 'g_runners',
        title: 'Outdoor run routes',
        description: 'Safe 5K and 10K loops endorsed by Lima clubs.',
        places: GuideModel.samplePlacesPool.take(4).toList(),
      ),
    ];

    _syncFromBackend();
  }

  @override
  void didUpdateWidget(covariant MyListsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bookmarkedFeedItems.length <
        widget.bookmarkedFeedItems.length) {
      // Si el usuario acaba de guardar un favorito desde Home, enfoca Favorites
      _subTabIndex = 1;
    }
  }

  Future<void> _syncFromBackend() async {
    if (!CredsApiService.instance.hasSession) return;
    try {
      final results = await Future.wait([
        CredsApiService.instance.getUserRanking(),
        CredsApiService.instance.getFavorites(),
        CredsApiService.instance.getMyVisits(),
        CredsApiService.instance.getGuides(),
      ]);
      if (!mounted) return;
      final ranking = results[0] as CredsUserRankingResponse;
      final favorites = results[1] as List<CredsFavoriteItem>;
      final visits = results[2] as List<Map<String, dynamic>>;
      final guidesRes = results[3] as Map<String, dynamic>;

      setState(() {
        final rankedIds = <String>{};
        if (ranking.items.isNotEmpty) {
          _visitedPlaces = ranking.items.map((item) {
            rankedIds.add(item.place.id);
            return _ListPlaceRecord(
              id: item.place.id,
              name: item.place.name,
              subtitle:
                  '${item.place.shortCategory} · ${item.place.activitiesLabel}',
              location: item.place.neighborhood,
              rating: item.score ?? 9.0,
            );
          }).toList();
        } else if (visits.isNotEmpty) {
          _visitedPlaces = [];
        }
        for (final v in visits) {
          final place = v['place'] as Map<String, dynamic>?;
          final placeId = (v['placeId'] ?? place?['id']) as String?;
          if (placeId != null && !rankedIds.contains(placeId)) {
            rankedIds.add(placeId);
            _visitedPlaces.add(
              _ListPlaceRecord(
                id: placeId,
                name: (place?['name'] ?? 'Spot') as String,
                subtitle: (place?['activitiesLabel'] ?? 'Gym') as String,
                location: (place?['locality'] ?? 'Miami') as String,
                rating: (v['score'] as num?)?.toDouble() ?? 8.5,
                notes: v['notes'] as String?,
              ),
            );
          }
        }

        final myGuidesRaw = (guidesRes['myGuides'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .toList() ??
            const <Map<String, dynamic>>[];
        if (myGuidesRaw.isNotEmpty) {
          _myGuides = myGuidesRaw
              .map(
                (g) => GuideModel(
                  id: (g['id'] ?? '') as String,
                  title: (g['title'] ?? 'Guide') as String,
                  description: (g['description'] ?? '') as String,
                  location: (g['locationLabel'] ?? 'Miami') as String,
                  places: const <GuidePlaceEntry>[],
                ),
              )
              .toList();
        }
        if (favorites.isNotEmpty) {
          _apiFavorites = favorites.map((fav) {
            return _ListPlaceRecord(
              id: fav.placeId,
              name: fav.place.name,
              subtitle:
                  '${fav.place.shortCategory} · ${fav.place.activitiesLabel}',
              location: fav.place.neighborhood,
              rating: 9.0,
              listLabel: fav.listCode,
              notes: fav.notes,
            );
          }).toList();
        }
      });
    } on CredsApiException {
      // Mantiene respaldo offline.
    }
  }

  List<_ListPlaceRecord> _sortedRecords(List<_ListPlaceRecord> source) {
    final copy = List<_ListPlaceRecord>.from(source);
    switch (_sortBy) {
      case 'Lowest rated':
        copy.sort((a, b) => a.rating.compareTo(b.rating));
      case 'Nearest':
        copy.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
      case 'Recently visited':
        return copy.reversed.toList();
      case 'Highest rated':
      default:
        copy.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return copy;
  }

  Future<void> _openSortSheet() async {
    final picked = await AppSingleSelectSheet.show(
      context,
      title: 'Sort by',
      subtitle: 'Choose how to browse your list.',
      options: _sortOptions,
      initialValue: _sortBy,
      confirmText: 'Apply sorting',
    );
    if (picked == null || !mounted) return;
    setState(() => _sortBy = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 0),
          child: Text(
            'My lists',
            style: GoogleFonts.poppins(
              fontSize: 1.5.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SizedBox(height: 0.5.rem),
        _buildUnderlineSubTabs(),
        Expanded(
          child: switch (_subTabIndex) {
            0 => _buildVisitedView(),
            1 => _buildFavoritesView(),
            _ => _buildGuidesHubView(),
          },
        ),
      ],
    );
  }

  Widget _buildUnderlineSubTabs() {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: EdgeInsets.symmetric(horizontal: 1.5.rem),
      child: Row(
        children: List.generate(_subTabs.length, (index) {
          final isSelected = _subTabIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _subTabIndex = index);
              },
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 0.75.rem),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: isSelected
                          ? AppColors.textPrimary
                          : Colors.transparent,
                      width: 2.0,
                    ),
                  ),
                ),
                child: Center(
                  child: Text(
                    _subTabs[index],
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildFilterAndSortHeader({required String countLabel}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: AppFilterChips(
                options: _quickFilters,
                selected: _selectedQuickFilter,
                onSelected: (val) =>
                    setState(() => _selectedQuickFilter = val),
              ),
            ),
            SizedBox(width: 0.5.rem),
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ListsMoreFiltersScreen(),
                ),
              ),
              borderRadius: BorderRadius.circular(12.0),
              child: Container(
                width: 2.25.rem,
                height: 2.25.rem,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12.0),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 0.875.rem),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              countLabel,
              style: GoogleFonts.poppins(
                fontSize: 0.8125.rem,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            InkWell(
              onTap: _openSortSheet,
              borderRadius: BorderRadius.circular(8.0),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 0.25.rem,
                  vertical: 0.25.rem,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Sort by: $_sortBy',
                      style: GoogleFonts.poppins(
                        fontSize: 0.8125.rem,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: 0.25.rem),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.textPrimary,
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

  Widget _buildVisitedView() {
    final sorted = _sortedRecords(_visitedPlaces);
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(1.5.rem, 1.0.rem, 1.5.rem, 1.5.rem),
      children: [
        _buildFilterAndSortHeader(
          countLabel: '${sorted.length} places visited',
        ),
        SizedBox(height: 0.5.rem),
        ...sorted.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return AppRankedPlaceRow(
            rank: index + 1,
            title: item.name,
            subtitle: item.subtitle,
            secondaryLine: item.location,
            rating: item.rating,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PlaceDetailScreen(
                  placeId: item.id,
                  placeName: item.name,
                  categorySubtitle: item.subtitle,
                  location: item.location,
                  overallRating: item.rating,
                ),
              ),
            ),
            onBookmarkTap: () async {
              await AddFavoriteSheet.show(
                context,
                placeId: item.id,
                placeName: item.name,
                placeCategory: item.subtitle.split('·').first.trim(),
                fullLocation: item.location,
              );
            },
            onAddVisitTap: () async {
              await AddVisitSheet.show(
                context,
                placeId: item.id,
                placeName: item.name,
                placeSubtitle: item.subtitle,
                fullLocation: item.location,
              );
            },
          );
        }),
      ],
    );
  }

  Widget _buildFavoritesView() {
    final feedSaved = widget.bookmarkedFeedItems.map((item) {
      final listTag = item.favoriteList ?? 'Favorites';
      return _ListPlaceRecord(
        id: item.placeId ?? item.id,
        name: item.placeName,
        subtitle: '$listTag · ${item.activitiesText}',
        location: item.location,
        rating: item.rating > 0 ? item.rating : 9.0,
        listLabel: listTag,
        notes: item.favoriteNotes,
        sourceFeedItem: item,
      );
    }).toList();

    final seenNames = <String>{};
    final combined = <_ListPlaceRecord>[];
    for (final rec in [...feedSaved, ..._apiFavorites]) {
      if (seenNames.add(rec.name)) {
        combined.add(rec);
      }
    }
    final sorted = _sortedRecords(combined);

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(1.5.rem, 1.0.rem, 1.5.rem, 1.5.rem),
      children: [
        _buildFilterAndSortHeader(
          countLabel: '${sorted.length} favorites',
        ),
        SizedBox(height: 0.5.rem),
        ...sorted.map((item) {
          final secondary = (item.notes != null && item.notes!.trim().isNotEmpty)
              ? '${item.location} · ${item.notes}'
              : item.location;
          return AppRankedPlaceRow(
            title: item.name,
            subtitle: item.subtitle,
            secondaryLine: secondary,
            rating: item.rating,
            isBookmarked: true,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => PlaceDetailScreen(
                  placeId: item.id,
                  placeName: item.name,
                  categorySubtitle: item.subtitle,
                  location: item.location,
                  overallRating: item.rating,
                  initiallyBookmarked: true,
                ),
              ),
            ),
            onBookmarkTap: () async {
              if (item.sourceFeedItem != null &&
                  widget.onToggleFeedBookmark != null) {
                widget.onToggleFeedBookmark!(item.sourceFeedItem!);
                return;
              }
              final res = await AddFavoriteSheet.show(
                context,
                placeId: item.id,
                placeName: item.name,
                placeCategory: 'Gym',
                fullLocation: item.location,
                isEditing: true,
                initialList: item.listLabel,
                initialNotes: item.notes,
              );
              if (res != null && res.removed && mounted) {
                setState(() {
                  _apiFavorites.removeWhere((f) => f.id == item.id);
                });
              }
            },
          );
        }),
      ],
    );
  }

  Widget _buildGuidesHubView() {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(1.5.rem, 1.0.rem, 1.5.rem, 1.5.rem),
      children: [
        _buildSectionTitleRow(
          title: 'My guides',
          actionLabel: 'See more',
          onActionTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => GuideCollectionListScreen(
                title: 'My guides',
                guides: _myGuides,
              ),
            ),
          ),
        ),
        SizedBox(height: 0.75.rem),
        AppButton(
          text: '+ Create a guide',
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CreateGuideWizardScreen(
                onGuideCreated: (guide) {
                  if (!mounted) return;
                  setState(() => _myGuides.insert(0, guide));
                },
              ),
            ),
          ),
        ),
        SizedBox(height: 0.875.rem),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _myGuides.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 0.75.rem,
            mainAxisSpacing: 0.75.rem,
            childAspectRatio: 1.35,
          ),
          itemBuilder: (context, index) {
            final guide = _myGuides[index];
            return _GuideGridCard(
              guide: guide,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => GuideDetailScreen(guide: guide),
                ),
              ),
            );
          },
        ),
        SizedBox(height: 1.5.rem),
        _buildCuratedGuidesRow(title: 'TOP 10s', guides: _top10Guides),
        SizedBox(height: 1.5.rem),
        _buildCuratedGuidesRow(title: 'Updated', guides: _updatedGuides),
        SizedBox(height: 1.5.rem),
        _buildCuratedGuidesRow(title: 'More guides', guides: _moreGuides),
      ],
    );
  }

  Widget _buildSectionTitleRow({
    required String title,
    required String actionLabel,
    required VoidCallback onActionTap,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 1.0.rem,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        InkWell(
          onTap: onActionTap,
          borderRadius: BorderRadius.circular(8.0),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 0.25.rem,
              vertical: 0.125.rem,
            ),
            child: Text(
              actionLabel,
              style: GoogleFonts.poppins(
                fontSize: 0.8125.rem,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCuratedGuidesRow({
    required String title,
    required List<GuideModel> guides,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitleRow(
          title: title,
          actionLabel: 'See all',
          onActionTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => GuideCollectionListScreen(
                title: title,
                guides: guides,
              ),
            ),
          ),
        ),
        SizedBox(height: 0.625.rem),
        ...guides.map(
          (guide) => Padding(
            padding: EdgeInsets.only(bottom: 0.625.rem),
            child: _GuideGridCard(
              guide: guide,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => GuideDetailScreen(guide: guide),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GuideGridCard extends StatelessWidget {
  final GuideModel guide;
  final VoidCallback onTap;

  const _GuideGridCard({required this.guide, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.0),
      child: Container(
        padding: EdgeInsets.all(1.0.rem),
        decoration: BoxDecoration(
          color: AppColors.inputSurface,
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              guide.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.25.rem),
            Text(
              '${guide.places.length} places',
              style: GoogleFonts.poppins(
                fontSize: 0.75.rem,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListPlaceRecord {
  final String id;
  final String name;
  final String subtitle;
  final String location;
  final double rating;
  final int distanceMeters;
  final String? listLabel;
  final String? notes;
  final HomeFeedItem? sourceFeedItem;

  const _ListPlaceRecord({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.location,
    required this.rating,
    this.distanceMeters = 800,
    this.listLabel,
    this.notes,
    this.sourceFeedItem,
  });
}

/// Pantalla de Más Filtros para `08 Mi lista` (`05.png`).
class ListsMoreFiltersScreen extends StatefulWidget {
  const ListsMoreFiltersScreen({super.key});

  @override
  State<ListsMoreFiltersScreen> createState() => _ListsMoreFiltersScreenState();
}

class _ListsMoreFiltersScreenState extends State<ListsMoreFiltersScreen> {
  static const _placeTypes = ['Gym', 'Studio', 'Club', 'Outdoor'];
  static const _ratings = ['Any', '7 or higher', '8 or higher', '9 or higher'];

  String _selectedType = 'Gym';
  String _selectedRating = 'Any';
  bool _openNow = false;
  bool _showUnvisited = false;
  String _startDate = 'dd / mm / yyyy';
  String _endDate = 'dd / mm / yyyy';

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    final formatted =
        '${picked.day.toString().padLeft(2, '0')} / ${picked.month.toString().padLeft(2, '0')} / ${picked.year}';
    setState(() {
      if (isStart) {
        _startDate = formatted;
      } else {
        _endDate = formatted;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(
        title: 'More filters',
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedType = 'Gym';
                _selectedRating = 'Any';
                _openNow = false;
                _showUnvisited = false;
                _startDate = 'dd / mm / yyyy';
                _endDate = 'dd / mm / yyyy';
              });
            },
            child: Text(
              'Clear',
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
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
                  Text(
                    'Date range',
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.625.rem),
                  Row(
                    children: [
                      Expanded(
                        child: _DateBox(
                          label: _startDate,
                          onTap: () => _pickDate(isStart: true),
                        ),
                      ),
                      SizedBox(width: 0.75.rem),
                      Expanded(
                        child: _DateBox(
                          label: _endDate,
                          onTap: () => _pickDate(isStart: false),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.5.rem),
                  Text(
                    'Place type',
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.625.rem),
                  AppFilterChips(
                    options: _placeTypes,
                    selected: _selectedType,
                    onSelected: (v) => setState(() => _selectedType = v),
                  ),
                  SizedBox(height: 1.5.rem),
                  Text(
                    'Minimum rating',
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.625.rem),
                  AppFilterChips(
                    options: _ratings,
                    selected: _selectedRating,
                    onSelected: (v) => setState(() => _selectedRating = v),
                  ),
                  SizedBox(height: 1.5.rem),
                  AppSwitchCard(
                    title: 'Open now',
                    subtitle: 'Only show places currently open',
                    value: _openNow,
                    onChanged: (v) => setState(() => _openNow = v),
                  ),
                  SizedBox(height: 0.75.rem),
                  AppSwitchCard(
                    title: 'Show unvisited places',
                    subtitle: 'Include saved places without a visit yet',
                    value: _showUnvisited,
                    onChanged: (v) => setState(() => _showUnvisited = v),
                  ),
                  SizedBox(height: 1.5.rem),
                  Text(
                    'By tag',
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.625.rem),
                  const AppSearchBar(hintText: 'Search tags'),
                  SizedBox(height: 1.5.rem),
                  Text(
                    'Location',
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.625.rem),
                  const AppSearchBar(hintText: 'Search places'),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
              child: AppButton(
                text: 'Apply filters',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _DateBox({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 0.875.rem,
          vertical: 0.875.rem,
        ),
        decoration: BoxDecoration(
          color: AppColors.inputSurface,
          borderRadius: BorderRadius.circular(14.0),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 0.8125.rem,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const Icon(
              Icons.calendar_today_outlined,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
