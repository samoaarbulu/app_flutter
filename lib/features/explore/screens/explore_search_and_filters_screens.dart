import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_ranked_place_row.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/app_switch_card.dart';
import '../../../shared/widgets/app_user_action_tile.dart';
import '../../home/widgets/add_favorite_sheet.dart';
import '../../home/widgets/add_visit_sheet.dart';
import '../../onboarding/models/onboarding_place.dart';
import '../../places/screens/place_detail_screen.dart';
import '../../profile/screens/profile_social_screens.dart';

/// Estado de filtros avanzados de `05 Exploracion con mapas/06.png`.
class ExploreFilterState {
  final Set<String> categories;
  final String minimumRating;
  final bool unvisitedOnly;
  final List<String> selectedAreas;
  final Set<String> placeTypes;

  const ExploreFilterState({
    this.categories = const {},
    this.minimumRating = 'Any',
    this.unvisitedOnly = false,
    this.selectedAreas = const [],
    this.placeTypes = const {},
  });

  bool get hasActiveFilters =>
      categories.isNotEmpty ||
      minimumRating != 'Any' ||
      unvisitedOnly ||
      selectedAreas.isNotEmpty ||
      placeTypes.isNotEmpty;
}

/// Buscador unificado de Lugares y Amigos (`05 Exploracion con mapas/03.png`, `04.png`, `05.png`).
class ExploreSearchScreen extends StatefulWidget {
  final String currentUserHandle;

  const ExploreSearchScreen({
    super.key,
    this.currentUserHandle = 'ana.torres',
  });

  @override
  State<ExploreSearchScreen> createState() => _ExploreSearchScreenState();
}

class _ExploreSearchScreenState extends State<ExploreSearchScreen> {
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _friendController = TextEditingController();
  Timer? _debounce;

  int _tabIndex = 0; // 0: Places, 1: Friends
  bool _isSearchingPlaces = false;
  List<OnboardingPlace> _placeResults = const [];
  final Set<String> _bookmarkedIds = {};

  late List<_FriendSearchItem> _peopleYouMayKnow;
  late List<_FriendSearchItem> _topPeople;

  static const List<OnboardingPlace> _fallbackPlaces = [
    OnboardingPlace(
      id: 'atlas_fitness',
      name: 'Atlas Fitness',
      neighborhood: 'Jesús María',
      address: 'Av. San Felipe 410',
      activitiesLabel: 'Gym · Strength & Pilates',
      shortCategory: 'Gym',
    ),
    OnboardingPlace(
      id: 'estudio_flow',
      name: 'Estudio Flow',
      neighborhood: 'Jesús María',
      address: 'Av. Brasil 1420',
      activitiesLabel: 'Studio · Pilates & Yoga',
      shortCategory: 'Studio',
    ),
    OnboardingPlace(
      id: 'urban_gym',
      name: 'Urban Gym',
      neighborhood: 'San Isidro',
      address: 'Calle Los Libertadores 280',
      activitiesLabel: 'Gym · Functional & HIIT',
      shortCategory: 'Gym',
    ),
    OnboardingPlace(
      id: 'forma_studio',
      name: 'Forma Studio',
      neighborhood: 'Miraflores',
      address: 'Av. Pardo 620',
      activitiesLabel: 'Studio · Reformer Pilates',
      shortCategory: 'Studio',
    ),
    ...OnboardingPlace.sampleCatalog,
  ];

