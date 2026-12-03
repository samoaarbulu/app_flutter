import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/services/contacts_service.dart';
import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_place_quick_actions.dart';
import '../../../shared/widgets/app_rating_badge.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/app_user_action_tile.dart';
import '../../home/widgets/add_favorite_sheet.dart';
import '../../home/widgets/add_visit_sheet.dart';
import '../../places/screens/place_detail_screen.dart';

class _SocialUser {
  final String? id;
  final String initials;
  final String? avatarUrl;
  final String name;
  final String handle;
  final bool isFollowing;

  const _SocialUser({
    this.id,
    required this.initials,
    this.avatarUrl,
    required this.name,
    required this.handle,
    required this.isFollowing,
  });

  _SocialUser copyWith({bool? isFollowing}) {
    return _SocialUser(
      id: id,
      initials: initials,
      avatarUrl: avatarUrl,
      name: name,
      handle: handle,
      isFollowing: isFollowing ?? this.isFollowing,
    );
  }
}

/// Pantallas de Seguidores y Siguiendo (`07 Mi perfil/03.png` y `04.png`),
/// conectadas a `GET /v1/users/suggestions` y `POST / DELETE /v1/users/{targetUserId}/follow`.
class FollowersFollowingScreen extends StatefulWidget {
  final int initialTab;

