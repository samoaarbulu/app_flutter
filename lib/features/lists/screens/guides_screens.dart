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
import '../../../shared/widgets/app_share_tray.dart';
import '../../../shared/widgets/app_surface_field.dart';
import '../../../shared/widgets/app_wizard_step_header.dart';
import '../../places/screens/place_detail_screen.dart';

/// Lugar incluido dentro de una guía o lista personal (`08 Mi lista` / `06 Guias`).
class GuidePlaceEntry {
  final String id;
  final String name;
  final String subtitle;
  final String location;
  final double rating;

  const GuidePlaceEntry({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.location,
    required this.rating,
  });
}

/// Modelo de Guía (`08 Mi lista/04.png` y `06 Guias/01–08.png`).
class GuideModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final List<GuidePlaceEntry> places;

  const GuideModel({
    required this.id,
    required this.title,
    required this.description,
    this.location = 'Jesús María, Lima',
    required this.places,
  });

  static const List<GuidePlaceEntry> samplePlacesPool = [
    GuidePlaceEntry(
      id: 'atlas_fitness',
      name: 'Atlas Fitness',
      subtitle: 'Gym · Strength & Pilates',
      location: 'Jesús María, Lima',
      rating: 9.8,
    ),
    GuidePlaceEntry(
      id: 'forma_studio',
      name: 'Forma Studio',
      subtitle: 'Studio · Reformer Pilates',
      location: 'Jesús María, Lima',
      rating: 9.5,
    ),
    GuidePlaceEntry(
      id: 'estudio_flow',
      name: 'Estudio Flow',
      subtitle: 'Studio · Yoga & Breathwork',
      location: 'San Isidro, Lima',
      rating: 9.2,
    ),
    GuidePlaceEntry(
      id: 'urban_gym',
      name: 'Urban Gym',
      subtitle: 'Gym · Functional & HIIT',
      location: 'Jesús María, Lima',
      rating: 8.9,
    ),
    GuidePlaceEntry(
      id: 'tempo_cycling',
      name: 'Tempo Cycling',
      subtitle: 'Studio · Indoor Cycling',
      location: 'Miraflores, Lima',
      rating: 8.6,
    ),
    GuidePlaceEntry(
      id: 'bunker_crossfit',
      name: 'Bunker CrossFit',
      subtitle: 'Box · CrossFit & Conditioning',
      location: 'San Isidro, Lima',
      rating: 8.3,
    ),
  ];
}

/// Lista vertical de una colección de guías (`My guides`, `TOP 10s`, `Updated`, `More guides` — `06 Guias/01, 06, 07, 08.png`).
class GuideCollectionListScreen extends StatelessWidget {
  final String title;
  final List<GuideModel> guides;

  const GuideCollectionListScreen({
    super.key,
    required this.title,
    required this.guides,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(title: title),
      body: SafeArea(
        child: ListView.separated(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.5.rem),
          itemCount: guides.length,
          separatorBuilder: (_, _) => SizedBox(height: 0.75.rem),
          itemBuilder: (context, index) {
            final guide = guides[index];
            return InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => GuideDetailScreen(guide: guide),
                ),
              ),
              borderRadius: BorderRadius.circular(16.0),
              child: Container(
                padding: EdgeInsets.all(1.125.rem),
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(16.0),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            guide.title,
                            style: GoogleFonts.poppins(
                              fontSize: 0.9375.rem,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 0.25.rem),
                          Text(
                            '${guide.places.length} places · ${guide.location}',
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
            );
          },
        ),
      ),
    );
  }
}

/// Asistente de 2 pasos para crear una guía (`06 Guias/02.png` y `03.png`).
class CreateGuideWizardScreen extends StatefulWidget {
  final ValueChanged<GuideModel> onGuideCreated;

  const CreateGuideWizardScreen({
    super.key,
    required this.onGuideCreated,
  });

  @override
  State<CreateGuideWizardScreen> createState() =>
      _CreateGuideWizardScreenState();
}

