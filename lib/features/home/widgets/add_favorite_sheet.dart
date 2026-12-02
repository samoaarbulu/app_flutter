import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_action_row.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_filter_chips.dart';
import '../../../shared/widgets/app_search_bar.dart';

enum _AddFavoriteStep { main, tagsPicker, notesEditor }

/// Resultado devuelto al guardar o quitar un lugar de favoritos (`03 Home/04 agregar favoritos/01.png`).
class AddFavoriteResult {
  final String listName;
  final List<String> tags;
  final String notes;
  final bool removed;

  const AddFavoriteResult({
    required this.listName,
    required this.tags,
    required this.notes,
    this.removed = false,
  });
}

/// Bottom sheet para guardar, visualizar o editar un lugar en favoritos/listas (`03 Home/04 agregar favoritos/01.png`).
class AddFavoriteSheet extends StatefulWidget {
  final String? placeId;
  final String placeName;
  final String placeCategory;
  final String fullLocation;
  final List<String> initialTags;
  final bool isEditing;
  final String? initialList;
  final List<String> initialSelectedTags;
  final String? initialNotes;

  const AddFavoriteSheet({
    super.key,
    this.placeId,
    required this.placeName,
    required this.placeCategory,
    required this.fullLocation,
    this.initialTags = const [],
    this.isEditing = false,
    this.initialList,
    this.initialSelectedTags = const [],
    this.initialNotes,
  });

  static Future<AddFavoriteResult?> show(
    BuildContext context, {
    String? placeId,
    required String placeName,
    required String placeCategory,
    required String fullLocation,
    List<String> initialTags = const [],
    bool isEditing = false,
    String? initialList,
    List<String> initialSelectedTags = const [],
    String? initialNotes,
  }) {
    return showModalBottomSheet<AddFavoriteResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddFavoriteSheet(
        placeId: placeId,
        placeName: placeName,
        placeCategory: placeCategory,
        fullLocation: fullLocation,
        initialTags: initialTags,
        isEditing: isEditing,
        initialList: initialList,
        initialSelectedTags: initialSelectedTags,
        initialNotes: initialNotes,
      ),
    );
  }

  @override
  State<AddFavoriteSheet> createState() => _AddFavoriteSheetState();
}

class _AddFavoriteSheetState extends State<AddFavoriteSheet> {
  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static const List<String> _defaultListOptions = [
    'Favorites',
    'Want to try',
    'Gym',
    'Studio',
    'Pilates studio',
    'Yoga studio',
    'Other',
  ];

  static const List<String> _defaultTags = [
    'Fun',
    'Great service',
    'TOP classes',
    'Entertaining',
    'Great place',
    'Atmosphere',
    'Professional',
  ];

  List<String> _listOptions = List<String>.from(_defaultListOptions);
  final Map<String, String> _tagCodesByLabel = {};
  final Map<String, String> _listCodesByLabel = {};
  bool _isSubmitting = false;

  _AddFavoriteStep _step = _AddFavoriteStep.main;
  String _selectedList = 'Favorites';
  late final Set<String> _selectedTags;
  late List<String> _orderedTags;
  late List<String> _visibleTags;
  String _notes = '';
  late final TextEditingController _notesController;
  final TextEditingController _tagSearchController = TextEditingController();
  Timer? _tagSearchDebounce;
  bool _isSearchingTags = false;

