import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/services/media_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_action_row.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_filter_chips.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/app_tag_pill.dart';

enum VisitSentiment { lovedIt, good, didntLikeIt }

enum _AddVisitStep { main, tags, notes, activities, date, versus }

/// Resultado devuelto al completar el flujo de agregar una visita (`03 agregar visita`).
class AddVisitResult {
  final String placeName;
  final String location;
  final double rating;
  final List<String> tags;
  final String notes;
  final List<String> activities;
  final List<PickedImage> photos;
  final DateTime visitDate;
  final String listCategory;

  const AddVisitResult({
    required this.placeName,
    required this.location,
    required this.rating,
    required this.tags,
    required this.notes,
    required this.activities,
    required this.photos,
    required this.visitDate,
    required this.listCategory,
  });
}

/// Bottom sheet multipaso para registrar una visita (`03 Home/03 agregar visita`).
class AddVisitSheet extends StatefulWidget {
  final String? placeId;
  final String placeName;
  final String placeSubtitle;
  final String fullLocation;

  const AddVisitSheet({
    super.key,
    this.placeId,
    required this.placeName,
    required this.placeSubtitle,
    required this.fullLocation,
  });

  /// Abre el modal sheet y retorna [AddVisitResult] si el usuario completa la visita.
  static Future<AddVisitResult?> show(
    BuildContext context, {
    String? placeId,
    required String placeName,
    required String placeSubtitle,
    required String fullLocation,
  }) {
    return showModalBottomSheet<AddVisitResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddVisitSheet(
        placeId: placeId,
        placeName: placeName,
        placeSubtitle: placeSubtitle,
        fullLocation: fullLocation,
      ),
    );
  }

  @override
  State<AddVisitSheet> createState() => _AddVisitSheetState();
}

class _AddVisitSheetState extends State<AddVisitSheet> {
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static const List<String> _defaultListOptions = [
    'Gym',
    'Studio',
    'Pilates studio',
    'Yoga studio',
    'Other',
  ];

  static const List<String> _defaultAvailableTags = [
    'Great place',
    'Atmosphere',
    'Professional',
    'Popular',
    'Great instructors',
    'Fun',
    'Great service',
    'TOP classes',
  ];

  List<String> _listOptions = List<String>.from(_defaultListOptions);
  List<String> _availableTags = List<String>.from(_defaultAvailableTags);
  final Map<String, int> _tagUsesCount = {};
  final Map<String, String> _tagCodesByLabel = {};
  final Map<String, String> _listCodesByLabel = {};
  bool _isSubmitting = false;
  String? _createdVisitId;
  double? _apiBaseScore;
  List<CredsVersusPair> _apiVersusPairs = const [];
  int _versusPairIndex = 0;
  final List<CredsDuelComparisonInput> _versusComparisons = [];

  static const List<String> _availableActivities = [
    'Exercise',
    'Pilates',
    'Dance',
    'Running',
    'Cross fit',
    'Yoga',
    'Strength training',
    'Cycling',
  ];

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  _AddVisitStep _step = _AddVisitStep.main;

  VisitSentiment _sentiment = VisitSentiment.lovedIt;
  String _selectedList = 'Gym';
  final Set<String> _selectedTags = {'Great place'};
  final Set<String> _selectedActivities = {'Exercise'};
  final List<PickedImage> _selectedPhotos = [];
  String _notes = '';
  DateTime _selectedDate = DateTime.now();
  late DateTime _calendarMonth;