  @override
  void initState() {
    super.initState();
    _peopleYouMayKnow = [
      const _FriendSearchItem(
        id: 'u_camila',
        initials: 'CR',
        name: 'Camila Rojas',
        subtitle: '@camila.rojas · 18 places',
      ),
      const _FriendSearchItem(
        id: 'u_diego',
        initials: 'DP',
        name: 'Diego Pérez',
        subtitle: '@diego.activo · 15 places',
      ),
      const _FriendSearchItem(
        id: 'u_valeria',
        initials: 'VM',
        name: 'Valeria Montes',
        subtitle: '@vale.pilates · 22 places',
      ),
    ];
    _topPeople = [
      const _FriendSearchItem(
        id: 'u_mateo',
        initials: 'ML',
        name: 'Mateo Luna',
        subtitle: '@mateo.trains · 46 places',
      ),
      const _FriendSearchItem(
        id: 'u_lucia',
        initials: 'LF',
        name: 'Lucía Fernández',
        subtitle: '@lucia.run · 39 places',
      ),
    ];
    _loadSuggestedFriends();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _placeController.dispose();
    _friendController.dispose();
    super.dispose();
  }

  Future<void> _loadSuggestedFriends() async {
    if (!CredsApiService.instance.hasSession) return;
    try {
      final suggestions = await CredsApiService.instance.getSuggestions();
      if (!mounted || suggestions.isEmpty) return;
      setState(() {
        _peopleYouMayKnow = suggestions
            .map(
              (u) => _FriendSearchItem(
                id: u.id,
                initials: u.initials,
                name: u.displayName,
                subtitle: u.placesLabel.isNotEmpty
                    ? u.placesLabel
                    : 'Active on Creds',
                photoUrl: u.avatarUrl,
                isFollowing: u.isFollowing,
              ),
            )
            .toList();
      });
    } on CredsApiException {
      // Mantiene respaldo local silenciosamente.
    }
  }