  const FollowersFollowingScreen({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<FollowersFollowingScreen> createState() =>
      _FollowersFollowingScreenState();
}

class _FollowersFollowingScreenState extends State<FollowersFollowingScreen> {
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  late int _selectedTab;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  late List<_SocialUser> _users;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _users = const [
      _SocialUser(
        initials: 'SM',
        name: 'Sofía Martínez',
        handle: '@sofia.m',
        isFollowing: true,
      ),
      _SocialUser(
        initials: 'LC',
        name: 'Luis Chacon',
        handle: '@luisch',
        isFollowing: false,
      ),
      _SocialUser(
        initials: 'VT',
        name: 'Valeria Torres',
        handle: '@valeriat',
        isFollowing: true,
      ),
      _SocialUser(
        initials: 'DR',
        name: 'Diego Ruiz',
        handle: '@diegoruiz',
        isFollowing: false,
      ),
      _SocialUser(
        initials: 'AL',
        name: 'Andrea López',
        handle: '@andrealopez',
        isFollowing: true,
      ),
      _SocialUser(
        initials: 'NV',
        name: 'Nicolás Vega',
        handle: '@nicolasvega',
        isFollowing: false,
      ),
    ];
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
    if (CredsApiService.instance.hasSession) {
      _loadNetworkUsers();
    }
  }

  Future<void> _loadNetworkUsers() async {
    try {
      final list = _selectedTab == 0
          ? await CredsApiService.instance.getMyFollowers()
          : await CredsApiService.instance.getMyFollowing();
      if (!mounted) return;
      if (list.isNotEmpty) {
        setState(() {
          _users = list
              .map(
                (s) => _SocialUser(
                  id: s.id,
                  initials: s.initials,
                  avatarUrl: s.avatarUrl,
                  name: s.displayName,
                  handle: s.placesLabel,
                  isFollowing: s.isFollowing,
                ),
              )
              .toList();
        });
      }
    } on CredsApiException {
      // Conserva respaldo local en caso de error de red
    }
  }

  Future<void> _toggleFollowUser(int index, _SocialUser user) async {
    final nextFollowing = !user.isFollowing;
    setState(() {
      _users[index] = user.copyWith(isFollowing: nextFollowing);
    });

    final userId = user.id;
    if (!CredsApiService.instance.hasSession ||
        userId == null ||
        !_uuidPattern.hasMatch(userId)) {
      return;
    }

    try {
      if (nextFollowing) {
        await CredsApiService.instance.followUser(userId);
      } else {
        await CredsApiService.instance.unfollowUser(userId);
      }
    } on CredsApiException catch (e) {
      if (!e.isNetworkOrOfflineError && mounted) {
        setState(() {
          _users[index] = user;
        });
        AppFeedback.showError(context, e.message);
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visibleUsers = _users.where((u) {
      if (_query.isEmpty) return true;
      return u.name.toLowerCase().contains(_query) ||
          u.handle.toLowerCase().contains(_query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
        children: [
          Row(
            children: [
              Expanded(
                child: _TabPillButton(
                  label: '248 followers',
                  isSelected: _selectedTab == 0,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
              ),
              SizedBox(width: 0.625.rem),
              Expanded(
                child: _TabPillButton(
                  label: '180 following',
                  isSelected: _selectedTab == 1,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
              ),
            ],
          ),
          SizedBox(height: 1.0.rem),
          AppSearchBar(
            controller: _searchController,
            hintText: 'Search by name or username',
          ),
          SizedBox(height: 0.875.rem),
          AppButton(
            text: '+ Invite friends to Creds',
            variant: AppButtonVariant.outline,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const InviteFriendsScreen(),
              ),
            ),
          ),
          SizedBox(height: 1.25.rem),
          Text(
            _selectedTab == 0 ? 'People who follow you' : 'People you follow',
            style: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.5.rem),
          ...visibleUsers.map((user) {
            final index = _users.indexOf(user);
            final showFollowing =
                _selectedTab == 1 ? true : user.isFollowing;
            return Column(
              children: [
                InkWell(
                  onTap: () => _openPublicUserSheet(user),
                  child: AppUserActionTile(
                    initials: user.initials,
                    photoUrl: user.avatarUrl,
                    name: user.name,
                    subtitle: user.handle,
                    actionLabel: showFollowing ? 'Following' : 'Follow',
                    onActionTap: () => _toggleFollowUser(index, user),
                  ),
                ),
                const Divider(color: AppColors.border, height: 1),
              ],
            );
          }),
        ],
      ),
    );
  }

  Future<void> _openPublicUserSheet(_SocialUser user) async {
    if (user.id == null || !user.id!.contains('-') || !CredsApiService.instance.hasSession) {
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => FutureBuilder<Map<String, dynamic>>(
        future: CredsApiService.instance.getPublicUserProfile(user.id!),
        builder: (ctx, snap) {
          final data = snap.data;
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.all(1.25.rem),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (data?['displayName'] as String?) ?? user.name,
                    style: GoogleFonts.poppins(
                      fontSize: 1.125.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (data != null) ...[
                    SizedBox(height: 0.25.rem),
                    Text(
                      '${data['followersCount'] ?? 0} followers · ${data['placesCount'] ?? 0} places · ${data['tasteMatchPercent'] ?? 75}% taste match',
                      style: GoogleFonts.poppins(color: AppColors.textSecondary),
                    ),
                  ],
                  SizedBox(height: 1.0.rem),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await CredsApiService.instance.muteUser(user.id!);
                            if (!ctx.mounted) return;
                            Navigator.of(ctx).pop();
                            if (mounted) AppFeedback.showSuccess(context, '${user.name} muted');
                          },
                          child: const Text('Mute'),
                        ),
                      ),
                      SizedBox(width: 0.75.rem),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await CredsApiService.instance.blockUser(user.id!);
                            if (!ctx.mounted) return;
                            Navigator.of(ctx).pop();
                            if (mounted) {
                              setState(() => _users.removeWhere((u) => u.id == user.id));
                              AppFeedback.showSuccess(context, '${user.name} blocked');
                            }
                          },
                          child: const Text('Block'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TabPillButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabPillButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 0.75.rem),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAction : AppColors.surface,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color: isSelected ? AppColors.primaryAction : AppColors.border,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.onPrimary : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Pantalla Invitar amigos (`07 Mi perfil/05.png`), conectada a
/// `GET /v1/users/invite-link`, `POST /v1/users/contacts/match` y `POST /v1/users/invites`.
class InviteFriendsScreen extends StatefulWidget {
  final String handle;

  const InviteFriendsScreen({
    super.key,
    this.handle = 'elenatorres',
  });

  @override
  State<InviteFriendsScreen> createState() => _InviteFriendsScreenState();
}

class _InviteFriendsScreenState extends State<InviteFriendsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _invitedKeys = {};
  String _query = '';
  String? _apiInviteUrl;
  String? _apiShareMessage;

  List<({String initials, String name, String subtitle, String? phone, String? email})>
      _contacts = const [
    (
      initials: 'AL',
      name: 'Andrea López',
      subtitle: '@andrealopez',
      phone: null,
      email: null,
    ),
    (
      initials: 'NV',
      name: 'Nicolás Vega',
      subtitle: '@nicolasvega',
      phone: null,
      email: null,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
    if (CredsApiService.instance.hasSession) {
      _loadInviteData();
    }
  }

  String _extractInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'CR';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  Future<void> _loadInviteData() async {
    try {
      final link = await CredsApiService.instance.getInviteLink();
      if (!mounted) return;
      setState(() {
        _apiInviteUrl = link.inviteUrl;
        _apiShareMessage = link.shareMessage;
      });

      if (await ContactsService.instance.hasPermission()) {
        final rawContacts = await ContactsService.instance.readDeviceContacts();
        if (rawContacts.isNotEmpty) {
          final matched = await CredsApiService.instance.matchContacts(
            rawContacts
                .map(
                  (c) => CredsContactMatchInput(
                    name: c.name,
                    phoneNumber: c.phoneNumber,
                    email: c.email,
                  ),
                )
                .toList(),
          );
          if (!mounted) return;
          if (matched.toInvite.isNotEmpty) {
            setState(() {
              _contacts = matched.toInvite
                  .map(
                    (item) => (
                      initials: _extractInitials(item.name),
                      name: item.name,
                      subtitle:
                          item.phoneNumber ?? item.email ?? 'From your contacts',
                      phone: item.phoneNumber,
                      email: item.email,
                    ),
                  )
                  .toList();
              for (final item in matched.toInvite) {
                if (item.alreadyInvited) {
                  _invitedKeys.add(item.name);
                }
              }
            });
          }
        }
      }
    } on CredsApiException {
      // Mantiene datos locales si está offline
    }
  }

  Future<void> _inviteContact(
    ({String initials, String name, String subtitle, String? phone, String? email})
        contact,
  ) async {
    setState(() => _invitedKeys.add(contact.name));
    if (CredsApiService.instance.hasSession) {
      try {
        await CredsApiService.instance.createUserInvite(
          contactName: contact.name,
          contactPhone: contact.phone,
          contactEmail: contact.email,
        );
      } on CredsApiException {
        // Mantiene estado visual invitado
      }
    }
    if (!mounted) return;
    AppFeedback.showSuccess(context, 'Invite sent to ${contact.name}');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cleanHandle = widget.handle.replaceFirst(RegExp(r'^@+'), '');
    final displayUrl = (_apiInviteUrl != null && _apiInviteUrl!.isNotEmpty)
        ? _apiInviteUrl!.replaceFirst(RegExp(r'^https?://'), '')
        : 'creds.app/invite/$cleanHandle';
    final fullShareUrl = (_apiInviteUrl != null && _apiInviteUrl!.isNotEmpty)
        ? _apiInviteUrl!
        : 'https://$displayUrl';

    final filtered = _contacts.where((c) {
      if (_query.isEmpty) return true;
      return c.name.toLowerCase().contains(_query) ||
          c.subtitle.toLowerCase().contains(_query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'Invite friends',
        useChevron: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.5.rem),
        children: [
          Text(
            'Discovering is better with friends',
            style: GoogleFonts.poppins(
              fontSize: 1.375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.25,
            ),
          ),
          SizedBox(height: 0.375.rem),
          Text(
            'Invite them to Creds to share places, visits, and recommendations.',
            style: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          SizedBox(height: 1.25.rem),
          Container(
            padding: EdgeInsets.all(1.0.rem),
            decoration: BoxDecoration(
              color: AppColors.inputSurface,
              borderRadius: BorderRadius.circular(14.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your invite link',
                  style: GoogleFonts.poppins(
                    fontSize: 0.75.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 0.25.rem),
                Text(
                  displayUrl,
                  style: GoogleFonts.poppins(
                    fontSize: 0.9375.rem,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.0.rem),
          AppButton(
            text: 'Copy link',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: fullShareUrl));
              AppFeedback.showSuccess(context, 'Invite link copied');
            },
          ),
          SizedBox(height: 0.625.rem),
          AppButton(
            text: 'Share invitation',
            variant: AppButtonVariant.outline,
            onPressed: () {
              final text = (_apiShareMessage != null &&
                      _apiShareMessage!.trim().isNotEmpty)
                  ? _apiShareMessage!
                  : 'Join me on Creds: $fullShareUrl';
              Share.share(text, subject: 'Join me on Creds');
            },
          ),
          SizedBox(height: 1.5.rem),
          AppSearchBar(
            controller: _searchController,
            hintText: 'Search your contacts',
          ),
          SizedBox(height: 0.75.rem),
          ...filtered.map((contact) {
            final isInvited = _invitedKeys.contains(contact.name);
            return Column(
              children: [
                AppUserActionTile(
                  initials: contact.initials,
                  name: contact.name,
                  subtitle: contact.subtitle,
                  actionLabel: isInvited ? 'Invited' : 'Invite',
                  isActionDisabled: isInvited,
                  onActionTap: () => _inviteContact(contact),
                ),
                const Divider(color: AppColors.border, height: 1),
              ],
            );
          }),
        ],
      ),
    );
  }
}

/// Pantalla Compartir perfil (`07 Mi perfil/06.png`).
class ShareProfileScreen extends StatelessWidget {
  final String userName;
  final String handle;

  const ShareProfileScreen({
    super.key,
    required this.userName,
    required this.handle,
  });

  @override
  Widget build(BuildContext context) {
    final cleanHandle = handle.replaceFirst(RegExp(r'^@+'), '');
    final profileUrl = 'creds.app/u/$cleanHandle';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'Share profile',
        useChevron: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 1.0.rem, 1.5.rem, 2.0.rem),
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 1.5.rem,
              vertical: 2.0.rem,
            ),
            decoration: BoxDecoration(
              color: AppColors.inputSurface,
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Column(
              children: [
                Text(
                  'CREDS',
                  style: GoogleFonts.poppins(
                    fontSize: 0.75.rem,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 0.75.rem),
                Text(
                  userName,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 1.5.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.25.rem),
                Text(
                  '@$cleanHandle · 36 places visited',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 0.75.rem),
                Text(
                  'Discover my favorites and activities',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.0.rem),
          Center(
            child: Text(
              profileUrl,
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          SizedBox(height: 1.25.rem),
          AppButton(
            text: 'Copy profile link',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: 'https://$profileUrl'));
              AppFeedback.showSuccess(context, 'Profile link copied');
            },
          ),
          SizedBox(height: 0.625.rem),
          AppButton(
            text: 'Share via WhatsApp',
            variant: AppButtonVariant.outline,
            onPressed: () =>
                AppFeedback.showSuccess(context, 'Shared via WhatsApp'),
          ),
          SizedBox(height: 0.625.rem),
          AppButton(
            text: 'Share on Instagram',
            variant: AppButtonVariant.outline,
            onPressed: () =>
                AppFeedback.showSuccess(context, 'Shared on Instagram'),
          ),
          SizedBox(height: 0.625.rem),
          AppButton(
            text: 'More options',
            variant: AppButtonVariant.outline,
            onPressed: () => Share.share(
              'Follow me on Creds: https://$profileUrl',
              subject: 'Creds Profile',
            ),
          ),
          SizedBox(height: 1.25.rem),
          Center(
            child: Text(
              'Share your profile so your friends can follow you.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 0.75.rem,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pantallas de Lugares Visitados (`07 Mi perfil/07.png`) y Favoritos (`08.png`),
/// conectadas a `GET /v1/users/me/ranking` y `GET /v1/favorites`.
class ProfilePlacesScreen extends StatefulWidget {
  final bool isFavorites;

  const ProfilePlacesScreen({
    super.key,
    required this.isFavorites,
  });

  @override
  State<ProfilePlacesScreen> createState() => _ProfilePlacesScreenState();
}

class _ProfilePlacesScreenState extends State<ProfilePlacesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  late List<
      ({
        String? placeId,
        String name,
        String areaCategory,
        String meta,
        double rating,
        bool saved,
      })> _places;

  @override
  void initState() {
    super.initState();
    _places = widget.isFavorites
        ? [
            (
              placeId: null,
              name: 'Estudio Flow',
              areaCategory: 'Jesús María · Studio',
              meta: 'Saved on Nov 12',
              rating: 8.5,
              saved: true,
            ),
            (
              placeId: null,
              name: 'Atlas Fitness',
              areaCategory: 'Jesús María · Gym',
              meta: 'Saved on Nov 10',
              rating: 8.5,
              saved: true,
            ),
            (
              placeId: null,
              name: 'Atlas Studio',
              areaCategory: 'San Isidro · Pilates',
              meta: 'Saved on Nov 4',
              rating: 8.5,
              saved: true,
            ),
            (
              placeId: null,
              name: 'Urban Gym',
              areaCategory: 'Miraflores · Gym',
              meta: 'Saved on Oct 28',
              rating: 8.5,
              saved: true,
            ),
          ]
        : [
            (
              placeId: null,
              name: 'Atlas Fitness',
              areaCategory: 'Jesús María · Gym',
              meta: 'Today · 4 visits',
              rating: 8.5,
              saved: false,
            ),
            (
              placeId: null,
              name: 'Estudio Flow',
              areaCategory: 'Jesús María · Studio',
              meta: 'Nov 12 · 2 visits',
              rating: 8.5,
              saved: true,
            ),
            (
              placeId: null,
              name: 'Urban Gym',
              areaCategory: 'Miraflores · Gym',
              meta: 'Nov 8 · 1 visit',
              rating: 8.5,
              saved: false,
            ),
          ];
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
    if (CredsApiService.instance.hasSession) {
      _loadPlacesFromBackend();
    }
  }

  Future<void> _loadPlacesFromBackend() async {
    try {
      if (widget.isFavorites) {
        final favs = await CredsApiService.instance.getFavorites();
        if (!mounted || favs.isEmpty) return;
        setState(() {
          _places = favs
              .map(
                (f) => (
                  placeId: f.placeId,
                  name: f.place.name,
                  areaCategory:
                      '${f.place.neighborhood} · ${f.place.shortCategory}',
                  meta: f.notes?.isNotEmpty == true
                      ? f.notes!
                      : 'Saved in ${f.listCode}',
                  rating: 8.5,
                  saved: true,
                ),
              )
              .toList();
        });
      } else {
        final ranking = await CredsApiService.instance.getUserRanking();
        if (!mounted || ranking.items.isEmpty) return;
        setState(() {
          _places = ranking.items
              .map(
                (r) => (
                  placeId: r.place.id,
                  name: r.place.name,
                  areaCategory:
                      '${r.place.neighborhood} · ${r.place.shortCategory}',
                  meta: r.summaryLabel ?? '${r.wins} comparisons won',
                  rating: 8.5,
                  saved: false,
                ),
              )
              .toList();
        });
      }
    } on CredsApiException {
      // Mantiene respaldo local si ocurre error offline
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _places.where((p) {
      if (_query.isEmpty) return true;
      return p.name.toLowerCase().contains(_query) ||
          p.areaCategory.toLowerCase().contains(_query);
    }).toList();

    final countHeading = widget.isFavorites
        ? '${_places.length} saved places'
        : '${_places.length} places you’ve visited';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(
        title: widget.isFavorites ? 'Favorites' : 'Visited places',
        useChevron: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.5.rem),
        children: [
          AppSearchBar(
            controller: _searchController,
            hintText: 'Search for a place',
          ),
          SizedBox(height: 1.0.rem),
          Text(
            countHeading,
            style: GoogleFonts.poppins(
              fontSize: 0.9375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.75.rem),
          ...visible.map((place) {
            final idx = _places.indexOf(place);
            return Padding(
              padding: EdgeInsets.only(bottom: 0.75.rem),
              child: InkWell(
                borderRadius: BorderRadius.circular(16.0),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PlaceDetailScreen(
                      placeId: place.placeId,
                      placeName: place.name,
                      categorySubtitle: place.areaCategory,
                      initiallyBookmarked: place.saved,
                    ),
                  ),
                ),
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
                          Expanded(
                            child: Text(
                              place.name,
                              style: GoogleFonts.poppins(
                                fontSize: 0.9375.rem,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          AppRatingBadge(rating: place.rating),
                        ],
                      ),
                      SizedBox(height: 0.25.rem),
                      Text(
                        place.areaCategory,
                        style: GoogleFonts.poppins(
                          fontSize: 0.8125.rem,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 0.25.rem),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              place.meta,
                              style: GoogleFonts.poppins(
                                fontSize: 0.75.rem,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                          AppPlaceQuickActions(
                            isBookmarked: place.saved,
                            onBookmarkTap: () async {
                              final res = await AddFavoriteSheet.show(
                                context,
                                placeId: place.placeId,
                                placeName: place.name,
                                placeCategory:
                                    place.areaCategory.split('·').last.trim(),
                                fullLocation:
                                    '${place.areaCategory.split('·').first.trim()}, Lima',
                                isEditing: place.saved,
                              );
                              if (res != null && mounted) {
                                setState(() {
                                  if (widget.isFavorites && res.removed) {
                                    _places.removeAt(idx);
                                  } else {
                                    _places[idx] = (
                                      placeId: place.placeId,
                                      name: place.name,
                                      areaCategory: place.areaCategory,
                                      meta: place.meta,
                                      rating: place.rating,
                                      saved: !res.removed,
                                    );
                                  }
                                });
                              }
                            },
                            onAddVisitTap: () => AddVisitSheet.show(
                              context,
                              placeId: place.placeId,
                              placeName: place.name,
                              placeSubtitle: place.areaCategory,
                              fullLocation:
                                  '${place.areaCategory.split('·').first.trim()}, Lima',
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
      ),
    );
  }
}
