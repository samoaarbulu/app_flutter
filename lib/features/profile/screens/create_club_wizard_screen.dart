import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/media_service.dart';
import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/app_surface_field.dart';
import '../../../shared/widgets/app_user_action_tile.dart';
import '../../../shared/widgets/app_wizard_step_header.dart';

/// Asistente de 3 pasos para crear un club (`07 Mi perfil/11 Perfil Club/01–04.png`).
class CreateClubWizardScreen extends StatefulWidget {
  const CreateClubWizardScreen({super.key});

  @override
  State<CreateClubWizardScreen> createState() => _CreateClubWizardScreenState();
}

class _CreateClubWizardScreenState extends State<CreateClubWizardScreen> {
  static const _categories = [
    (label: 'Cross training', icon: Icons.bolt_rounded),
    (label: 'Strength', icon: Icons.fitness_center_rounded),
    (label: 'Yoga / Pilates', icon: Icons.self_improvement_rounded),
    (label: 'Group classes', icon: Icons.groups_rounded),
    (label: 'Running', icon: Icons.directions_run_rounded),
    (label: 'Cycling', icon: Icons.directions_bike_rounded),
  ];

  int _step = 1;
  String _selectedCategory = 'Strength';
  PickedImage? _clubPhoto;
  final TextEditingController _nameController =
      TextEditingController(text: 'Creds on the move');
  final TextEditingController _descriptionController = TextEditingController(
    text:
        'A space to train, discover places, and motivate each other in Lima.',
  );
  final TextEditingController _locationController =
      TextEditingController(text: 'Jesús María, Lima');
  bool _acceptedGuidelines = true;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (_step > 1) {
      setState(() => _step--);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _pickClubPhoto() async {
    final picked = await MediaService.instance.pickImageFromGallery();
    if (picked != null && mounted) {
      setState(() => _clubPhoto = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(
        title: 'Create a club',
        useChevron: true,
        onBack: _handleBack,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.5.rem),
                children: [
                  if (_step == 1) ...[
                    const AppWizardStepHeader(
                      currentStep: 1,
                      totalSteps: 3,
                      title: 'What brings you together?',
                      subtitle: 'Choose your club’s main category.',
                    ),
                    SizedBox(height: 1.25.rem),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _categories.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 0.75.rem,
                        mainAxisSpacing: 0.75.rem,
                        childAspectRatio: 1.45,
                      ),
                      itemBuilder: (_, index) {
                        final cat = _categories[index];
                        final isSelected = _selectedCategory == cat.label;
                        return InkWell(
                          borderRadius: BorderRadius.circular(16.0),
                          onTap: () =>
                              setState(() => _selectedCategory = cat.label),
                          child: Container(
                            padding: EdgeInsets.all(0.875.rem),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.inputSurface
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(16.0),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryAction
                                    : AppColors.border,
                                width: isSelected ? 1.4 : 1.0,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(
                                      cat.icon,
                                      size: 20,
                                      color: AppColors.textPrimary,
                                    ),
                                    Icon(
                                      isSelected
                                          ? Icons.radio_button_checked_rounded
                                          : Icons.radio_button_off_rounded,
                                      size: 18,
                                      color: isSelected
                                          ? AppColors.primaryAction
                                          : AppColors.textMuted,
                                    ),
                                  ],
                                ),
                                Text(
                                  cat.label,
                                  style: GoogleFonts.poppins(
                                    fontSize: 0.8125.rem,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ] else if (_step == 2) ...[
                    const AppWizardStepHeader(
                      currentStep: 2,
                      totalSteps: 3,
                      title: 'Give your club an identity',
                    ),
                    SizedBox(height: 1.5.rem),
                    Center(
                      child: GestureDetector(
                        onTap: _pickClubPhoto,
                        child: Container(
                          width: 6.25.rem,
                          height: 6.25.rem,
                          decoration: BoxDecoration(
                            color: AppColors.inputSurface,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.border),
                            image: _clubPhoto != null
                                ? DecorationImage(
                                    image: MemoryImage(_clubPhoto!.bytes),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _clubPhoto == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.add_rounded,
                                      color: AppColors.textPrimary,
                                      size: 24,
                                    ),
                                    Text(
                                      'Add photo',
                                      style: GoogleFonts.poppins(
                                        fontSize: 0.75.rem,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                )
                              : null,
                        ),
                      ),
                    ),
                    SizedBox(height: 1.5.rem),
                    AppSurfaceField(
                      label: 'Club name',
                      controller: _nameController,
                    ),
                    SizedBox(height: 1.0.rem),
                    AppSurfaceField(
                      label: 'Description',
                      controller: _descriptionController,
                      maxLines: 3,
                    ),
                    SizedBox(height: 0.625.rem),
                    Text(
                      'The name, photo, and description will appear on your club’s profile.',
                      style: GoogleFonts.poppins(
                        fontSize: 0.75.rem,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ] else ...[
                    const AppWizardStepHeader(
                      currentStep: 3,
                      totalSteps: 3,
                      title: 'Where do you meet?',
                      subtitle: 'Select your club’s main area.',
                    ),
                    SizedBox(height: 1.25.rem),
                    AppSurfaceField(
                      label: 'Search location',
                      controller: _locationController,
                      onChanged: (_) => setState(() {}),
                    ),
                    SizedBox(height: 1.0.rem),
                    Container(
                      height: 9.5.rem,
                      decoration: BoxDecoration(
                        color: AppColors.inputSurface,
                        borderRadius: BorderRadius.circular(16.0),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Center(
                        child: Container(
                          width: 2.5.rem,
                          height: 2.5.rem,
                          decoration: const BoxDecoration(
                            color: AppColors.primaryAction,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.location_on_rounded,
                            color: AppColors.onPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 1.0.rem),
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
                            '● ${_locationController.text.trim()}, Peru',
                            style: GoogleFonts.poppins(
                              fontSize: 0.875.rem,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 0.25.rem),
                          Text(
                            'This will be your club’s public location.',
                            style: GoogleFonts.poppins(
                              fontSize: 0.75.rem,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 1.0.rem),
                    InkWell(
                      onTap: () => setState(
                        () => _acceptedGuidelines = !_acceptedGuidelines,
                      ),
                      borderRadius: BorderRadius.circular(8.0),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 0.375.rem),
                        child: Row(
                          children: [
                            Icon(
                              _acceptedGuidelines
                                  ? Icons.check_box_rounded
                                  : Icons.check_box_outline_blank_rounded,
                              color: AppColors.primaryAction,
                              size: 20,
                            ),
                            SizedBox(width: 0.5.rem),
                            Expanded(
                              child: Text(
                                'I accept the community guidelines',
                                style: GoogleFonts.poppins(
                                  fontSize: 0.8125.rem,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
              child: AppButton(
                text: _step < 3 ? 'Continue' : 'Accept and create club',
                onPressed: _step < 3
                    ? () => setState(() => _step++)
                    : (_acceptedGuidelines
                        ? () async {
                            final name = _nameController.text.trim();
                            final loc = '${_locationController.text.trim()}, Peru';
                            final desc = _descriptionController.text.trim();
                            if (CredsApiService.instance.hasSession) {
                              try {
                                await CredsApiService.instance.createClub({
                                  'name': name,
                                  'category': _selectedCategory.toLowerCase(),
                                  'areaLabel': loc,
                                  'description': desc,
                                  'isPublic': true,
                                });
                              } catch (_) {}
                            }
                            if (!context.mounted) return;
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (_) => ClubReadyScreen(
                                  clubName: name,
                                  category: _selectedCategory,
                                  location: loc,
                                  description: desc,
                                ),
                              ),
                            );
                          }
                        : null),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla de éxito de creación de club (`07 Mi perfil/11 Perfil Club/04.png`).
class ClubReadyScreen extends StatefulWidget {
  final String clubName;
  final String category;
  final String location;
  final String description;

  const ClubReadyScreen({
    super.key,
    required this.clubName,
    required this.category,
    required this.location,
    required this.description,
  });

  @override
  State<ClubReadyScreen> createState() => _ClubReadyScreenState();
}

class _ClubReadyScreenState extends State<ClubReadyScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _invited = {};
  String _query = '';

  static const _contacts = [
    (initials: 'AL', name: 'Andrea López', handle: '@andrealopez'),
    (initials: 'NV', name: 'Nicolás Vega', handle: '@nicolasvega'),
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _contacts.where((c) {
      if (_query.isEmpty) return true;
      return c.name.toLowerCase().contains(_query) ||
          c.handle.toLowerCase().contains(_query);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(
        actions: [
          IconButton(
            tooltip: 'Share',
            onPressed: () =>
                AppFeedback.showSuccess(context, 'Club link copied'),
            icon: const Icon(
              Icons.ios_share_rounded,
              color: AppColors.textPrimary,
              size: 21,
            ),
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 2.0.rem),
        children: [
          const Icon(
            Icons.check_rounded,
            size: 40,
            color: AppColors.textPrimary,
          ),
          SizedBox(height: 0.75.rem),
          Text(
            'Your club is ready!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 1.5.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.375.rem),
          Text(
            'You can now invite friends and start sharing activities.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 0.875.rem,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 1.5.rem),
          Container(
            padding: EdgeInsets.all(1.125.rem),
            decoration: BoxDecoration(
              color: AppColors.inputSurface,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.clubName,
                  style: GoogleFonts.poppins(
                    fontSize: 1.0.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.25.rem),
                Text(
                  widget.category,
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  widget.location,
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 0.5.rem),
                Text(
                  widget.description,
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.5.rem),
          Text(
            'Invite friends to join your club',
            style: GoogleFonts.poppins(
              fontSize: 0.9375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 0.75.rem),
          AppSearchBar(
            controller: _searchController,
            hintText: 'Search your contacts',
          ),
          SizedBox(height: 0.5.rem),
          ...visible.map((contact) {
            final isInvited = _invited.contains(contact.handle);
            return Column(
              children: [
                AppUserActionTile(
                  initials: contact.initials,
                  name: contact.name,
                  subtitle: contact.handle,
                  actionLabel: isInvited ? 'Invited' : 'Invite',
                  onActionTap: () {
                    setState(() => _invited.add(contact.handle));
                    AppFeedback.showSuccess(
                      context,
                      'Invited ${contact.name} to ${widget.clubName}',
                    );
                  },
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