  // Estado temporal de sub-pasos
  final TextEditingController _tagSearchController = TextEditingController();
  final TextEditingController _activityInputController =
      TextEditingController();
  late TextEditingController _notesController;
  String _tagQuery = '';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
    _calendarMonth = DateTime(now.year, now.month, 1);
    _notesController = TextEditingController(text: _notes);
    _tagSearchController.addListener(() {
      setState(
        () => _tagQuery = _tagSearchController.text.trim().toLowerCase(),
      );
    });
    if (CredsApiService.instance.hasSession) {
      _loadVisitCatalogs();
    }
  }

  bool get _hasValidBackendPlaceId =>
      widget.placeId != null && _uuidPattern.hasMatch(widget.placeId!.trim());

  String _slugify(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  Future<void> _loadVisitCatalogs() async {
    try {
      final results = await Future.wait([
        CredsApiService.instance.getVisitTags(),
        CredsApiService.instance.getVisitListsCatalog(),
      ]);
      if (!mounted) return;
      final tags = results[0] as List<CredsVisitTagItem>;
      final lists = results[1] as List<CredsListBucketItem>;
      setState(() {
        if (tags.isNotEmpty) {
          _availableTags = tags.map((t) => t.label).toList();
          for (final t in tags) {
            _tagUsesCount[t.label] = t.usesCount;
            _tagCodesByLabel[t.label] = t.code;
          }
        }
        if (lists.isNotEmpty) {
          _listOptions = lists.map((l) => l.label).toList();
          for (final l in lists) {
            _listCodesByLabel[l.label] = l.code;
          }
          if (!_listOptions.contains(_selectedList)) {
            _selectedList = _listOptions.first;
          }
        }
      });
    } on CredsApiException {
      // Mantiene catálogos locales de respaldo
    }
  }

  @override
  void dispose() {
    _tagSearchController.dispose();
    _activityInputController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String get _districtLabel {
    final parts = widget.fullLocation
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    return parts.isNotEmpty ? parts.first : widget.fullLocation;
  }

  ({String name, String district}) get _versusOpponent {
    if (widget.placeName.toLowerCase().contains('urban gym')) {
      return (name: 'Atlas Fitness', district: 'Jesús María');
    }
    return (name: 'Urban Gym', district: 'Miraflores');
  }

  String _formatShortDate(DateTime date) {
    final month = _shortMonthNames[date.month - 1];
    return '$month ${date.day}';
  }

  String _formatFullDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final month = _shortMonthNames[date.month - 1];
    final formatted = '$month ${date.day}, ${date.year}';
    if (date == today) {
      return 'Today · $formatted';
    }
    return formatted;
  }

  Future<void> _pickPhoto() async {
    final picked = await MediaService.instance.pickImageFromGallery();
    if (!mounted) return;
    if (picked != null) {
      setState(() => _selectedPhotos.add(picked));
    } else {
      AppFeedback.show(context, 'No photo selected');
    }
  }

  double _computeRating({required String? versusChoice}) {
    final base = switch (_sentiment) {
      VisitSentiment.lovedIt => 8.5,
      VisitSentiment.good => 7.2,
      VisitSentiment.didntLikeIt => 4.8,
    };
    if (versusChoice == widget.placeName) {
      return (base + 0.5).clamp(1.0, 10.0);
    }
    if (versusChoice == _versusOpponent.name) {
      return (base - 0.3).clamp(1.0, 10.0);
    }
    return base;
  }

  String get _sentimentApiCode => switch (_sentiment) {
    VisitSentiment.lovedIt => 'loved_it',
    VisitSentiment.good => 'good',
    VisitSentiment.didntLikeIt => 'not_for_me',
  };

  Future<void> _handleAddTap() async {
    HapticFeedback.selectionClick();
    if (_isSubmitting) return;

    if (!CredsApiService.instance.hasSession || !_hasValidBackendPlaceId) {
      setState(() => _step = _AddVisitStep.versus);
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final uploadedUrls = <String>[];
      for (final photo in _selectedPhotos) {
        final url = await CredsApiService.instance.uploadVisitImage(photo);
        uploadedUrls.add(url);
      }

      final response = await CredsApiService.instance.createVisit(
        placeId: widget.placeId!.trim(),
        sentiment: _sentimentApiCode,
        listCode: _listCodesByLabel[_selectedList] ?? _slugify(_selectedList),
        tagCodes: _selectedTags
            .map((label) => _tagCodesByLabel[label] ?? _slugify(label))
            .toList(),
        notes: _notes.trim(),
        activityCodes: _selectedActivities.map(_slugify).toList(),
        photoUrls: uploadedUrls,
        visitedAt: _selectedDate,
      );

      if (!mounted) return;
      _createdVisitId = response.visit.id;
      _apiBaseScore = response.visit.score;
      _apiVersusPairs = response.versusPairs;
      _versusPairIndex = 0;
      _versusComparisons.clear();
      setState(() => _isSubmitting = false);

      if (_apiVersusPairs.isEmpty) {
        _popWithResult(
          rating: response.visit.score ?? _computeRating(versusChoice: null),
        );
        return;
      }
      setState(() => _step = _AddVisitStep.versus);
    } on CredsApiException catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (e.isNetworkOrOfflineError &&
          CredsApiService.instance.offlineFallbackEnabled) {
        setState(() => _step = _AddVisitStep.versus);
        return;
      }
      AppFeedback.showError(context, e.message);
    }
  }

  Future<void> _completeVisit({
    String? versusChoice,
    bool skipped = false,
  }) async {
    HapticFeedback.mediumImpact();
    if (_isSubmitting) return;

    if (_createdVisitId != null && CredsApiService.instance.hasSession) {
      if (!skipped && _apiVersusPairs.isNotEmpty) {
        final pair = _apiVersusPairs[_versusPairIndex];
        final outcome = versusChoice == pair.placeA.name
            ? 'place_a'
            : versusChoice == pair.placeB.name
            ? 'place_b'
            : 'tie';
        _versusComparisons.add(
          CredsDuelComparisonInput(
            placeAId: pair.placeA.id,
            placeBId: pair.placeB.id,
            outcome: outcome,
          ),
        );

        if (_versusPairIndex < _apiVersusPairs.length - 1) {
          setState(() => _versusPairIndex++);
          return;
        }
      }

      setState(() => _isSubmitting = true);
      try {
        final resolved = await CredsApiService.instance.submitVisitVersus(
          visitId: _createdVisitId!,
          comparisons: skipped ? const [] : _versusComparisons,
          skipped: skipped,
        );
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        _popWithResult(
          rating:
              resolved.score ??
              _apiBaseScore ??
              _computeRating(versusChoice: versusChoice),
        );
        return;
      } on CredsApiException catch (e) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        if (!e.isNetworkOrOfflineError) {
          AppFeedback.showError(context, e.message);
          return;
        }
      }
    }

    _popWithResult(rating: _computeRating(versusChoice: versusChoice));
  }

  void _popWithResult({required double rating}) {
    Navigator.of(context).pop(
      AddVisitResult(
        placeName: widget.placeName,
        location: widget.fullLocation,
        rating: rating,
        tags: _selectedTags.toList(),
        notes: _notes.trim(),
        activities: _selectedActivities.toList(),
        photos: List<PickedImage>.from(_selectedPhotos),
        visitDate: _selectedDate,
        listCategory: _selectedList,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.88;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 0.625.rem),
              // Drag handle
              Container(
                width: 2.5.rem,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Flexible(
                child: switch (_step) {
                  _AddVisitStep.main => _buildMainStep(),
                  _AddVisitStep.tags => _buildTagsStep(),
                  _AddVisitStep.notes => _buildNotesStep(),
                  _AddVisitStep.activities => _buildActivitiesStep(),
                  _AddVisitStep.date => _buildDateStep(),
                  _AddVisitStep.versus => _buildVersusStep(),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainStep() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Botón cerrar 'X' arriba a la derecha
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              tooltip: 'Close',
              onPressed: () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              icon: const Icon(
                Icons.close_rounded,
                color: AppColors.textPrimary,
                size: 22,
              ),
            ),
          ),

          SizedBox(height: 0.25.rem),

          // Tarjeta del lugar
          Container(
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
                Text(
                  widget.placeName,
                  style: GoogleFonts.poppins(
                    fontSize: 0.9375.rem, // 15 px
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.125.rem),
                Text(
                  widget.placeSubtitle,
                  style: GoogleFonts.poppins(
                    fontSize: 0.75.rem, // 12 px
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 1.0.rem),

          // Add to: Gym | Studio | Pilates studio | Other
          Row(
            children: [
              Text(
                'Add to:',
                style: GoogleFonts.poppins(
                  fontSize: 0.875.rem,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(width: 0.625.rem),
              Expanded(
                child: AppFilterChips(
                  options: _listOptions,
                  selected: _selectedList,
                  onSelected: (option) =>
                      setState(() => _selectedList = option),
                  compact: true,
                ),
              ),
            ],
          ),

          SizedBox(height: 1.25.rem),

          Text(
            'How was it?',
            style: GoogleFonts.poppins(
              fontSize: 0.9375.rem,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),

          SizedBox(height: 0.75.rem),

          Row(
            children: [
              Expanded(
                child: _SentimentTile(
                  symbol: '+',
                  label: 'Loved it!',
                  isSelected: _sentiment == VisitSentiment.lovedIt,
                  onTap: () =>
                      setState(() => _sentiment = VisitSentiment.lovedIt),
                ),
              ),
              SizedBox(width: 0.625.rem),
              Expanded(
                child: _SentimentTile(
                  symbol: '=',
                  label: 'it was fine.',
                  isSelected: _sentiment == VisitSentiment.good,
                  onTap: () => setState(() => _sentiment = VisitSentiment.good),
                ),
              ),
              SizedBox(width: 0.625.rem),
              Expanded(
                child: _SentimentTile(
                  symbol: '−',
                  label: 'Not for me',
                  isSelected: _sentiment == VisitSentiment.didntLikeIt,
                  onTap: () =>
                      setState(() => _sentiment = VisitSentiment.didntLikeIt),
                ),
              ),
            ],
          ),

          SizedBox(height: 1.0.rem),
          const Divider(color: AppColors.border, height: 1),
          SizedBox(height: 0.375.rem),

          // Add tags
          AppActionRow(
            icon: Icons.local_offer_outlined,
            label: 'Add tags',
            onTap: () => setState(() => _step = _AddVisitStep.tags),
            preview: _selectedTags.isNotEmpty
                ? Wrap(
                    spacing: 0.375.rem,
                    runSpacing: 0.375.rem,
                    children: _selectedTags
                        .map((tag) => AppTagPill(label: tag, dense: true))
                        .toList(),
                  )
                : null,
          ),

          // Add notes
          AppActionRow(
            icon: Icons.article_outlined,
            label: 'Add notes',
            onTap: () {
              _notesController.text = _notes;
              setState(() => _step = _AddVisitStep.notes);
            },
            preview: _notes.trim().isNotEmpty
                ? Text(
                    _notes.trim(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 0.75.rem,
                      color: AppColors.textSecondary,
                    ),
                  )
                : null,
          ),

          // Add activities
          AppActionRow(
            icon: Icons.fitness_center_outlined,
            label: 'Add activities',
            onTap: () => setState(() => _step = _AddVisitStep.activities),
            preview: _selectedActivities.isNotEmpty
                ? Wrap(
                    spacing: 0.375.rem,
                    runSpacing: 0.375.rem,
                    children: _selectedActivities
                        .map((act) => AppTagPill(label: act, dense: true))
                        .toList(),
                  )
                : null,
          ),

          // Add photos
          AppActionRow(
            icon: Icons.camera_alt_outlined,
            label: 'Add photos',
            onTap: _pickPhoto,
            preview: _selectedPhotos.isNotEmpty
                ? SizedBox(
                    height: 3.5.rem,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _selectedPhotos.length,
                      separatorBuilder: (_, _) => SizedBox(width: 0.5.rem),
                      itemBuilder: (_, index) => ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.memory(
                          _selectedPhotos[index].bytes,
                          width: 3.5.rem,
                          height: 3.5.rem,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  )
                : null,
          ),

          // When did you go?
          AppActionRow(
            icon: Icons.location_on_outlined,
            label: 'When did you go?',
            onTap: () => setState(() => _step = _AddVisitStep.date),
            preview: Padding(
              padding: EdgeInsets.only(bottom: 0.5.rem),
              child: Text(
                _formatShortDate(_selectedDate),
                style: GoogleFonts.poppins(
                  fontSize: 0.75.rem,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),

          AppButton(
            text: 'Add',
            isLoading: _isSubmitting,
            onPressed: _handleAddTap,
          ),
        ],
      ),
    );
  }

  Widget _buildSubHeader({
    required String title,
    String actionLabel = 'Done',
    required VoidCallback onBack,
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: EdgeInsets.fromLTRB(0.75.rem, 0.25.rem, 1.0.rem, 0.5.rem),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            icon: const Icon(
              Icons.chevron_left_rounded,
              color: AppColors.textPrimary,
              size: 26,
            ),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 0.9375.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel,
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagsStep() {
    final filteredTags = _availableTags
        .where((tag) => tag.toLowerCase().contains(_tagQuery))
        .toList();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSubHeader(
          title: 'Add tags',
          onBack: () => setState(() => _step = _AddVisitStep.main),
          onAction: () => setState(() => _step = _AddVisitStep.main),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSearchBar(
                  controller: _tagSearchController,
                  hintText: 'Search tags',
                ),
                SizedBox(height: 1.25.rem),
                Text(
                  'Most used',
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.5.rem),
                ...filteredTags.map((tag) {
                  final isSelected = _selectedTags.contains(tag);
                  return Column(
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedTags.remove(tag);
                            } else {
                              _selectedTags.add(tag);
                            }
                          });
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 0.75.rem),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tag,
                                      style: GoogleFonts.poppins(
                                        fontSize: 0.875.rem,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${_tagUsesCount[tag] ?? 100} uses',
                                      style: GoogleFonts.poppins(
                                        fontSize: 0.75.rem,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _SquareCheckbox(isChecked: isSelected),
                            ],
                          ),
                        ),
                      ),
                      const Divider(color: AppColors.border, height: 1),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotesStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSubHeader(
          title: 'Add notes',
          onBack: () => setState(() => _step = _AddVisitStep.main),
          onAction: () {
            setState(() {
              _notes = _notesController.text.trim();
              _step = _AddVisitStep.main;
            });
          },
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.5.rem),
          child: Container(
            height: 11.0.rem,
            padding: EdgeInsets.all(1.0.rem),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              controller: _notesController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'What should your friends know?',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 0.875.rem,
                  color: AppColors.textSecondary,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _addCustomActivity(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _selectedActivities.add(trimmed);
      _activityInputController.clear();
    });
  }

  Widget _buildActivitiesStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSubHeader(
          title: 'Add activities',
          onBack: () => setState(() => _step = _AddVisitStep.main),
          onAction: () => setState(() => _step = _AddVisitStep.main),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(0.875.rem),
                  decoration: BoxDecoration(
                    color: AppColors.inputSurface,
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'What activities did you do?',
                        style: GoogleFonts.poppins(
                          fontSize: 0.75.rem,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (_selectedActivities.isNotEmpty) ...[
                        SizedBox(height: 0.5.rem),
                        Wrap(
                          spacing: 0.5.rem,
                          runSpacing: 0.5.rem,
                          children: _selectedActivities.map((activity) {
                            return AppTagPill(
                              label: activity,
                              onRemove: () => setState(
                                () => _selectedActivities.remove(activity),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      SizedBox(height: 0.375.rem),
                      TextField(
                        controller: _activityInputController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: _addCustomActivity,
                        style: GoogleFonts.poppins(
                          fontSize: 0.875.rem,
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Add activity...',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 0.875.rem,
                            color: AppColors.textMuted,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 0.75.rem),
                ..._availableActivities.map((activity) {
                  final isSelected = _selectedActivities.contains(activity);
                  return Column(
                    children: [
                      InkWell(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selectedActivities.remove(activity);
                            } else {
                              _selectedActivities.add(activity);
                            }
                          });
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 0.875.rem),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  activity,
                                  style: GoogleFonts.poppins(
                                    fontSize: 0.875.rem,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              _SquareCheckbox(isChecked: isSelected),
                            ],
                          ),
                        ),
                      ),
                      const Divider(color: AppColors.border, height: 1),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateStep() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final quickDates = [
      (label: 'Today', date: today),
      (label: 'Yesterday', date: today.subtract(const Duration(days: 1))),
      (label: '2 days ago', date: today.subtract(const Duration(days: 2))),
      (label: '3 days ago', date: today.subtract(const Duration(days: 3))),
    ];

    final daysInMonth = DateTime(
      _calendarMonth.year,
      _calendarMonth.month + 1,
      0,
    ).day;
    final leadingEmptyDays = _calendarMonth.weekday - 1; // Monday = 0
    final totalCells = leadingEmptyDays + daysInMonth;
    final monthTitle =
        '${_monthNames[_calendarMonth.month - 1]} ${_calendarMonth.year}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSubHeader(
          title: 'When did you go?',
          onBack: () => setState(() => _step = _AddVisitStep.main),
          onAction: () => setState(() => _step = _AddVisitStep.main),
        ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            child: Column(
              children: [
                // Quick date chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: quickDates.map((item) {
                      final isSelected = _selectedDate == item.date;
                      return Padding(
                        padding: EdgeInsets.only(right: 0.5.rem),
                        child: ChoiceChip(
                          label: Text(item.label),
                          selected: isSelected,
                          showCheckmark: false,
                          onSelected: (_) => setState(() {
                            _selectedDate = item.date;
                            _calendarMonth = DateTime(
                              item.date.year,
                              item.date.month,
                              1,
                            );
                          }),
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 0.75.rem,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppColors.onPrimary
                                : AppColors.textPrimary,
                          ),
                          backgroundColor: AppColors.surface,
                          selectedColor: AppColors.primaryAction,
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primaryAction
                                : AppColors.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(100),
                          ),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    }).toList(),
                  ),
                ),

                SizedBox(height: 1.0.rem),

                // Navegación de mes
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => setState(() {
                        _calendarMonth = DateTime(
                          _calendarMonth.year,
                          _calendarMonth.month - 1,
                          1,
                        );
                      }),
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      monthTitle,
                      style: GoogleFonts.poppins(
                        fontSize: 0.9375.rem,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() {
                        _calendarMonth = DateTime(
                          _calendarMonth.year,
                          _calendarMonth.month + 1,
                          1,
                        );
                      }),
                      icon: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 0.5.rem),

                // Encabezado días de la semana
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                      .map(
                        (day) => SizedBox(
                          width: 2.25.rem,
                          child: Center(
                            child: Text(
                              day,
                              style: GoogleFonts.poppins(
                                fontSize: 0.75.rem,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),

                SizedBox(height: 0.5.rem),

                // Grilla de días del mes
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: totalCells,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemBuilder: (_, index) {
                    if (index < leadingEmptyDays) {
                      return const SizedBox.shrink();
                    }
                    final day = index - leadingEmptyDays + 1;
                    final cellDate = DateTime(
                      _calendarMonth.year,
                      _calendarMonth.month,
                      day,
                    );
                    final isSelected = _selectedDate == cellDate;

                    return GestureDetector(
                      onTap: () => setState(() => _selectedDate = cellDate),
                      child: Center(
                        child: Container(
                          width: 2.0.rem,
                          height: 2.0.rem,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryAction
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Center(
                            child: Text(
                              '$day',
                              style: GoogleFonts.poppins(
                                fontSize: 0.8125.rem,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isSelected
                                    ? AppColors.onPrimary
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(height: 0.875.rem),

                Text(
                  _formatFullDate(_selectedDate),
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
    );
  }

  Widget _buildVersusStep() {
    final activePair = _apiVersusPairs.isNotEmpty
        ? _apiVersusPairs[_versusPairIndex]
        : null;
    final leftTitle = activePair?.placeA.name ?? widget.placeName;
    final leftSubtitle = activePair?.placeA.neighborhood ?? _districtLabel;
    final rightTitle = activePair?.placeB.name ?? _versusOpponent.name;
    final rightSubtitle =
        activePair?.placeB.neighborhood ?? _versusOpponent.district;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSubHeader(
          title: 'Which place do you prefer?',
          actionLabel: 'Skip',
          onBack: () => setState(() => _step = _AddVisitStep.main),
          onAction: () => _completeVisit(versusChoice: null, skipped: true),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.5.rem),
          child: Column(
            children: [
              SizedBox(
                height: 11.5.rem,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _VersusPlaceCard(
                            title: leftTitle,
                            subtitle: leftSubtitle,
                            onTap: () =>
                                _completeVisit(versusChoice: leftTitle),
                          ),
                        ),
                        SizedBox(width: 0.75.rem),
                        Expanded(
                          child: _VersusPlaceCard(
                            title: rightTitle,
                            subtitle: rightSubtitle,
                            onTap: () =>
                                _completeVisit(versusChoice: rightTitle),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 2.25.rem,
                      height: 2.25.rem,
                      decoration: BoxDecoration(
                        color: AppColors.badgeSurface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.background,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'VS',
                          style: GoogleFonts.poppins(
                            fontSize: 0.6875.rem,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 1.25.rem),
              OutlinedButton(
                onPressed: () => _completeVisit(versusChoice: null),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 1.5.rem,
                    vertical: 0.625.rem,
                  ),
                ),
                child: Text(
                  'Hard to decide',
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SentimentTile extends StatelessWidget {
  final String symbol;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SentimentTile({
    required this.symbol,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primaryAction : AppColors.surface,
      borderRadius: BorderRadius.circular(14.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.0),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 1.125.rem),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.0),
            border: Border.all(
              color: isSelected ? AppColors.primaryAction : AppColors.border,
              width: 1.0,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                symbol,
                style: GoogleFonts.poppins(
                  fontSize: 1.5.rem,
                  fontWeight: FontWeight.w400,
                  color: isSelected
                      ? AppColors.onPrimary
                      : AppColors.textPrimary,
                  height: 1.1,
                ),
              ),
              SizedBox(height: 0.375.rem),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  fontSize: 0.75.rem,
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? AppColors.onPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SquareCheckbox extends StatelessWidget {
  final bool isChecked;

  const _SquareCheckbox({required this.isChecked});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1.25.rem,
      height: 1.25.rem,
      decoration: BoxDecoration(
        color: isChecked ? AppColors.primaryAction : Colors.transparent,
        borderRadius: BorderRadius.circular(5.0),
        border: Border.all(
          color: isChecked ? AppColors.primaryAction : AppColors.border,
          width: 1.2,
        ),
      ),
      child: isChecked
          ? const Icon(
              Icons.check_rounded,
              size: 14,
              color: AppColors.onPrimary,
            )
          : null,
    );
  }
}

class _VersusPlaceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _VersusPlaceCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.0),
        child: Container(
          height: double.infinity,
          padding: EdgeInsets.all(1.0.rem),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 1.0625.rem,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.25,
                ),
              ),
              SizedBox(height: 0.375.rem),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 0.75.rem,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