  @override
  void initState() {
    super.initState();
    _selectedList = (widget.initialList != null && widget.initialList!.isNotEmpty)
        ? widget.initialList!
        : 'Favorites';
    _orderedTags = <String>{
      ...widget.initialSelectedTags,
      ...widget.initialTags,
      ..._defaultTags,
    }.toList();
    _visibleTags = List<String>.from(_orderedTags);
    if (widget.isEditing && widget.initialSelectedTags.isNotEmpty) {
      _selectedTags = Set<String>.from(widget.initialSelectedTags);
    } else {
      _selectedTags = {
        _orderedTags.isNotEmpty ? _orderedTags.first : 'Fun',
      };
    }
    _notes = widget.initialNotes ?? '';
    _notesController = TextEditingController(text: _notes);
    if (CredsApiService.instance.hasSession) {
      _loadCatalogs();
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

  Future<void> _loadCatalogs() async {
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
          for (final t in tags) {
            _tagCodesByLabel[t.label] = t.code;
          }
          _orderedTags = <String>{
            ..._selectedTags,
            ...tags.map((t) => t.label),
            ..._orderedTags,
          }.toList();
          if (_tagSearchController.text.trim().isEmpty) {
            _visibleTags = List<String>.from(_orderedTags);
          }
        }
        if (lists.isNotEmpty) {
          for (final l in lists) {
            _listCodesByLabel[l.label] = l.code;
          }
          _listOptions = <String>{
            'Favorites',
            'Want to try',
            ...lists.map((l) => l.label),
          }.toList();
        }
      });
    } on CredsApiException {
      // Mantiene catálogos locales de respaldo
    }
  }

  @override
  void dispose() {
    _tagSearchDebounce?.cancel();
    _tagSearchController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onTagSearchChanged(String raw) {
    _tagSearchDebounce?.cancel();
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _isSearchingTags = false;
        _visibleTags = List<String>.from(_orderedTags);
      });
      return;
    }

    final lower = trimmed.toLowerCase();
    final localMatches = _orderedTags
        .where((tag) => tag.toLowerCase().contains(lower))
        .toList();

    if (!CredsApiService.instance.hasSession) {
      setState(() {
        _isSearchingTags = false;
        _visibleTags = localMatches;
      });
      return;
    }

    setState(() {
      _isSearchingTags = true;
      _visibleTags = localMatches;
    });

    _tagSearchDebounce = Timer(const Duration(milliseconds: 220), () async {
      try {
        final remote = await CredsApiService.instance.getVisitTags(
          query: trimmed,
        );
        if (!mounted) return;
        setState(() {
          for (final item in remote) {
            _tagCodesByLabel[item.label] = item.code;
          }
          _visibleTags = <String>{
            ...remote.map((t) => t.label),
            ...localMatches,
          }.toList();
          _orderedTags = <String>{
            ..._orderedTags,
            ...remote.map((t) => t.label),
          }.toList();
          _isSearchingTags = false;
        });
      } on CredsApiException {
        if (!mounted) return;
        setState(() {
          _visibleTags = localMatches;
          _isSearchingTags = false;
        });
      }
    });
  }

  Future<void> _saveFavorite() async {
    if (_isSubmitting) return;
    HapticFeedback.mediumImpact();

    if (CredsApiService.instance.hasSession && _hasValidBackendPlaceId) {
      setState(() => _isSubmitting = true);
      try {
        await CredsApiService.instance.upsertFavorite(
          placeId: widget.placeId!.trim(),
          listCode: _listCodesByLabel[_selectedList] ?? _slugify(_selectedList),
          tagCodes: _selectedTags
              .map((label) => _tagCodesByLabel[label] ?? _slugify(label))
              .toList(),
          notes: _notes.trim(),
        );
      } on CredsApiException catch (e) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        if (!e.isNetworkOrOfflineError) {
          AppFeedback.showError(context, e.message);
          return;
        }
      }
      if (!mounted) return;
      setState(() => _isSubmitting = false);
    }

    Navigator.of(context).pop(
      AddFavoriteResult(
        listName: _selectedList,
        tags: _selectedTags.toList(),
        notes: _notes.trim(),
      ),
    );
  }

  Future<void> _removeFavorite() async {
    if (_isSubmitting) return;
    HapticFeedback.selectionClick();

    if (CredsApiService.instance.hasSession && _hasValidBackendPlaceId) {
      setState(() => _isSubmitting = true);
      try {
        await CredsApiService.instance.removeFavorite(widget.placeId!.trim());
      } on CredsApiException catch (e) {
        if (!mounted) return;
        setState(() => _isSubmitting = false);
        if (!e.isNetworkOrOfflineError) {
          AppFeedback.showError(context, e.message);
          return;
        }
      }
      if (!mounted) return;
      setState(() => _isSubmitting = false);
    }

    Navigator.of(context).pop(
      AddFavoriteResult(
        listName: _selectedList,
        tags: _selectedTags.toList(),
        notes: _notes.trim(),
        removed: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.85;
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
                  _AddFavoriteStep.main => _buildMainStep(),
                  _AddFavoriteStep.tagsPicker => _buildTagsPickerStep(),
                  _AddFavoriteStep.notesEditor => _buildNotesStep(),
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
      padding: EdgeInsets.fromLTRB(1.5.rem, 1.0.rem, 1.5.rem, 1.5.rem),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabecera: Lugar + categoría | ubicación
          Column(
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
              SizedBox(height: 0.1875.rem),
              Row(
                children: [
                  Text(
                    '${widget.placeCategory} | ',
                    style: GoogleFonts.poppins(
                      fontSize: 0.75.rem, // 12 px
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  SizedBox(width: 0.1875.rem),
                  Expanded(
                    child: Text(
                      widget.fullLocation,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 0.75.rem,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          SizedBox(height: 0.875.rem),
          const Divider(color: AppColors.border, height: 1),
          SizedBox(height: 0.75.rem),

          // Fila: "Add to:" + chips horizontales de listas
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
                  onSelected: (listName) =>
                      setState(() => _selectedList = listName),
                  compact: true,
                ),
              ),
            ],
          ),

          SizedBox(height: 0.5.rem),

          // Fila de Tags: ícono etiqueta + chips horizontales + flecha ->
          Row(
            children: [
              const Icon(
                Icons.local_offer_outlined,
                size: 18,
                color: AppColors.textPrimary,
              ),
              SizedBox(width: 0.625.rem),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: _orderedTags.map((tag) {
                      final isSelected = _selectedTags.contains(tag);
                      return Padding(
                        padding: EdgeInsets.only(right: 0.4375.rem),
                        child: ChoiceChip(
                          label: Text(tag),
                          selected: isSelected,
                          showCheckmark: false,
                          onSelected: (_) {
                            setState(() {
                              if (isSelected) {
                                _selectedTags.remove(tag);
                              } else {
                                _selectedTags.add(tag);
                              }
                            });
                          },
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 0.75.rem,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? AppColors.onPrimary
                                : AppColors.textSecondary,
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
              ),
              IconButton(
                tooltip: 'More tags',
                onPressed: () =>
                    setState(() => _step = _AddFavoriteStep.tagsPicker),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          SizedBox(height: 0.5.rem),

          // Fila "Add notes"
          AppActionRow(
            icon: Icons.note_add_outlined,
            label: 'Add notes',
            showArrow: false,
            onTap: () {
              _notesController.text = _notes;
              setState(() => _step = _AddFavoriteStep.notesEditor);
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

          SizedBox(height: 1.0.rem),

          AppButton(
            text: widget.isEditing ? 'Update favorite' : 'Save',
            onPressed: _saveFavorite,
          ),
          if (widget.isEditing) ...[
            SizedBox(height: 0.625.rem),
            Center(
              child: TextButton(
                onPressed: _removeFavorite,
                child: Text(
                  'Remove from favorites',
                  style: GoogleFonts.poppins(
                    fontSize: 0.875.rem,
                    fontWeight: FontWeight.w600,
                    color: AppColors.error,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSubHeader({
    required String title,
    required VoidCallback onBack,
    required VoidCallback onDone,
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
            onPressed: onDone,
            child: Text(
              'Done',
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

  Widget _buildTagsPickerStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildSubHeader(
          title: 'Select tags',
          onBack: () => setState(() => _step = _AddFavoriteStep.main),
          onDone: () => setState(() => _step = _AddFavoriteStep.main),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 0.75.rem),
          child: AppSearchBar(
            controller: _tagSearchController,
            hintText: 'Search tags',
            onChanged: _onTagSearchChanged,
          ),
        ),
        if (_isSearchingTags)
          const LinearProgressIndicator(
            minHeight: 2,
            color: AppColors.primaryAction,
            backgroundColor: AppColors.inputSurface,
          ),
        Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            child: _visibleTags.isEmpty
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 1.5.rem),
                    child: Text(
                      'No tags matched "${_tagSearchController.text.trim()}".',
                      style: GoogleFonts.poppins(
                        fontSize: 0.875.rem,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  )
                : Column(
                    children: _visibleTags.map((tag) {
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
                              padding: EdgeInsets.symmetric(vertical: 0.875.rem),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      tag,
                                      style: GoogleFonts.poppins(
                                        fontSize: 0.875.rem,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    width: 1.25.rem,
                                    height: 1.25.rem,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primaryAction
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(5.0),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primaryAction
                                            : AppColors.border,
                                        width: 1.2,
                                      ),
                                    ),
                                    child: isSelected
                                        ? const Icon(
                                            Icons.check_rounded,
                                            size: 14,
                                            color: AppColors.onPrimary,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Divider(color: AppColors.border, height: 1),
                        ],
                      );
                    }).toList(),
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
          onBack: () => setState(() => _step = _AddFavoriteStep.main),
          onDone: () {
            setState(() {
              _notes = _notesController.text.trim();
              _step = _AddFavoriteStep.main;
            });
          },
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.5.rem),
          child: Container(
            height: 10.0.rem,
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
                hintText: 'Add notes about this place...',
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
}