  void _onFriendQueryChanged(String raw) {
    setState(() {});
    _debounce?.cancel();
    final q = raw.trim();
    if (q.length < 2 || !CredsApiService.instance.hasSession) return;
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final found = await CredsApiService.instance.searchUsers(q);
        if (!mounted || found.isEmpty) return;
        setState(() {
          _peopleYouMayKnow = found
              .map(
                (u) => _FriendSearchItem(
                  id: u.id,
                  initials: u.initials,
                  name: u.displayName,
                  subtitle: u.placesLabel.isNotEmpty
                      ? u.placesLabel
                      : 'Active on Creds',
                  photoUrl: u.avatarUrl,
                  isFollowing: u.isFollowing,
                ),
              )
              .toList();
        });
      } catch (_) {}
    });
  }

  void _onPlaceQueryChanged(String raw) {
    _debounce?.cancel();
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _isSearchingPlaces = false;
        _placeResults = const [];
      });
      return;
    }

    setState(() => _isSearchingPlaces = true);
    _debounce = Timer(const Duration(milliseconds: 220), () async {
      if (CredsApiService.instance.hasSession) {
        try {
          final remote = await CredsApiService.instance.searchPlaces(
            query: trimmed,
          );
          if (!mounted) return;
          setState(() {
            _placeResults = remote;
            _isSearchingPlaces = false;
          });
          return;
        } on CredsApiException catch (e) {
          if (!e.isNetworkOrOfflineError && mounted) {
            AppFeedback.showError(context, e.message);
          }
        }
      }

      final lower = trimmed.toLowerCase();
      final seen = <String>{};
      final local = _fallbackPlaces.where((place) {
        if (!seen.add(place.id)) return false;
        return place.name.toLowerCase().contains(lower) ||
            place.neighborhood.toLowerCase().contains(lower) ||
            place.activitiesLabel.toLowerCase().contains(lower);
      }).toList();

      if (!mounted) return;
      setState(() {
        _placeResults = local;
        _isSearchingPlaces = false;
      });
    });
  }

  void _applySuggestionPreset(String query) {
    _placeController.text = query;
    _placeController.selection = TextSelection.collapsed(offset: query.length);
    _onPlaceQueryChanged(query);
  }

  Future<void> _toggleFollow(_FriendSearchItem target, bool inTopList) async {
    HapticFeedback.selectionClick();
    final nextState = !target.isFollowing;
    setState(() {
      if (inTopList) {
        _topPeople = _topPeople
            .map(
              (item) => item.id == target.id
                  ? item.copyWith(isFollowing: nextState)
                  : item,
            )
            .toList();
      } else {
        _peopleYouMayKnow = _peopleYouMayKnow
            .map(
              (item) => item.id == target.id
                  ? item.copyWith(isFollowing: nextState)
                  : item,
            )
            .toList();
      }
    });

    if (!CredsApiService.instance.hasSession) return;
    try {
      if (nextState) {
        await CredsApiService.instance.followUser(target.id);
      } else {
        await CredsApiService.instance.unfollowUser(target.id);
      }
    } on CredsApiException {
      // Respaldo optimista offline.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(title: 'Search'),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.0.rem),
              child: _buildSegmentedTabs(),
            ),
            Expanded(
              child: _tabIndex == 0 ? _buildPlacesTab() : _buildFriendsTab(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedTabs() {
    return Container(
      padding: EdgeInsets.all(0.25.rem),
      decoration: BoxDecoration(
        color: AppColors.inputSurface,
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: Row(
        children: [
          _buildSegmentPill(index: 0, label: 'Places'),
          _buildSegmentPill(index: 1, label: 'Friends'),
        ],
      ),
    );
  }

  Widget _buildSegmentPill({required int index, required String label}) {
    final isSelected = _tabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _tabIndex = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(vertical: 0.625.rem),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(11.0),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlacesTab() {
    final query = _placeController.text.trim();
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(1.5.rem, 0, 1.5.rem, 1.5.rem),
      children: [
        AppSearchBar(
          controller: _placeController,
          hintText: 'Search for a place or area',
          onChanged: _onPlaceQueryChanged,
        ),
        SizedBox(height: 1.5.rem),
        if (query.isEmpty) ...[
          Text(
            'Suggestions to explore',
            style: GoogleFonts.poppins(
              fontSize: 0.9375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.75.rem),
          _buildDiscoverySuggestionTile(
            icon: Icons.workspace_premium_outlined,
            title: 'Top-rated in the area',
            subtitle: 'Highest ranked gyms & studios near Jesús María',
            onTap: () => _applySuggestionPreset('Jesús María'),
          ),
          _buildDiscoverySuggestionTile(
            icon: Icons.fitness_center_rounded,
            title: 'Top-rated by type',
            subtitle: 'Compare gyms, studios and clubs',
            onTap: () => _applySuggestionPreset('Studio'),
          ),
          _buildDiscoverySuggestionTile(
            icon: Icons.self_improvement_rounded,
            title: 'Best by category',
            subtitle: 'Strength, Pilates, Yoga and Running spots',
            onTap: () => _applySuggestionPreset('Pilates'),
          ),
        ] else if (_isSearchingPlaces) ...[
          Padding(
            padding: EdgeInsets.symmetric(vertical: 2.5.rem),
            child: const Center(
              child: CircularProgressIndicator(color: AppColors.primaryAction),
            ),
          ),
        ] else ...[
          Text(
            'Place results',
            style: GoogleFonts.poppins(
              fontSize: 0.9375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.25.rem),
          Text(
            '${_placeResults.length} matches near Jesús María',
            style: GoogleFonts.poppins(
              fontSize: 0.75.rem,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 0.75.rem),
          if (_placeResults.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2.0.rem),
              child: Text(
                'No places matched "$query".',
                style: GoogleFonts.poppins(
                  fontSize: 0.875.rem,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            ..._placeResults.asMap().entries.map((entry) {
              final index = entry.key;
              final place = entry.value;
              final isSaved = _bookmarkedIds.contains(place.id);
              final rating = (9.6 - (index * 0.3)).clamp(7.8, 9.8);
              return AppRankedPlaceRow(
                title: place.name,
                subtitle: '${place.activitiesLabel} · ${place.neighborhood}',
                secondaryLine: place.address.isNotEmpty ? place.address : null,
                rating: rating,
                isBookmarked: isSaved,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PlaceDetailScreen(
                      placeId: place.id,
                      placeName: place.name,
                      categorySubtitle: place.activitiesLabel,
                      location: '${place.neighborhood}, Lima',
                      overallRating: rating,
                      initiallyBookmarked: isSaved,
                    ),
                  ),
                ),
                onBookmarkTap: () async {
                  final res = await AddFavoriteSheet.show(
                    context,
                    placeId: place.id,
                    placeName: place.name,
                    placeCategory: place.shortCategory,
                    fullLocation: '${place.neighborhood}, Lima',
                    isEditing: isSaved,
                  );
                  if (res == null || !mounted) return;
                  setState(() {
                    if (res.removed) {
                      _bookmarkedIds.remove(place.id);
                    } else {
                      _bookmarkedIds.add(place.id);
                    }
                  });
                },
                onAddVisitTap: () async {
                  await AddVisitSheet.show(
                    context,
                    placeId: place.id,
                    placeName: place.name,
                    placeSubtitle:
                        '${place.shortCategory} · ${place.neighborhood}',
                    fullLocation: '${place.neighborhood}, Lima',
                  );
                },
              );
            }),
        ],
      ],
    );
  }

  Widget _buildDiscoverySuggestionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.75.rem),
      child: InkWell(
        onTap: onTap,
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
              Container(
                width: 2.5.rem,
                height: 2.5.rem,
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(10.0),
                ),
                child: Icon(icon, size: 20, color: AppColors.textPrimary),
              ),
              SizedBox(width: 0.875.rem),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 0.875.rem,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 0.125.rem),
                    Text(
                      subtitle,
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

  Widget _buildFriendsTab() {
    final filter = _friendController.text.trim().toLowerCase();
    final filteredMayKnow = _peopleYouMayKnow.where((p) {
      if (filter.isEmpty) return true;
      return p.name.toLowerCase().contains(filter) ||
          p.subtitle.toLowerCase().contains(filter);
    }).toList();
    final filteredTop = _topPeople.where((p) {
      if (filter.isEmpty) return true;
      return p.name.toLowerCase().contains(filter) ||
          p.subtitle.toLowerCase().contains(filter);
    }).toList();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(1.5.rem, 0, 1.5.rem, 1.5.rem),
      children: [
        AppSearchBar(
          controller: _friendController,
          hintText: 'Search by name or username',
          onChanged: _onFriendQueryChanged,
        ),
        SizedBox(height: 1.5.rem),
        Text(
          'People you may know',
          style: GoogleFonts.poppins(
            fontSize: 0.9375.rem,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 0.25.rem),
        ...filteredMayKnow.map(
          (person) => Column(
            children: [
              AppUserActionTile(
                initials: person.initials,
                photoUrl: person.photoUrl,
                name: person.name,
                subtitle: person.subtitle,
                actionLabel: person.isFollowing ? 'Following' : 'Follow',
                isActionFilled: !person.isFollowing,
                onActionTap: () => _toggleFollow(person, false),
              ),
              const Divider(height: 1, color: AppColors.border),
            ],
          ),
        ),
        SizedBox(height: 1.5.rem),
        Text(
          'Top people on Creds',
          style: GoogleFonts.poppins(
            fontSize: 0.9375.rem,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 0.25.rem),
        ...filteredTop.map(
          (person) => Column(
            children: [
              AppUserActionTile(
                initials: person.initials,
                photoUrl: person.photoUrl,
                name: person.name,
                subtitle: person.subtitle,
                actionLabel: person.isFollowing ? 'Following' : 'Follow',
                isActionFilled: !person.isFollowing,
                onActionTap: () => _toggleFollow(person, true),
              ),
              const Divider(height: 1, color: AppColors.border),
            ],
          ),
        ),
        SizedBox(height: 1.5.rem),
        AppButton(
          text: 'Invite friends',
          variant: AppButtonVariant.secondary,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  InviteFriendsScreen(handle: widget.currentUserHandle),
            ),
          ),
        ),
      ],
    );
  }
}

class _FriendSearchItem {
  final String id;
  final String initials;
  final String name;
  final String subtitle;
  final String? photoUrl;
  final bool isFollowing;

  const _FriendSearchItem({
    required this.id,
    required this.initials,
    required this.name,
    required this.subtitle,
    this.photoUrl,
    this.isFollowing = false,
  });

  _FriendSearchItem copyWith({bool? isFollowing}) {
    return _FriendSearchItem(
      id: id,
      initials: initials,
      name: name,
      subtitle: subtitle,
      photoUrl: photoUrl,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}

/// Pantalla de Filtros Avanzados del Mapa (`05 Exploracion con mapas/06.png`).
class ExploreMoreFiltersScreen extends StatefulWidget {
  final ExploreFilterState initialState;

  const ExploreMoreFiltersScreen({
    super.key,
    this.initialState = const ExploreFilterState(),
  });

  @override
  State<ExploreMoreFiltersScreen> createState() =>
      _ExploreMoreFiltersScreenState();
}

class _ExploreMoreFiltersScreenState extends State<ExploreMoreFiltersScreen> {
  static const List<String> _categories = [
    'Strength',
    'Pilates',
    'Yoga',
    'Run',
  ];
  static const List<String> _ratings = [
    'Any',
    '7 or higher',
    '8 or higher',
    '9 or higher',
  ];
  static const List<String> _placeTypes = ['Gym', 'Studio', 'Club'];

  late Set<String> _selectedCategories;
  late String _minimumRating;
  late bool _unvisitedOnly;
  late List<String> _selectedAreas;
  late Set<String> _selectedPlaceTypes;

  @override
  void initState() {
    super.initState();
    _selectedCategories = Set<String>.from(widget.initialState.categories);
    _minimumRating = widget.initialState.minimumRating;
    _unvisitedOnly = widget.initialState.unvisitedOnly;
    _selectedAreas = List<String>.from(widget.initialState.selectedAreas);
    _selectedPlaceTypes = Set<String>.from(widget.initialState.placeTypes);
  }

  void _clearAll() {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedCategories.clear();
      _minimumRating = 'Any';
      _unvisitedOnly = false;
      _selectedAreas.clear();
      _selectedPlaceTypes.clear();
    });
  }

  Future<void> _openAreaPicker() async {
    final picked = await Navigator.of(context).push<List<String>>(
      MaterialPageRoute(
        builder: (_) =>
            ExplorePlacesPickerScreen(initialSelected: _selectedAreas),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _selectedAreas = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(
        title: 'More filters',
        actions: [
          TextButton(
            onPressed: _clearAll,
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
                  _buildSectionLabel('Category'),
                  SizedBox(height: 0.625.rem),
                  _buildMultiSelectWrap(
                    options: _categories,
                    selected: _selectedCategories,
                    onToggle: (val) {
                      setState(() {
                        if (!_selectedCategories.remove(val)) {
                          _selectedCategories.add(val);
                        }
                      });
                    },
                  ),
                  SizedBox(height: 1.5.rem),
                  _buildSectionLabel('Minimum rating'),
                  SizedBox(height: 0.625.rem),
                  Wrap(
                    spacing: 0.5.rem,
                    runSpacing: 0.5.rem,
                    children: _ratings.map((option) {
                      final isSelected = _minimumRating == option;
                      return _SelectableFilterPill(
                        label: option,
                        isSelected: isSelected,
                        onTap: () => setState(() => _minimumRating = option),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 1.5.rem),
                  AppSwitchCard(
                    title: 'Unvisited places only',
                    subtitle: "Discover places you haven't visited yet",
                    value: _unvisitedOnly,
                    onChanged: (v) => setState(() => _unvisitedOnly = v),
                  ),
                  SizedBox(height: 1.5.rem),
                  _buildSectionLabel('Location'),
                  SizedBox(height: 0.625.rem),
                  AppSearchBar(
                    readOnly: true,
                    onTap: _openAreaPicker,
                    hintText: _selectedAreas.isEmpty
                        ? 'Search places'
                        : _selectedAreas.join(', '),
                  ),
                  SizedBox(height: 1.5.rem),
                  _buildSectionLabel('Place type'),
                  SizedBox(height: 0.625.rem),
                  _buildMultiSelectWrap(
                    options: _placeTypes,
                    selected: _selectedPlaceTypes,
                    onToggle: (val) {
                      setState(() {
                        if (!_selectedPlaceTypes.remove(val)) {
                          _selectedPlaceTypes.add(val);
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
              child: AppButton(
                text: 'Apply filters',
                onPressed: () {
                  Navigator.of(context).pop(
                    ExploreFilterState(
                      categories: _selectedCategories,
                      minimumRating: _minimumRating,
                      unvisitedOnly: _unvisitedOnly,
                      selectedAreas: _selectedAreas,
                      placeTypes: _selectedPlaceTypes,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 0.875.rem,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildMultiSelectWrap({
    required List<String> options,
    required Set<String> selected,
    required ValueChanged<String> onToggle,
  }) {
    return Wrap(
      spacing: 0.5.rem,
      runSpacing: 0.5.rem,
      children: options.map((option) {
        return _SelectableFilterPill(
          label: option,
          isSelected: selected.contains(option),
          onTap: () => onToggle(option),
        );
      }).toList(),
    );
  }
}

class _SelectableFilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SelectableFilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(
          horizontal: 0.9375.rem,
          vertical: 0.5.rem,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAction : AppColors.surface,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(
            color: isSelected ? AppColors.primaryAction : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 0.8125.rem,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected ? AppColors.onPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Selector de zonas/distritos para el filtro de ubicación (`05 Exploracion con mapas/07.png`).
class ExplorePlacesPickerScreen extends StatefulWidget {
  final List<String> initialSelected;

  const ExplorePlacesPickerScreen({
    super.key,
    this.initialSelected = const [],
  });

  @override
  State<ExplorePlacesPickerScreen> createState() =>
      _ExplorePlacesPickerScreenState();
}

class _ExplorePlacesPickerScreenState extends State<ExplorePlacesPickerScreen> {
  static const List<({String name, String subtitle})> _areas = [
    (name: 'Jesús María', subtitle: 'Lima · 18 places'),
    (name: 'San Isidro', subtitle: 'Lima · 24 places'),
    (name: 'Miraflores', subtitle: 'Lima · 31 places'),
    (name: 'Barranco', subtitle: 'Lima · 14 places'),
    (name: 'Magdalena del Mar', subtitle: 'Lima · 9 places'),
  ];

  final TextEditingController _searchController = TextEditingController();
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.initialSelected);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final visible = _areas
        .where((a) => query.isEmpty || a.name.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(title: 'Places'),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.0.rem),
              child: AppSearchBar(
                controller: _searchController,
                hintText: 'Search neighborhood or city',
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 1.5.rem),
                itemCount: visible.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: AppColors.border),
                itemBuilder: (_, index) {
                  final area = visible[index];
                  final isPicked = _selected.contains(area.name);
                  return InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        if (!_selected.remove(area.name)) {
                          _selected.add(area.name);
                        }
                      });
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 0.875.rem),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  area.name,
                                  style: GoogleFonts.poppins(
                                    fontSize: 0.9375.rem,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  area.subtitle,
                                  style: GoogleFonts.poppins(
                                    fontSize: 0.75.rem,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            isPicked
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isPicked
                                ? AppColors.primaryAction
                                : AppColors.border,
                            size: 22,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
              child: AppButton(
                text: 'Apply',
                onPressed: () =>
                    Navigator.of(context).pop(_selected.toList()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
