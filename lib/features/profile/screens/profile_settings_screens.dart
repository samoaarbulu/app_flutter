import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/app_surface_field.dart';
import '../../../shared/widgets/app_switch_card.dart';
import '../../auth/services/auth_service.dart';
import '../../splash/screens/presentacion.dart';
import 'create_club_wizard_screen.dart';

/// Pantalla principal de Ajustes (`07 Mi perfil/10 Menu Perfil/01.png`).
class SettingsScreen extends StatelessWidget {
  final String userName;
  final String handle;

  const SettingsScreen({
    super.key,
    required this.userName,
    required this.handle,
  });

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.only(top: 1.25.rem, bottom: 0.5.rem),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 0.75.rem,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildMenuCard({
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.5.rem),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.0),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: 1.0.rem,
            vertical: 0.875.rem,
          ),
          decoration: BoxDecoration(
            color: AppColors.inputSurface,
            borderRadius: BorderRadius.circular(14.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(width: 0.25.rem),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.textPrimary,
                  ),
                ],
              ),
              if (subtitle != null) ...[
                SizedBox(height: 0.125.rem),
                Text(
                  subtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 0.75.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'Settings',
        useChevron: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 2.0.rem),
        children: [
          // Promo card: Create a club
          Container(
            padding: EdgeInsets.all(1.25.rem),
            decoration: BoxDecoration(
              color: AppColors.inputSurface,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Column(
              children: [
                Text(
                  'Want to create a club?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 1.0.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.25.rem),
                Text(
                  'Bring together people who share your interests.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 1.0.rem),
                AppButton(
                  text: 'Create my club',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CreateClubWizardScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          _buildSectionTitle('Preferences'),
          _buildMenuCard(
            title: 'Notifications',
            subtitle: 'Choose what you receive',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const NotificationsSettingsScreen(),
              ),
            ),
          ),
          _buildMenuCard(
            title: 'Privacy',
            subtitle: 'Visibility and restricted accounts',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const PrivacySettingsScreen(),
              ),
            ),
          ),

          _buildSectionTitle('Information and support'),
          _buildMenuCard(
            title: 'FAQ and help',
            subtitle: 'Answers and contact',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const FaqHelpScreen(),
              ),
            ),
          ),

          _buildSectionTitle('Account management'),
          _buildMenuCard(
            title: 'Change password',
            onTap: () => _showChangePasswordDialog(context),
          ),
          _buildMenuCard(
            title: 'Log out',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => LogOutScreen(
                  userName: userName,
                  handle: handle,
                ),
              ),
            ),
          ),
          _buildMenuCard(
            title: 'Delete account',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const DeleteAccountScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog(BuildContext context) async {
    final currentCtrl = TextEditingController();
    final nextCtrl = TextEditingController();
    bool saving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          title: const Text('Change password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Current password (if set)',
                ),
              ),
              TextField(
                controller: nextCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New password (min 8 chars)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: saving
                  ? null
                  : () async {
                      setModalState(() => saving = true);
                      try {
                        await CredsApiService.instance.changePassword(
                          currentPassword: currentCtrl.text,
                          newPassword: nextCtrl.text,
                        );
                        if (!ctx.mounted) return;
                        Navigator.of(ctx).pop();
                        if (context.mounted) {
                          AppFeedback.showSuccess(
                            context,
                            'Password updated',
                          );
                        }
                      } on CredsApiException catch (e) {
                        setModalState(() => saving = false);
                        if (context.mounted) {
                          AppFeedback.showError(context, e.message);
                        }
                      }
                    },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla Notificaciones (`07 Mi perfil/10 Menu Perfil/02.png`).
class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() =>
      _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState
    extends State<NotificationsSettingsScreen> {
  late bool _newFollowers;
  late bool _reactions;
  late bool _recommendations;
  late bool _clubActivity;
  late bool _monthlySummary;

  @override
  void initState() {
    super.initState();
    final u = CredsApiService.instance.currentUser;
    _newFollowers = u?.notifyNewFollowers ?? true;
    _reactions = u?.notifyReactionsComments ?? true;
    _recommendations = u?.notifyRecommendations ?? true;
    _clubActivity = u?.notifyClubActivity ?? true;
    _monthlySummary = u?.notifyMonthlySummary ?? true;
  }

  Future<void> _saveNotifications() async {
    if (!CredsApiService.instance.hasSession) return;
    try {
      await CredsApiService.instance.updateUserSettings(
        notifyNewFollowers: _newFollowers,
        notifyReactionsComments: _reactions,
        notifyRecommendations: _recommendations,
        notifyClubActivity: _clubActivity,
        notifyMonthlySummary: _monthlySummary,
      );
    } on CredsApiException catch (e) {
      if (mounted && !e.isNetworkOrOfflineError) {
        AppFeedback.showError(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'Notifications',
        useChevron: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 2.0.rem),
        children: [
          Text(
            'Choose what you receive',
            style: GoogleFonts.poppins(
              fontSize: 1.25.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.25.rem),
          Text(
            'Turn each notification type on or off.',
            style: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 1.25.rem),
          AppSwitchCard(
            title: 'New followers',
            subtitle: 'When someone starts following you.',
            value: _newFollowers,
            onChanged: (v) {
              setState(() => _newFollowers = v);
              _saveNotifications();
            },
          ),
          SizedBox(height: 0.625.rem),
          AppSwitchCard(
            title: 'Reactions and comments',
            subtitle: 'Interactions with your activity.',
            value: _reactions,
            onChanged: (v) {
              setState(() => _reactions = v);
              _saveNotifications();
            },
          ),
          SizedBox(height: 0.625.rem),
          AppSwitchCard(
            title: 'Recommendations',
            subtitle: 'Replies to your requests.',
            value: _recommendations,
            onChanged: (v) {
              setState(() => _recommendations = v);
              _saveNotifications();
            },
          ),
          SizedBox(height: 0.625.rem),
          AppSwitchCard(
            title: 'Club activity',
            subtitle: 'Updates from your communities.',
            value: _clubActivity,
            onChanged: (v) {
              setState(() => _clubActivity = v);
              _saveNotifications();
            },
          ),
          SizedBox(height: 0.625.rem),
          AppSwitchCard(
            title: 'Monthly summary',
            subtitle: 'Your monthly activity on Creds.',
            value: _monthlySummary,
            onChanged: (v) {
              setState(() => _monthlySummary = v);
              _saveNotifications();
            },
          ),
          SizedBox(height: 1.25.rem),
          Text(
            'Changes are saved automatically. Manage device permissions in your device settings.',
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

/// Pantalla FAQ y ayuda (`07 Mi perfil/10 Menu Perfil/03.png`).
class FaqHelpScreen extends StatefulWidget {
  const FaqHelpScreen({super.key});

  @override
  State<FaqHelpScreen> createState() => _FaqHelpScreenState();
}

class _FaqHelpScreenState extends State<FaqHelpScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expandedIndices = {};

  static const _faqs = [
    (
      q: 'How does the Creds score work?',
      a: 'Your score evolves from head-to-head comparisons and visits logged by your community.',
    ),
    (
      q: 'How do I add a visit or favorite?',
      a: 'Tap the + or bookmark icon on any place card in Home, Explore, or Place Detail.',
    ),
    (
      q: 'Who can see my lists and activity?',
      a: 'By default your profile is public. You can switch to private anytime in Privacy settings.',
    ),
    (
      q: 'How do I create or join a club?',
      a: 'Open Community or Settings > Create my club to start a group around your favorite discipline.',
    ),
    (
      q: 'How can I update my profile details?',
      a: 'Go to My profile > Edit profile to update your photo, handle, social links, or phone.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'FAQ and help',
        useChevron: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 2.0.rem),
        children: [
          Text(
            'How can we help you?',
            style: GoogleFonts.poppins(
              fontSize: 1.375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 1.0.rem),
          AppSearchBar(
            controller: _searchController,
            hintText: 'Search for a question',
          ),
          SizedBox(height: 1.0.rem),
          ...List.generate(_faqs.length, (idx) {
            final item = _faqs[idx];
            final isOpen = _expandedIndices.contains(idx);
            return Padding(
              padding: EdgeInsets.only(bottom: 0.625.rem),
              child: InkWell(
                borderRadius: BorderRadius.circular(14.0),
                onTap: () => setState(() {
                  if (isOpen) {
                    _expandedIndices.remove(idx);
                  } else {
                    _expandedIndices.add(idx);
                  }
                }),
                child: Container(
                  padding: EdgeInsets.all(1.0.rem),
                  decoration: BoxDecoration(
                    color: AppColors.inputSurface,
                    borderRadius: BorderRadius.circular(14.0),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.q,
                              style: GoogleFonts.poppins(
                                fontSize: 0.875.rem,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            isOpen ? Icons.remove_rounded : Icons.add_rounded,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                        ],
                      ),
                      if (isOpen) ...[
                        SizedBox(height: 0.5.rem),
                        Text(
                          item.a,
                          style: GoogleFonts.poppins(
                            fontSize: 0.8125.rem,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
          SizedBox(height: 1.25.rem),
          Text(
            'Need more help?',
            style: GoogleFonts.poppins(
              fontSize: 1.0.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.25.rem),
          Text(
            'Email us at ayuda@creds.app',
            style: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 0.875.rem),
          AppButton(
            text: 'Contact by email',
            variant: AppButtonVariant.outline,
            onPressed: () =>
                AppFeedback.showSuccess(context, 'Support email copied'),
          ),
        ],
      ),
    );
  }
}

/// Pantalla Privacidad (`07 Mi perfil/10 Menu Perfil/04.png`).
class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  late bool _publicProfile;

  @override
  void initState() {
    super.initState();
    _publicProfile =
        CredsApiService.instance.currentUser?.isPublicProfile ?? true;
  }

  Future<void> _togglePrivacy(bool value) async {
    setState(() => _publicProfile = value);
    if (!CredsApiService.instance.hasSession) return;
    try {
      await CredsApiService.instance.updateUserSettings(isPublicProfile: value);
    } on CredsApiException catch (e) {
      if (mounted && !e.isNetworkOrOfflineError) {
        AppFeedback.showError(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'Privacy',
        useChevron: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 2.0.rem),
        children: [
          Text(
            'Control your privacy',
            style: GoogleFonts.poppins(
              fontSize: 1.375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 1.0.rem),
          AppSwitchCard(
            title: 'Public profile',
            subtitle: 'Let anyone see your places and activity.',
            value: _publicProfile,
            onChanged: _togglePrivacy,
          ),
          SizedBox(height: 0.625.rem),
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
                  'If your profile is private',
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.25.rem),
                Text(
                  'Only approved followers can see your activity and lists.',
                  style: GoogleFonts.poppins(
                    fontSize: 0.75.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.0.rem),
          _PrivacyNavCard(
            title: 'Blocked accounts',
            subtitle: '2 accounts · Cannot interact with you',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const RestrictedAccountsScreen(isBlocked: true),
              ),
            ),
          ),
          SizedBox(height: 0.625.rem),
          _PrivacyNavCard(
            title: 'Muted accounts',
            subtitle: '2 accounts · Their activity is hidden from your feed',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) =>
                    const RestrictedAccountsScreen(isBlocked: false),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrivacyNavCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _PrivacyNavCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.0),
      child: Container(
        padding: EdgeInsets.all(1.0.rem),
        decoration: BoxDecoration(
          color: AppColors.inputSurface,
          borderRadius: BorderRadius.circular(14.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(width: 0.25.rem),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ],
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
    );
  }
}

/// Pantallas Cuentas bloqueadas (`05.png`) y Cuentas silenciadas (`06.png`).
class RestrictedAccountsScreen extends StatefulWidget {
  final bool isBlocked;

  const RestrictedAccountsScreen({
    super.key,
    required this.isBlocked,
  });

  @override
  State<RestrictedAccountsScreen> createState() =>
      _RestrictedAccountsScreenState();
}

class _RestrictedAccountsScreenState extends State<RestrictedAccountsScreen> {
  final List<({String? id, String name, String handle})> _accounts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRestricted();
  }

  Future<void> _loadRestricted() async {
    if (!CredsApiService.instance.hasSession) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final res = await CredsApiService.instance.getRestrictedAccounts();
      final list = (res[widget.isBlocked ? 'blocked' : 'muted'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          const <Map<String, dynamic>>[];
      if (!mounted) return;
      setState(() {
        _accounts
          ..clear()
          ..addAll(
            list.map(
              (item) => (
                id: item['id'] as String?,
                name: (item['displayName'] ?? 'CREDS User') as String,
                handle: item['username'] != null
                    ? '@${item['username']}'
                    : '@creds',
              ),
            ),
          );
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isBlocked ? 'Blocked accounts' : 'Muted accounts';
    final description = widget.isBlocked
        ? 'These people cannot see your profile or interact with you.'
        : 'You will not see their activity. They will not be notified.';
    final buttonText = widget.isBlocked ? 'Unblock' : 'Unmute';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(
        title: title,
        useChevron: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 2.0.rem),
        children: [
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 1.375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.25.rem),
          Text(
            description,
            style: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 1.25.rem),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ..._accounts.map((acc) {
            return Padding(
              padding: EdgeInsets.only(bottom: 0.75.rem),
              child: Container(
                padding: EdgeInsets.all(1.0.rem),
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(14.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      acc.name,
                      style: GoogleFonts.poppins(
                        fontSize: 0.9375.rem,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      acc.handle,
                      style: GoogleFonts.poppins(
                        fontSize: 0.8125.rem,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 0.875.rem),
                    AppButton(
                      text: buttonText,
                      variant: AppButtonVariant.outline,
                      onPressed: () async {
                        if (acc.id != null &&
                            CredsApiService.instance.hasSession) {
                          try {
                            if (widget.isBlocked) {
                              await CredsApiService.instance
                                  .unblockUser(acc.id!);
                            } else {
                              await CredsApiService.instance
                                  .unmuteUser(acc.id!);
                            }
                          } on CredsApiException catch (e) {
                            if (mounted && !e.isNetworkOrOfflineError) {
                              AppFeedback.showError(context, e.message);
                              return;
                            }
                          }
                        }
                        if (!mounted) return;
                        setState(() => _accounts.remove(acc));
                        AppFeedback.showSuccess(
                          context,
                          '${acc.name} updated',
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

/// Pantalla de confirmación Cerrar sesión (`07 Mi perfil/10 Menu Perfil/07.png`).
class LogOutScreen extends StatefulWidget {
  final String userName;
  final String handle;

  const LogOutScreen({
    super.key,
    required this.userName,
    required this.handle,
  });

  @override
  State<LogOutScreen> createState() => _LogOutScreenState();
}

class _LogOutScreenState extends State<LogOutScreen> {
  bool _isSigningOut = false;

  Future<void> _confirmLogOut() async {
    setState(() => _isSigningOut = true);
    try {
      await CredsApiService.instance.logout();
      await AuthService.instance.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PresentationScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      AppFeedback.showError(context, 'Could not log out: $e');
      setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cleanHandle = widget.handle.replaceFirst(RegExp(r'^@+'), '');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'Log out',
        useChevron: true,
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(1.5.rem, 1.0.rem, 1.5.rem, 2.0.rem),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Want to log out?',
              style: GoogleFonts.poppins(
                fontSize: 1.5.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.375.rem),
            Text(
              'Your profile, places, and activity will stay saved. You can log back in anytime.',
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: 1.5.rem),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(1.125.rem),
              decoration: BoxDecoration(
                color: AppColors.inputSurface,
                borderRadius: BorderRadius.circular(14.0),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.userName,
                    style: GoogleFonts.poppins(
                      fontSize: 0.9375.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '@$cleanHandle',
                    style: GoogleFonts.poppins(
                      fontSize: 0.8125.rem,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 1.5.rem),
            AppButton(
              text: 'Yes, log out',
              isLoading: _isSigningOut,
              onPressed: _confirmLogOut,
            ),
            SizedBox(height: 0.625.rem),
            AppButton(
              text: 'Cancel',
              variant: AppButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla Eliminar cuenta (`08.png`) y estado final (`09.png`).
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canDelete = _confirmController.text.trim() == 'DELETE';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'Delete account',
        useChevron: true,
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 2.0.rem),
        children: [
          Text(
            'Before you go',
            style: GoogleFonts.poppins(
              fontSize: 1.5.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.25.rem),
          Text(
            'Deleting your account is permanent.',
            style: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 1.25.rem),
          Container(
            padding: EdgeInsets.all(1.125.rem),
            decoration: BoxDecoration(
              color: AppColors.inputSurface,
              borderRadius: BorderRadius.circular(14.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The following will be deleted:',
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.5.rem),
                Text(
                  '• Your profile and connections\n• Your place lists and favorites\n• Your visits, ratings, and activity',
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                SizedBox(height: 0.625.rem),
                Text(
                  'This action cannot be undone.',
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.25.rem),
          AppSurfaceField(
            label: 'Type DELETE to confirm',
            controller: _confirmController,
            hintText: 'DELETE',
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(height: 1.5.rem),
          AppButton(
            text: 'Permanently delete my account',
            onPressed: canDelete
                ? () async {
                    if (CredsApiService.instance.hasSession) {
                      try {
                        await CredsApiService.instance.deleteMyAccount();
                      } on CredsApiException catch (e) {
                        if (mounted && !e.isNetworkOrOfflineError) {
                          AppFeedback.showError(context, e.message);
                          return;
                        }
                      }
                    }
                    if (!mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const AccountDeletedScreen(),
                      ),
                    );
                  }
                : null,
          ),
          SizedBox(height: 0.625.rem),
          AppButton(
            text: 'Keep my account',
            variant: AppButtonVariant.outline,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class AccountDeletedScreen extends StatelessWidget {
  const AccountDeletedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(
        title: 'Account deleted',
        useChevron: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 1.5.rem),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
              'Your account has been deleted',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 1.5.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.5.rem),
            Text(
              'Thank you for being part of Creds. We hope to see you again.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 2.0.rem),
            AppButton(
              text: 'Go to home',
              onPressed: () async {
                await AuthService.instance.signOut();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const PresentationScreen()),
                  (route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
