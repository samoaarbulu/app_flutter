import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_feed_post_card.dart';
import '../../../shared/widgets/app_filter_chips.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../auth/services/auth_service.dart';
import '../../clubs/screens/clubs_tab.dart';
import '../../explore/screens/explore_tab.dart';
import '../../lists/screens/my_lists_tab.dart';
import '../../places/screens/place_detail_screen.dart';
import '../../places/widgets/post_comments_sheet.dart';
import '../../profile/screens/my_profile_tab.dart';
import '../../profile/screens/profile_social_screens.dart';
import '../models/home_feed_item.dart';
import '../widgets/add_favorite_sheet.dart';
import '../widgets/add_visit_sheet.dart';
import 'new_recommendation_screen.dart';
import 'visit_share_screen.dart';

/// Pantalla principal de la aplicación (`03 Home/01.png`).
///
/// Incluye:
/// - Top bar con wordmark `CREDS`, notificaciones y búsqueda.
/// - Banner de invitación ("Invite 5 friends").
/// - Acceso rápido "Ask for recommendations" con foto o iniciales y nombre del usuario logeado.
/// - Filtros horizontales y feed de calificaciones/reseñas interactivo.
/// - Barra de navegación inferior de 5 pestañas (`Home`, `My lists`, `Explore`, `Club`, `Profile`).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _filters = ['All', 'Following', 'For you'];

  int _selectedNavIndex = 0;
  String _selectedFilter = 'All';
  late List<HomeFeedItem> _feedItems;
  bool _isLoadingFeed = false;

  @override
  void initState() {
    super.initState();
    if (CredsApiService.instance.hasSession) {
      _feedItems = [];
      _loadFeed();
    } else {
      _feedItems = List<HomeFeedItem>.from(HomeFeedItem.sampleItems);
    }
  }

  String _feedTabParamForFilter(String filter) {
    return switch (filter) {
      'Following' => 'following',
      'For you' => 'for_you',
      'Recommendations' => 'recommendations',
      _ => 'all',
    };
  }

  Future<void> _loadFeed() async {
    if (!CredsApiService.instance.hasSession) return;
    setState(() => _isLoadingFeed = true);
    try {
      final feedFuture = CredsApiService.instance.getFeed(
        tab: _feedTabParamForFilter(_selectedFilter),
      );
      final favoritesFuture = CredsApiService.instance
          .getFavorites()
          .catchError((_) => const <CredsFavoriteItem>[]);

      final results = await Future.wait([feedFuture, favoritesFuture]);
      if (!mounted) return;

      final items = results[0] as List<HomeFeedItem>;
      final favorites = results[1] as List<CredsFavoriteItem>;
      final hydratedItems = _hydrateFeedWithFavorites(items, favorites);

      setState(() {
        _feedItems = hydratedItems;
        _isLoadingFeed = false;
      });
    } on CredsApiException catch (e) {
      if (!mounted) return;
      if (e.isNetworkOrOfflineError &&
          CredsApiService.instance.offlineFallbackEnabled) {
        setState(() {
          _feedItems = List<HomeFeedItem>.from(HomeFeedItem.sampleItems);
          _isLoadingFeed = false;
        });
      } else {
        setState(() => _isLoadingFeed = false);
        AppFeedback.showError(context, e.message);
      }
    }
  }

  List<HomeFeedItem> _hydrateFeedWithFavorites(
    List<HomeFeedItem> items,
    List<CredsFavoriteItem> favorites,
  ) {
    if (favorites.isEmpty) return items;

    final byPlaceId = <String, CredsFavoriteItem>{};
    final byPlaceName = <String, CredsFavoriteItem>{};
    for (final fav in favorites) {
      if (fav.placeId.trim().isNotEmpty) {
        byPlaceId[fav.placeId.trim()] = fav;
      }
      final nameKey = fav.place.name.trim().toLowerCase();
      if (nameKey.isNotEmpty) {
        byPlaceName[nameKey] = fav;
      }
    }

    return items.map((item) {
      final fav =
          (item.placeId != null ? byPlaceId[item.placeId!.trim()] : null) ??
          byPlaceName[item.placeName.trim().toLowerCase()];
      if (fav == null) return item;

      return item.copyWith(
        isBookmarked: true,
        favoriteList: _formatCatalogLabel(fav.listCode),
        favoriteTags: fav.tagCodes.map(_formatCatalogLabel).toList(),
        favoriteNotes: fav.notes,
      );
    }).toList();
  }

  String _formatCatalogLabel(String rawCode) {
    final cleaned = rawCode.trim().replaceAll('_', ' ');
    if (cleaned.isEmpty) return 'Favorites';
    return cleaned[0].toUpperCase() + cleaned.substring(1);
  }

  /// Obtiene el nombre completo del usuario logeado (o respaldo legible).
  String _resolveLoggedUserName() {
    final apiUser = CredsApiService.instance.currentUser;
    if (apiUser != null) {
      final first = (apiUser.firstName ?? '').trim();
      final last = (apiUser.lastName ?? '').trim();
      final combined = [first, last].where((s) => s.isNotEmpty).join(' ');
      if (combined.isNotEmpty) return combined;
      if (apiUser.displayName.trim().isNotEmpty) {
        return apiUser.displayName.trim();
      }
    }

    final firebaseName = AuthService.instance.currentUser?.displayName?.trim();
    if (firebaseName != null && firebaseName.isNotEmpty) {
      return firebaseName;
    }

    return 'Ana Torres';
  }

  /// Extrae las iniciales de nombre y apellido (ej. "Ana Torres" -> "AT").
  String _extractInitials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CR';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String? _resolveProfilePhotoUrl() {
    final apiAvatar = CredsApiService.instance.currentUser?.avatarUrl?.trim();
    if (apiAvatar != null && apiAvatar.isNotEmpty) {
      return _normalizePhotoUrl(apiAvatar);
    }
    final firebasePhoto = AuthService.instance.currentUser?.photoURL?.trim();
    if (firebasePhoto != null && firebasePhoto.isNotEmpty) {
      return _normalizePhotoUrl(firebasePhoto);
    }
    return null;
  }

  String _resolveLoggedUsername(String fullName) {
    final apiUsername = CredsApiService.instance.currentUser?.username?.trim();
    if (apiUsername != null && apiUsername.isNotEmpty) {
      return apiUsername;
    }

    final email =
        CredsApiService.instance.currentUser?.email ??
        AuthService.instance.currentUser?.email;
    if (email != null && email.contains('@')) {
      final prefix = email.split('@').first.trim();
      if (prefix.isNotEmpty) return prefix;
    }

    final normalized = fullName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '.')
        .replaceAll(RegExp(r'^\.+|\.+$'), '');
    return normalized.isNotEmpty ? normalized : 'ana.torres';
  }

  Future<void> _openNewRecommendation({
    required String userName,
    required String initials,
    required PickedImage? customPhoto,
    required String? photoUrl,
  }) async {
    final username = _resolveLoggedUsername(userName);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NewRecommendationScreen(
          userName: userName,
          username: username,
          initials: initials,
          customPhoto: customPhoto,
          photoUrl: photoUrl,
          onPosted: (item) {
            if (!mounted) return;
            setState(() => _feedItems.insert(0, item));
          },
        ),
      ),
    );
  }

  Future<void> _openAddVisitFlow({
    required HomeFeedItem item,
    required String userName,
    required String initials,
    required PickedImage? customPhoto,
    required String? photoUrl,
  }) async {
    final primaryActivity = item.activitiesText.split(',').first.trim();
    final district = item.location.split(',').first.trim();
    final subtitle = primaryActivity.isNotEmpty
        ? '$primaryActivity · $district'
        : district;

    final result = await AddVisitSheet.show(
      context,
      placeId: item.placeId,
      placeName: item.placeName,
      placeSubtitle: subtitle,
      fullLocation: item.location,
    );
    if (result == null || !mounted) return;

    final newVisitItem = HomeFeedItem(
      id: 'visit_${DateTime.now().millisecondsSinceEpoch}',
      authorName: userName,
      authorInitials: initials,
      actionVerb: 'rated',
      placeName: result.placeName,
      rating: result.rating,
      location: result.location,
      tags: result.tags,
      notes: result.notes.isNotEmpty
          ? result.notes
          : 'Added to ${result.listCategory} list.',
      activitiesText: result.activities.isNotEmpty
          ? result.activities.join(', ')
          : result.listCategory,
      likesCount: 0,
      commentsCount: 0,
      timestampLabel: 'Just now',
      category: 'Following',
    );

    setState(() => _feedItems.insert(0, newVisitItem));

    final username = _resolveLoggedUsername(userName);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VisitShareScreen(
          userName: userName,
          username: username,
          initials: initials,
          customPhoto: customPhoto,
          photoUrl: photoUrl,
          placeName: result.placeName,
          location: result.location,
          rating: result.rating,
        ),
      ),
    );
  }

  String _normalizePhotoUrl(String rawUrl) {
    if (kIsWeb && rawUrl.contains('googleusercontent.com')) {
      return 'https://images.weserv.nl/?url=${Uri.encodeComponent(rawUrl)}';
    }
    return rawUrl;
  }

  List<HomeFeedItem> get _filteredItems {
    if (_selectedFilter == 'All') return _feedItems;
    return _feedItems
        .where((item) => item.category == _selectedFilter)
        .toList();
  }

  Future<void> _toggleLike(HomeFeedItem target) async {
    HapticFeedback.selectionClick();
    final nextLiked = !target.isLiked;
    setState(() {
      _feedItems = _feedItems.map((item) {
        if (item.id != target.id) return item;
        return item.copyWith(
          isLiked: nextLiked,
          likesCount: nextLiked ? item.likesCount + 1 : item.likesCount - 1,
        );
      }).toList();
    });

    if (!CredsApiService.instance.hasSession) return;
    try {
      if (nextLiked) {
        await CredsApiService.instance.likeFeedItem(
          targetType: target.targetType,
          targetId: target.id,
        );
      } else {
        await CredsApiService.instance.unlikeFeedItem(
          targetType: target.targetType,
          targetId: target.id,
        );
      }
    } on CredsApiException catch (e) {
      if (!e.isNetworkOrOfflineError && mounted) {
        setState(() {
          _feedItems = _feedItems.map((item) {
            if (item.id != target.id) return item;
            return target;
          }).toList();
        });
        AppFeedback.showError(context, e.message);
      }
    }
  }

  Future<void> _toggleBookmark(HomeFeedItem target) async {
    HapticFeedback.selectionClick();
    final primaryCategory = target.activitiesText.split(',').first.trim();
    final result = await AddFavoriteSheet.show(
      context,
      placeId: target.placeId,
      placeName: target.placeName,
      placeCategory: primaryCategory.isNotEmpty ? primaryCategory : 'Gym',
      fullLocation: target.location,
      initialTags: target.tags,
      isEditing: target.isBookmarked,
      initialList: target.favoriteList,
      initialSelectedTags: target.favoriteTags,
      initialNotes: target.favoriteNotes,
    );
    if (result == null || !mounted) return;

    if (result.removed) {
      setState(() {
        _feedItems = _feedItems.map((item) {
          if (item.id != target.id) return item;
          return item.copyWith(isBookmarked: false);
        }).toList();
      });
      AppFeedback.show(
        context,
        '${target.placeName} removed from favorites',
        preferBottom: true,
      );
      return;
    }

    setState(() {
      _feedItems = _feedItems.map((item) {
        if (item.id != target.id) return item;
        return item.copyWith(
          isBookmarked: true,
          favoriteList: result.listName,
          favoriteTags: result.tags,
          favoriteNotes: result.notes,
        );
      }).toList();
    });
    AppFeedback.showSuccess(
      context,
      target.isBookmarked
          ? '${target.placeName} updated in ${result.listName}'
          : '${target.placeName} saved to ${result.listName}',
      preferBottom: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userName = _resolveLoggedUserName();
    final username = _resolveLoggedUsername(userName);
    final initials = _extractInitials(userName);
    final customPhoto = AuthService.instance.customPhoto;
    final photoUrl = _resolveProfilePhotoUrl();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _selectedNavIndex == 0 ? _buildAppBar() : null,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedNavIndex,
          children: [
            _buildHomeFeedTab(
              userName: userName,
              username: username,
              initials: initials,
              customPhoto: customPhoto,
              photoUrl: photoUrl,
            ),
            MyListsTab(
              bookmarkedFeedItems: _feedItems
                  .where((item) => item.isBookmarked)
                  .toList(),
              onToggleFeedBookmark: _toggleBookmark,
            ),
            ExploreTab(
              currentUserHandle: username,
              externalBookmarkedNames: _feedItems
                  .where((item) => item.isBookmarked)
                  .map((item) => item.placeName)
                  .toSet(),
            ),
            ClubsTab(
              currentUserName: userName,
              currentUserInitials: initials,
            ),
            MyProfileTab(
              userName: userName,
              handle: username,
              initials: initials,
              customPhoto: customPhoto,
              photoUrl: photoUrl,
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: 1.5.rem,
      title: Text(
        'CREDS',
        style: GoogleFonts.poppins(
          fontSize: 0.9375.rem, // 15 px
          fontWeight: FontWeight.w800,
          letterSpacing: 2.0,
          color: AppColors.textPrimary,
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          icon: const Icon(
            Icons.notifications_none_rounded,
            color: AppColors.textPrimary,
            size: 24,
          ),
          onPressed: () async {
            await showModalBottomSheet<void>(
              context: context,
              backgroundColor: AppColors.background,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              builder: (ctx) => FutureBuilder<Map<String, dynamic>>(
                future: CredsApiService.instance.hasSession
                    ? CredsApiService.instance.getNotifications()
                    : Future.value(const <String, dynamic>{'items': []}),
                builder: (ctx, snap) {
                  final items =
                      (snap.data?['items'] as List?)?.whereType<Map<String, dynamic>>().toList() ??
                          const <Map<String, dynamic>>[];
                  return SafeArea(
                    child: Padding(
                      padding: EdgeInsets.all(1.25.rem),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Notifications',
                                style: GoogleFonts.poppins(
                                  fontSize: 1.125.rem,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              if (items.isNotEmpty)
                                TextButton(
                                  onPressed: () async {
                                    await CredsApiService.instance
                                        .markAllNotificationsRead();
                                    if (ctx.mounted) Navigator.of(ctx).pop();
                                  },
                                  child: const Text('Mark all read'),
                                ),
                            ],
                          ),
                          if (snap.connectionState == ConnectionState.waiting)
                            const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (items.isEmpty)
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 1.5.rem),
                              child: Text(
                                'No notifications yet.',
                                style: GoogleFonts.poppins(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            )
                          else
                            Flexible(
                              child: ListView.separated(
                                shrinkWrap: true,
                                itemCount: items.length,
                                separatorBuilder: (_, _) =>
                                    const Divider(height: 1),
                                itemBuilder: (_, i) {
                                  final n = items[i];
                                  final unread = n['isRead'] != true;
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(
                                      (n['title'] ?? '') as String,
                                      style: GoogleFonts.poppins(
                                        fontWeight: unread
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                    ),
                                    subtitle: Text((n['body'] ?? '') as String),
                                    onTap: () async {
                                      final id = n['id'] as String?;
                                      if (id != null && unread) {
                                        await CredsApiService.instance
                                            .markNotificationRead(id);
                                      }
                                      if (ctx.mounted) Navigator.of(ctx).pop();
                                    },
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        Padding(
          padding: EdgeInsets.only(right: 0.75.rem),
          child: IconButton(
            tooltip: 'Search',
            icon: const Icon(
              Icons.search_rounded,
              color: AppColors.textPrimary,
              size: 24,
            ),
            onPressed: () => setState(() => _selectedNavIndex = 2),
          ),
        ),
      ],
    );
  }

  Widget _buildHomeFeedTab({
    required String userName,
    required String username,
    required String initials,
    required PickedImage? customPhoto,
    required String? photoUrl,
  }) {
    final visibleItems = CredsApiService.instance.hasSession
        ? _feedItems
        : _filteredItems;

    return RefreshIndicator(
      color: AppColors.primaryAction,
      onRefresh: _loadFeed,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.5.rem),
        children: [
          // 1. Banner oscuro "Invite 5 friends"
          _buildInviteBanner(handle: username),

          SizedBox(height: 1.125.rem),

          // 2. Fila de usuario logeado + "Ask for recommendations"
          _buildRecommendationsComposer(
            userName: userName,
            initials: initials,
            customPhoto: customPhoto,
            photoUrl: photoUrl,
          ),

          SizedBox(height: 1.0.rem),

          // 3. Filtros horizontales
          _buildFilterChips(),

          SizedBox(height: 1.0.rem),

          // 4. Tarjetas del feed
          if (_isLoadingFeed)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2.5.rem),
              child: const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryAction,
                ),
              ),
            )
          else if (visibleItems.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 2.5.rem),
              child: Center(
                child: Text(
                  'No posts in $_selectedFilter yet.',
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            ...visibleItems.map(
              (item) => Padding(
                padding: EdgeInsets.only(bottom: 1.0.rem),
                child: AppFeedPostCard(
                  item: item,
                  onPlaceTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlaceDetailScreen(
                        placeId: item.placeId,
                        placeName: item.placeName,
                        location: item.location,
                        initiallyBookmarked: item.isBookmarked,
                      ),
                    ),
                  ),
                  onLikeTap: () => _toggleLike(item),
                  onBookmarkTap: () => _toggleBookmark(item),
                  onAddTap: () => _openAddVisitFlow(
                    item: item,
                    userName: userName,
                    initials: initials,
                    customPhoto: customPhoto,
                    photoUrl: photoUrl,
                  ),
                  onCommentTap: () async {
                    final added = await PostCommentsSheet.show(
                      context,
                      item: item,
                      currentUserInitials: initials,
                      currentUserName: userName,
                    );
                    if (added > 0 && mounted) {
                      setState(() {
                        _feedItems = _feedItems.map((it) {
                          if (it.id != item.id) return it;
                          return it.copyWith(
                            commentsCount: it.commentsCount + added,
                          );
                        }).toList();
                      });
                    }
                  },
                  onShareTap: () =>
                      AppFeedback.show(context, 'Share coming soon'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInviteBanner({required String handle}) {
    return Material(
      color: AppColors.primaryAction,
      borderRadius: BorderRadius.circular(16.0),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => InviteFriendsScreen(handle: handle),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 1.25.rem,
            vertical: 1.125.rem,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invite 5 friends',
                      style: GoogleFonts.poppins(
                        fontSize: 1.0.rem, // 16 px
                        fontWeight: FontWeight.w700,
                        color: AppColors.onPrimary,
                      ),
                    ),
                    SizedBox(height: 0.25.rem),
                    Text(
                      'This will unlock more activities in Creds',
                      style: GoogleFonts.poppins(
                        fontSize: 0.8125.rem, // 13 px
                        fontWeight: FontWeight.w400,
                        color: AppColors.onPrimary.withValues(alpha: 0.78),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 0.75.rem),
              const Icon(
                Icons.add_rounded,
                color: AppColors.onPrimary,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecommendationsComposer({
    required String userName,
    required String initials,
    required PickedImage? customPhoto,
    required String? photoUrl,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        UserAvatar(
          size: 2.75.rem, // 44 px
          initials: initials,
          customPhoto: customPhoto,
          photoUrl: photoUrl,
        ),
        SizedBox(width: 0.75.rem),
        Expanded(
          child: Material(
            color: AppColors.inputSurface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.0),
              side: const BorderSide(color: AppColors.border, width: 1.0),
            ),
            child: InkWell(
              onTap: () => _openNewRecommendation(
                userName: userName,
                initials: initials,
                customPhoto: customPhoto,
                photoUrl: photoUrl,
              ),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: 1.0.rem,
                  vertical: 0.8125.rem,
                ),
                child: Text(
                  'Ask your people',
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem, // 14 px
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return AppFilterChips(
      options: _filters,
      selected: _selectedFilter,
      onSelected: (filter) {
        setState(() => _selectedFilter = filter);
        if (CredsApiService.instance.hasSession) {
          _loadFeed();
        }
      },
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.8)),
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedNavIndex,
        onTap: (index) => setState(() => _selectedNavIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.background,
        elevation: 0,
        selectedItemColor: AppColors.textPrimary,
        unselectedItemColor: AppColors.textMuted,
        selectedLabelStyle: GoogleFonts.poppins(
          fontSize: 0.6875.rem, // 11 px
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 0.6875.rem,
          fontWeight: FontWeight.w500,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.format_list_numbered_rounded),
            label: 'My lists',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore_rounded),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups_outlined),
            activeIcon: Icon(Icons.groups_rounded),
            label: 'Community',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