class _CreateGuideWizardScreenState extends State<CreateGuideWizardScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  int _step = 1;
  final Set<String> _selectedIds = {'atlas_fitness', 'forma_studio'};

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (_step > 1) {
      setState(() => _step--);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _finishCreate() async {
    final chosenPlaces = GuideModel.samplePlacesPool
        .where((p) => _selectedIds.contains(p.id))
        .toList();
    final title = _nameController.text.trim().isEmpty
        ? 'Morning workouts'
        : _nameController.text.trim();
    final description = _descriptionController.text.trim().isEmpty
        ? 'My go-to spots for high energy sessions this month.'
        : _descriptionController.text.trim();
    final location = _locationController.text.trim().isEmpty
        ? 'Jesús María, Lima'
        : _locationController.text.trim();

    String guideId = 'guide_${DateTime.now().millisecondsSinceEpoch}';
    if (CredsApiService.instance.hasSession) {
      try {
        final created = await CredsApiService.instance.createGuide(
          title: title,
          description: description,
          locationLabel: location,
          places: chosenPlaces
              .where((p) => p.id.contains('-'))
              .map((p) => <String, dynamic>{'placeId': p.id})
              .toList(),
        );
        guideId = (created['id'] as String?) ?? guideId;
      } catch (_) {}
    }

    final newGuide = GuideModel(
      id: guideId,
      title: title,
      description: description,
      location: location,
      places: chosenPlaces.isNotEmpty
          ? chosenPlaces
          : GuideModel.samplePlacesPool.take(3).toList(),
    );

    if (!mounted) return;
    widget.onGuideCreated(newGuide);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => GuideCreatedShareScreen(guide: newGuide),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(onBack: _handleBack),
      body: SafeArea(
        child: _step == 1 ? _buildStep1() : _buildStep2(),
      ),
    );
  }

  Widget _buildStep1() {
    final canContinue = _nameController.text.trim().isNotEmpty;
    return Column(
      children: [
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            children: [
              const AppWizardStepHeader(
                currentStep: 1,
                totalSteps: 2,
                title: 'Start your new guide',
                subtitle:
                    'Group your favorite workout spots to share with friends.',
              ),
              SizedBox(height: 1.5.rem),
              AppSurfaceField(
                label: 'Guide name',
                controller: _nameController,
                hintText: 'e.g. Best reformer studios in Lima',
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 1.125.rem),
              AppSurfaceField(
                label: 'Description',
                trailingLabel: 'Optional',
                controller: _descriptionController,
                hintText: 'What makes these places worth visiting?',
                maxLines: 3,
                minLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              SizedBox(height: 1.125.rem),
              AppSurfaceField(
                label: 'Location',
                trailingLabel: 'Optional',
                controller: _locationController,
                hintText: 'e.g. Jesús María, Lima',
                textCapitalization: TextCapitalization.words,
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
          child: AppButton(
            text: 'Continue',
            onPressed: canContinue ? () => setState(() => _step = 2) : null,
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = GuideModel.samplePlacesPool.where((p) {
      if (query.isEmpty) return true;
      return p.name.toLowerCase().contains(query) ||
          p.subtitle.toLowerCase().contains(query);
    }).toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            children: [
              const AppWizardStepHeader(
                currentStep: 2,
                totalSteps: 2,
                title: 'Add your places',
                subtitle: 'Select the places you want to include in this guide.',
              ),
              SizedBox(height: 1.25.rem),
              AppSearchBar(
                controller: _searchController,
                hintText: 'Search places',
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 1.0.rem),
              ...filtered.map((place) {
                final isSelected = _selectedIds.contains(place.id);
                return Column(
                  children: [
                    InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          if (!_selectedIds.remove(place.id)) {
                            _selectedIds.add(place.id);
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
                                    place.name,
                                    style: GoogleFonts.poppins(
                                      fontSize: 0.9375.rem,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    '${place.subtitle} · ${place.location}',
                                    style: GoogleFonts.poppins(
                                      fontSize: 0.75.rem,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: isSelected
                                  ? AppColors.primaryAction
                                  : AppColors.border,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                  ],
                );
              }),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
          child: AppButton(
            text: 'Create guide',
            onPressed: _selectedIds.isNotEmpty ? _finishCreate : null,
          ),
        ),
      ],
    );
  }
}

/// Pantalla de confirmación y compartición tras crear una guía (`06 Guias/04.png`).
class GuideCreatedShareScreen extends StatelessWidget {
  final GuideModel guide;

  const GuideCreatedShareScreen({super.key, required this.guide});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.inputSurface,
      appBar: AppBar(
        backgroundColor: AppColors.inputSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 1.5.rem,
        title: Text(
          'Guide created',
          style: GoogleFonts.poppins(
            fontSize: 1.0625.rem,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 0.75.rem),
            child: IconButton(
              tooltip: 'Close',
              icon: const Icon(Icons.close_rounded, color: AppColors.textPrimary),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  1.5.rem,
                  0.75.rem,
                  1.5.rem,
                  1.5.rem,
                ),
                child: Container(
                  padding: EdgeInsets.all(1.25.rem),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        guide.title,
                        style: GoogleFonts.poppins(
                          fontSize: 1.25.rem,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 0.25.rem),
                      Text(
                        '${guide.places.length} places · ${guide.location}',
                        style: GoogleFonts.poppins(
                          fontSize: 0.75.rem,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 0.75.rem),
                      const Divider(height: 1, color: AppColors.border),
                      ...guide.places.take(5).toList().asMap().entries.map((e) {
                        final idx = e.key;
                        final place = e.value;
                        return AppRankedPlaceRow(
                          rank: idx + 1,
                          title: place.name,
                          subtitle: place.subtitle,
                          rating: place.rating,
                          showDivider: idx < guide.places.take(5).length - 1,
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
            AppShareTray(
              title: 'Share to get more responses',
              clipboardText: 'https://getcreds.co/guides/${guide.id}',
              copiedMessage: 'Guide link copied',
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla de detalle de una Guía con vista `List` / `Map` (`06 Guias/05.png`).
class GuideDetailScreen extends StatefulWidget {
  final GuideModel guide;

  const GuideDetailScreen({super.key, required this.guide});

  @override
  State<GuideDetailScreen> createState() => _GuideDetailScreenState();
}

class _GuideDetailScreenState extends State<GuideDetailScreen> {
  bool _showMap = false;
  late List<GuidePlaceEntry> _places;

  @override
  void initState() {
    super.initState();
    _places = List<GuidePlaceEntry>.from(widget.guide.places);
    if (CredsApiService.instance.hasSession && widget.guide.id.contains('-')) {
      _loadGuideDetail();
    }
  }

  Future<void> _loadGuideDetail() async {
    try {
      final detail = await CredsApiService.instance.getGuideDetail(widget.guide.id);
      final rawPlaces = (detail['places'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .toList() ??
          const <Map<String, dynamic>>[];
      if (!mounted || rawPlaces.isEmpty) return;
      setState(() {
        _places = rawPlaces
            .map(
              (p) => GuidePlaceEntry(
                id: (p['placeId'] ?? '') as String,
                name: (p['name'] ?? 'Spot') as String,
                subtitle: (p['category'] ?? 'Gym') as String,
                location: (p['locality'] ?? 'Miami') as String,
                rating: 9.0,
              ),
            )
            .toList();
      });
    } catch (_) {}
  }

  Future<void> _addNextSamplePlace() async {
    final existing = _places.map((p) => p.id).toSet();
    final candidate = GuideModel.samplePlacesPool
        .where((p) => !existing.contains(p.id))
        .firstOrNull;
    if (candidate == null) {
      AppFeedback.show(context, 'All nearby places are already in this guide');
      return;
    }
    setState(() => _places.add(candidate));
    if (CredsApiService.instance.hasSession && widget.guide.id.contains('-')) {
      final realPlaces = _places
          .where((p) => p.id.contains('-'))
          .map((p) => <String, dynamic>{'placeId': p.id})
          .toList();
      if (realPlaces.isNotEmpty) {
        CredsApiService.instance
            .setGuidePlaces(widget.guide.id, realPlaces)
            .catchError((_) => const <String, dynamic>{});
      }
    }
    AppFeedback.showSuccess(context, '${candidate.name} added to guide');
  }

  Future<void> _editOrDeleteGuide(String action) async {
    if (action == 'delete') {
      if (CredsApiService.instance.hasSession && widget.guide.id.contains('-')) {
        try {
          await CredsApiService.instance.deleteGuide(widget.guide.id);
        } catch (_) {}
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      return;
    }
    final ctrl = TextEditingController(text: widget.guide.title);
    final newTitle = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename guide'),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (newTitle != null && newTitle.isNotEmpty && CredsApiService.instance.hasSession && widget.guide.id.contains('-')) {
      try {
        await CredsApiService.instance.updateGuide(widget.guide.id, {'title': newTitle});
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(
        actions: [
          PopupMenuButton<String>(
            onSelected: _editOrDeleteGuide,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Rename guide')),
              PopupMenuItem(value: 'delete', child: Text('Delete guide')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
          children: [
            Text(
              'MY GUIDES',
              style: GoogleFonts.poppins(
                fontSize: 0.6875.rem,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: AppColors.textMuted,
              ),
            ),
            SizedBox(height: 0.25.rem),
            Text(
              widget.guide.title,
              style: GoogleFonts.poppins(
                fontSize: 1.5.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.375.rem),
            Text(
              widget.guide.description,
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            SizedBox(height: 1.0.rem),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _addNextSamplePlace,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add places'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      padding: EdgeInsets.symmetric(vertical: 0.6875.rem),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 0.625.rem),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        AppFeedback.show(context, 'Reorder places unlocked'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      padding: EdgeInsets.symmetric(vertical: 0.6875.rem),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    child: const Text('Edit list'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.125.rem),
            Container(
              padding: EdgeInsets.all(0.25.rem),
              decoration: BoxDecoration(
                color: AppColors.inputSurface,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Row(
                children: [
                  _buildModeToggle(label: 'List', active: !_showMap),
                  _buildModeToggle(label: 'Map', active: _showMap),
                ],
              ),
            ),
            SizedBox(height: 1.0.rem),
            if (_showMap)
              Container(
                height: 17.0.rem,
                padding: EdgeInsets.all(1.0.rem),
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(16.0),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_places.length} pinned spots in ${widget.guide.location}',
                      style: GoogleFonts.poppins(
                        fontSize: 0.8125.rem,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    Wrap(
                      spacing: 0.5.rem,
                      runSpacing: 0.5.rem,
                      children: _places.asMap().entries.map((entry) {
                        return Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 0.75.rem,
                            vertical: 0.375.rem,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(100),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            '${(entry.key + 1).toString().padLeft(2, '0')} · ${entry.value.name}',
                            style: GoogleFonts.poppins(
                              fontSize: 0.75.rem,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const Spacer(),
                  ],
                ),
              )
            else
              ..._places.asMap().entries.map((entry) {
                final idx = entry.key;
                final place = entry.value;
                return AppRankedPlaceRow(
                  rank: idx + 1,
                  title: place.name,
                  subtitle: place.subtitle,
                  secondaryLine: place.location,
                  rating: place.rating,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlaceDetailScreen(
                        placeId: place.id,
                        placeName: place.name,
                        categorySubtitle: place.subtitle,
                        location: place.location,
                        overallRating: place.rating,
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildModeToggle({required String label, required bool active}) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _showMap = label == 'Map'),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 0.5.rem),
          decoration: BoxDecoration(
            color: active ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10.0),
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
}
