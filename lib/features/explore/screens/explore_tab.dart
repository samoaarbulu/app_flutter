import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:google_fonts/google_fonts.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide Size;

import '../../../core/config/app_config.dart';
import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_filter_chips.dart';
import '../../../shared/widgets/app_place_quick_actions.dart';
import '../../../shared/widgets/app_rating_badge.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/app_tag_pill.dart';
import '../../home/widgets/add_favorite_sheet.dart';
import '../../home/widgets/add_visit_sheet.dart';
import '../../places/screens/place_detail_screen.dart';
import 'explore_search_and_filters_screens.dart';

/// Pestaña principal `05 Exploracion con mapas` (`01.png`, `01-a.png`, `01-b.png`).
///
/// Conectada a `GET /v1/places/nearby` y `GET /v1/places/events/nearby` con respaldo offline.
class ExploreTab extends StatefulWidget {
  final String currentUserHandle;
  final Set<String> externalBookmarkedNames;

  const ExploreTab({
    super.key,
    this.currentUserHandle = 'ana.torres',
    this.externalBookmarkedNames = const {},
  });

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  static const List<String> _mapFilters = [
    'Nearby places',
    'My favorites',
    'Events',
  ];

  // Centro GPS por defecto: Jesús María, Lima (-12.0789, -77.0502)
  double _centerLat = -12.0789;
  double _centerLng = -77.0502;

  String _selectedFilter = 'Nearby places';
  ExploreFilterState _advancedFilters = const ExploreFilterState();

  late List<_MapPlacePin> _placePins;
  late List<_MapEventPin> _eventPins;
  final Set<String> _localBookmarkedNames = {'Atlas Fitness'};

  _MapPlacePin? _selectedPlace;
  _MapEventPin? _selectedEvent;
  bool _isLoadingMap = false;
  MapboxMap? _mapboxMap;
  CircleAnnotationManager? _circleAnnotationManager;

  bool get _useNativeMapbox {
    if (kIsWeb) return false;
    final isMobile = defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (!isMobile) return false;
    return !WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');
  }

  static const List<_MapPlacePin> _fallbackPlacePins = [
    _MapPlacePin(
      id: 'atlas_fitness',
      name: 'Atlas Fitness',
      categoryLine: 'Gym · Strength & Pilates',
      address: 'Av. San Felipe 410, Jesús María',
      rating: 9.4,
      distanceLabel: '450 m',
      followersCount: 12,
      dxFactor: 0.34,
      dyFactor: 0.32,
    ),
    _MapPlacePin(
      id: 'estudio_flow',
      name: 'Estudio Flow',
      categoryLine: 'Studio · Pilates & Yoga',
      address: 'Av. Brasil 1420, Jesús María',
      rating: 9.1,
      distanceLabel: '620 m',
      followersCount: 19,
      dxFactor: 0.68,
      dyFactor: 0.27,
    ),
    _MapPlacePin(
      id: 'urban_gym',
      name: 'Urban Gym',
      categoryLine: 'Gym · Functional & HIIT',
      address: 'Jr. Huiracocha 1315, Jesús María',
      rating: 8.7,
      distanceLabel: '780 m',
      followersCount: 8,
      dxFactor: 0.26,
      dyFactor: 0.60,
    ),
    _MapPlacePin(
      id: 'forma_studio',
      name: 'Forma Studio',
      categoryLine: 'Studio · Reformer Pilates',
      address: 'Av. Salaverry 980, Jesús María',
      rating: 9.6,
      distanceLabel: '910 m',
      followersCount: 27,
      dxFactor: 0.66,
      dyFactor: 0.56,
    ),
  ];

  static const List<_MapEventPin> _fallbackEventPins = [
    _MapEventPin(
      id: 'ev_yoga',
      title: 'Outdoor yoga',
      category: 'Yoga',
      venueLabel: 'Campo de Marte, Jesús María',
      scheduleLabel: 'Sat · 8:00 AM',
      attendeesCount: 24,
      dxFactor: 0.36,
      dyFactor: 0.34,
    ),
    _MapEventPin(
      id: 'ev_functional',
      title: 'Functional challenge',
      category: 'Strength',
      venueLabel: 'Parque Próceres, Jesús María',
      scheduleLabel: 'Sun · 9:30 AM',
      attendeesCount: 18,
      dxFactor: 0.67,
      dyFactor: 0.31,
    ),
    _MapEventPin(
      id: 'ev_run',
      title: '5K Run',
      category: 'Running',
      venueLabel: 'Av. Salaverry Bike Path',
      scheduleLabel: 'Sat · 7:00 AM',
      attendeesCount: 42,
      dxFactor: 0.50,
      dyFactor: 0.58,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _placePins = List<_MapPlacePin>.from(_fallbackPlacePins);
    _eventPins = List<_MapEventPin>.from(_fallbackEventPins);
    if (_useNativeMapbox && AppConfig.mapboxAccessToken.isNotEmpty) {
      MapboxOptions.setAccessToken(AppConfig.mapboxAccessToken);
    }
    _loadNearbyMapData();
  }

  Future<void> _syncMapboxAnnotations() async {
    final manager = _circleAnnotationManager;
    if (manager == null) return;
    await manager.deleteAll();
    final options = <CircleAnnotationOptions>[];
    for (var i = 0; i < _placePins.length; i++) {
      final p = _placePins[i];
      final lat = _centerLat + (p.dyFactor - 0.5) * 0.015;
      final lng = _centerLng + (p.dxFactor - 0.5) * 0.015;
      options.add(
        CircleAnnotationOptions(
          geometry: Point(coordinates: Position(lng, lat)),
          circleRadius: 10.0,
          circleColor: AppColors.primaryAction.toARGB32(),
          circleStrokeWidth: 2.5,
          circleStrokeColor: Colors.white.toARGB32(),
        ),
      );
    }
    if (options.isNotEmpty) {
      await manager.createMulti(options);
    }
  }

  bool _isBookmarked(String placeName) {
    return _localBookmarkedNames.contains(placeName) ||
        widget.externalBookmarkedNames.contains(placeName);
  }

  Future<void> _loadNearbyMapData({bool requestGps = false}) async {
    if (requestGps) {
      try {
        final serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
        if (serviceEnabled) {
          var permission = await geo.Geolocator.checkPermission();
          if (permission == geo.LocationPermission.denied) {
            permission = await geo.Geolocator.requestPermission();
          }
          if (permission == geo.LocationPermission.always ||
              permission == geo.LocationPermission.whileInUse) {
            final pos = await geo.Geolocator.getCurrentPosition();
            _centerLat = pos.latitude;
            _centerLng = pos.longitude;
            _mapboxMap?.flyTo(
              CameraOptions(
                center: Point(coordinates: Position(_centerLng, _centerLat)),
                zoom: 13.5,
              ),
              MapAnimationOptions(duration: 600),
            );
          }
        }
      } catch (_) {
        // Mantiene coordenadas por defecto en tests o sin GPS activo.
      }
    }

    if (!CredsApiService.instance.hasSession) return;

    setState(() => _isLoadingMap = true);
    try {
      final results = await Future.wait([
        CredsApiService.instance.getNearbyPlaces(
          lat: _centerLat,
          lng: _centerLng,
          limit: 12,
        ),
        CredsApiService.instance.getNearbyEvents(
          lat: _centerLat,
          lng: _centerLng,
          limit: 10,
        ),
        CredsApiService.instance.getPlacesBbox(
          minLng: _centerLng - 0.04,
          minLat: _centerLat - 0.04,
          maxLng: _centerLng + 0.04,
          maxLat: _centerLat + 0.04,
        ).catchError((_) => const <String, dynamic>{}),
      ]);
      if (!mounted) return;

      final apiPlaces = results[0] as List<CredsNearbyPlaceItem>;
      final apiEvents = results[1] as List<CredsNearbyEventItem>;

      setState(() {
        if (apiPlaces.isNotEmpty) {
          _placePins = apiPlaces.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            const offsets = [
              (0.32, 0.30),
              (0.68, 0.28),
              (0.26, 0.58),
              (0.66, 0.54),
              (0.48, 0.42),
              (0.40, 0.66),
            ];
            final pos = offsets[idx % offsets.length];
            final dist = item.distanceMeters != null
                ? '${item.distanceMeters} m'
                : '500 m';
            return _MapPlacePin(
              id: item.place.id,
              name: item.place.name,
              categoryLine:
                  '${item.place.shortCategory} · ${item.place.activitiesLabel}',
              address: item.place.address.isNotEmpty
                  ? '${item.place.address}, ${item.place.neighborhood}'
                  : item.place.neighborhood,
              rating: (9.5 - (idx * 0.2)).clamp(8.0, 9.8),
              distanceLabel: dist,
              followersCount: 10 + (idx * 4),
              dxFactor: pos.$1,
              dyFactor: pos.$2,
            );
          }).toList();
        }
        if (apiEvents.isNotEmpty) {
          _eventPins = apiEvents.asMap().entries.map((entry) {
            final idx = entry.key;
            final ev = entry.value;
            const offsets = [
              (0.36, 0.34),
              (0.67, 0.31),
              (0.50, 0.58),
              (0.30, 0.62),
            ];
            final pos = offsets[idx % offsets.length];
            return _MapEventPin(
              id: ev.id,
              title: ev.title,
              category: ev.category,
              venueLabel: ev.venueLabel,
              scheduleLabel: ev.scheduleLabel,
              attendeesCount: ev.attendeesCount,
              dxFactor: pos.$1,
              dyFactor: pos.$2,
            );
          }).toList();
        }
        _isLoadingMap = false;
      });
    } on CredsApiException {
      if (!mounted) return;
      setState(() => _isLoadingMap = false);
    }
  }

  List<_MapPlacePin> get _visiblePlacePins {
    var list = _placePins;
    if (_selectedFilter == 'My favorites') {
      final favs = list.where((p) => _isBookmarked(p.name)).toList();
      if (favs.isNotEmpty) list = favs;
    }
    if (_advancedFilters.categories.isNotEmpty) {
      final filtered = list.where((p) {
        return _advancedFilters.categories.any(
          (cat) => p.categoryLine.toLowerCase().contains(cat.toLowerCase()),
        );
      }).toList();
      if (filtered.isNotEmpty) list = filtered;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final isEventsMode = _selectedFilter == 'Events';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Cabecera EXPLORE + Buscador + Filtros
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 0.75.rem),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'EXPLORE',
                    style: GoogleFonts.poppins(
                      fontSize: 0.9375.rem,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.8,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: AppColors.textSecondary,
                      ),
                      SizedBox(width: 0.25.rem),
                      Text(
                        'Jesús María, Lima',
                        style: GoogleFonts.poppins(
                          fontSize: 0.75.rem,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 0.75.rem),
              AppSearchBar(
                readOnly: true,
                hintText: 'Search for places or friends',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ExploreSearchScreen(
                      currentUserHandle: widget.currentUserHandle,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 0.75.rem),
              Row(
                children: [
                  Expanded(
                    child: AppFilterChips(
                      options: _mapFilters,
                      selected: _selectedFilter,
                      onSelected: (filter) {
                        setState(() {
                          _selectedFilter = filter;
                          if (filter == 'Events') {
                            _selectedPlace = null;
                            _selectedEvent = _eventPins.first;
                          } else {
                            _selectedEvent = null;
                          }
                        });
                      },
                    ),
                  ),
                  SizedBox(width: 0.5.rem),
                  InkWell(
                    onTap: () async {
                      final updated = await Navigator.of(context)
                          .push<ExploreFilterState>(
                            MaterialPageRoute(
                              builder: (_) => ExploreMoreFiltersScreen(
                                initialState: _advancedFilters,
                              ),
                            ),
                          );
                      if (updated == null || !mounted) return;
                      setState(() => _advancedFilters = updated);
                    },
                    borderRadius: BorderRadius.circular(12.0),
                    child: Container(
                      width: 2.25.rem,
                      height: 2.25.rem,
                      decoration: BoxDecoration(
                        color: _advancedFilters.hasActiveFilters
                            ? AppColors.primaryAction
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(
                          color: _advancedFilters.hasActiveFilters
                              ? AppColors.primaryAction
                              : AppColors.border,
                        ),
                      ),
                      child: Icon(
                        Icons.tune_rounded,
                        size: 18,
                        color: _advancedFilters.hasActiveFilters
                            ? AppColors.onPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // 2. Lienzo interactivo del mapa con pines y tarjetas flotantes
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              return Stack(
                children: [
                  // Mapa Mapbox real en móvil (o lienzo estilo Figma en Web/Tests)
                  Positioned.fill(
                    child: _useNativeMapbox
                        ? MapWidget(
                            key: const ValueKey('creds_mapbox_map'),
                            cameraOptions: CameraOptions(
                              center: Point(
                                coordinates: Position(_centerLng, _centerLat),
                              ),
                              zoom: 13.2,
                            ),
                            onMapCreated: (mapboxMap) async {
                              _mapboxMap = mapboxMap;
                              _circleAnnotationManager = await mapboxMap
                                  .annotations
                                  .createCircleAnnotationManager();
                              await _syncMapboxAnnotations();
                            },
                            onTapListener: (_) {
                              setState(() {
                                _selectedPlace = null;
                                _selectedEvent = null;
                              });
                            },
                          )
                        : GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedPlace = null;
                                _selectedEvent = null;
                              });
                            },
                            child: CustomPaint(
                              painter: _CredsStreetMapPainter(),
                            ),
                          ),
                  ),

                  // Punto de ubicación actual del usuario
                  Positioned(
                    left: width * 0.48 - 14,
                    top: height * 0.44 - 14,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: AppColors.primaryAction.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.primaryAction,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Pines de lugares o eventos
                  if (isEventsMode)
                    ..._eventPins.map((ev) {
                      final isSelected = _selectedEvent?.id == ev.id;
                      return Positioned(
                        left: (width * ev.dxFactor - 58).clamp(
                          12.0,
                          width - 136.0,
                        ),
                        top: (height * ev.dyFactor - 18).clamp(
                          12.0,
                          height - 90.0,
                        ),
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedEvent = ev);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            padding: EdgeInsets.symmetric(
                              horizontal: 0.625.rem,
                              vertical: 0.375.rem,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryAction
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(20.0),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryAction
                                    : AppColors.border,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.event_available_rounded,
                                  size: 14,
                                  color: isSelected
                                      ? AppColors.onPrimary
                                      : AppColors.textPrimary,
                                ),
                                SizedBox(width: 0.25.rem),
                                Text(
                                  ev.title,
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
                    })
                  else
                    ..._visiblePlacePins.map((pin) {
                      final isSelected = _selectedPlace?.id == pin.id;
                      return Positioned(
                        left: (width * pin.dxFactor - 36).clamp(
                          12.0,
                          width - 96.0,
                        ),
                        top: (height * pin.dyFactor - 18).clamp(
                          12.0,
                          height - 90.0,
                        ),
                        child: GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedPlace = pin);
                          },
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 0.625.rem,
                                  vertical: 0.375.rem,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primaryAction
                                      : AppColors.surface,
                                  borderRadius: BorderRadius.circular(20.0),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primaryAction
                                        : AppColors.border,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.10,
                                      ),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: isSelected
                                          ? AppColors.onPrimary
                                          : AppColors.textPrimary,
                                    ),
                                    SizedBox(width: 0.1875.rem),
                                    Text(
                                      pin.rating.toStringAsFixed(1),
                                      style: GoogleFonts.poppins(
                                        fontSize: 0.75.rem,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? AppColors.onPrimary
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 0.1875.rem),
                              Text(
                                pin.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 0.6875.rem,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),

                  if (_isLoadingMap)
                    Positioned(
                      top: 0.75.rem,
                      left: 0,
                      right: 0,
                      child: const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: AppColors.primaryAction,
                          ),
                        ),
                      ),
                    ),

                  // Botones flotantes a la derecha (Clubs cercanos + GPS)
                  Positioned(
                    right: 1.25.rem,
                    bottom:
                        (_selectedPlace != null || _selectedEvent != null)
                        ? 14.5.rem
                        : 1.25.rem,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _MapFloatingButton(
                          tooltip: 'Nearby clubs',
                          icon: Icons.groups_rounded,
                          label: 'Clubs',
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const NearbyClubsScreen(),
                            ),
                          ),
                        ),
                        SizedBox(height: 0.625.rem),
                        _MapFloatingButton(
                          tooltip: 'Recenter GPS',
                          icon: Icons.my_location_rounded,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _loadNearbyMapData(requestGps: true);
                            AppFeedback.show(
                              context,
                              'Map centered near Jesús María',
                              preferBottom: true,
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // Tarjeta flotante de Lugar seleccionado (`01-a.png`)
                  if (_selectedPlace != null)
                    Positioned(
                      left: 1.0.rem,
                      right: 1.0.rem,
                      bottom: 0.875.rem,
                      child: _buildPlacePreviewCard(_selectedPlace!),
                    ),

                  // Tarjeta flotante de Evento seleccionado (`01-b.png`)
                  if (_selectedEvent != null)
                    Positioned(
                      left: 1.0.rem,
                      right: 1.0.rem,
                      bottom: 0.875.rem,
                      child: _buildEventPreviewCard(_selectedEvent!),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPlacePreviewCard(_MapPlacePin pin) {
    final saved = _isBookmarked(pin.name);
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PlaceDetailScreen(
            placeId: pin.id,
            placeName: pin.name,
            categorySubtitle: pin.categoryLine,
            location: pin.address,
            overallRating: pin.rating,
            initiallyBookmarked: saved,
          ),
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(1.0.rem),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18.0),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    pin.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 1.0.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                AppPlaceQuickActions(
                  isBookmarked: saved,
                  onBookmarkTap: () async {
                    final res = await AddFavoriteSheet.show(
                      context,
                      placeId: pin.id,
                      placeName: pin.name,
                      placeCategory: pin.categoryLine.split('·').first.trim(),
                      fullLocation: pin.address,
                      isEditing: saved,
                    );
                    if (res == null || !mounted) return;
                    setState(() {
                      if (res.removed) {
                        _localBookmarkedNames.remove(pin.name);
                      } else {
                        _localBookmarkedNames.add(pin.name);
                      }
                    });
                  },
                  onAddVisitTap: () async {
                    await AddVisitSheet.show(
                      context,
                      placeId: pin.id,
                      placeName: pin.name,
                      placeSubtitle: pin.categoryLine,
                      fullLocation: pin.address,
                    );
                  },
                ),
              ],
            ),
            SizedBox(height: 0.25.rem),
            Row(
              children: [
                AppRatingBadge(rating: pin.rating),
                SizedBox(width: 0.5.rem),
                Expanded(
                  child: Text(
                    pin.categoryLine,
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
            SizedBox(height: 0.25.rem),
            Text(
              pin.address,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                fontSize: 0.75.rem,
                color: AppColors.textMuted,
              ),
            ),
            SizedBox(height: 0.625.rem),
            SizedBox(
              height: 3.5.rem,
              child: Row(
                children: List.generate(4, (index) {
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.only(
                        right: index == 3 ? 0 : 0.375.rem,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.inputSurface,
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.photo_outlined,
                          size: 16,
                          color: AppColors.iconSecondary,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            SizedBox(height: 0.625.rem),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Open · Today 6:00–22:00 · ${pin.distanceLabel}',
                  style: GoogleFonts.poppins(
                    fontSize: 0.6875.rem,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${pin.followersCount} followers',
                  style: GoogleFonts.poppins(
                    fontSize: 0.6875.rem,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventPreviewCard(_MapEventPin ev) {
    return Container(
      padding: EdgeInsets.all(1.0.rem),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.0),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ev.title,
                  style: GoogleFonts.poppins(
                    fontSize: 1.0.rem,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              AppTagPill(label: ev.category, dense: true),
            ],
          ),
          SizedBox(height: 0.375.rem),
          Text(
            '${ev.scheduleLabel} · ${ev.venueLabel}',
            style: GoogleFonts.poppins(
              fontSize: 0.75.rem,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 0.75.rem),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${ev.attendeesCount} members going',
                style: GoogleFonts.poppins(
                  fontSize: 0.75.rem,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              InkWell(
                onTap: () async {
                  if (CredsApiService.instance.hasSession &&
                      ev.id.contains('-')) {
                    try {
                      await CredsApiService.instance.registerToEvent(ev.id);
                    } catch (_) {}
                  }
                  if (!context.mounted) return;
                  AppFeedback.showSuccess(
                    context,
                    'Registered for ${ev.title}',
                    preferBottom: true,
                  );
                },
                borderRadius: BorderRadius.circular(10.0),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 0.875.rem,
                    vertical: 0.4375.rem,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryAction,
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  child: Text(
                    'Register',
                    style: GoogleFonts.poppins(
                      fontSize: 0.75.rem,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MapFloatingButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final String? label;
  final VoidCallback onTap;

  const _MapFloatingButton({
    required this.tooltip,
    required this.icon,
    this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(100),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: label != null ? 0.875.rem : 0.75.rem,
              vertical: 0.75.rem,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: AppColors.textPrimary),
                if (label != null) ...[
                  SizedBox(width: 0.375.rem),
                  Text(
                    label!,
                    style: GoogleFonts.poppins(
                      fontSize: 0.75.rem,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPlacePin {
  final String id;
  final String name;
  final String categoryLine;
  final String address;
  final double rating;
  final String distanceLabel;
  final int followersCount;
  final double dxFactor;
  final double dyFactor;

  const _MapPlacePin({
    required this.id,
    required this.name,
    required this.categoryLine,
    required this.address,
    required this.rating,
    required this.distanceLabel,
    required this.followersCount,
    required this.dxFactor,
    required this.dyFactor,
  });
}

class _MapEventPin {
  final String id;
  final String title;
  final String category;
  final String venueLabel;
  final String scheduleLabel;
  final int attendeesCount;
  final double dxFactor;
  final double dyFactor;

  const _MapEventPin({
    required this.id,
    required this.title,
    required this.category,
    required this.venueLabel,
    required this.scheduleLabel,
    required this.attendeesCount,
    required this.dxFactor,
    required this.dyFactor,
  });
}

/// Pintor del mapa callejero limpio en tonos neutros de Figma (`05/01.png`).
class _CredsStreetMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFF3F4F6);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Áreas verdes / parques suaves
    final parkPaint = Paint()..color = const Color(0xFFE7ECE9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.08,
          size.height * 0.10,
          size.width * 0.26,
          size.height * 0.20,
        ),
        const Radius.circular(18),
      ),
      parkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.62,
          size.height * 0.64,
          size.width * 0.30,
          size.height * 0.22,
        ),
        const Radius.circular(18),
      ),
      parkPaint,
    );

    // Calles secundarias
    final minorRoad = Paint()
      ..color = Colors.white
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke;

    for (final yFactor in [0.22, 0.44, 0.68, 0.84]) {
      canvas.drawLine(
        Offset(0, size.height * yFactor),
        Offset(size.width, size.height * yFactor),
        minorRoad,
      );
    }
    for (final xFactor in [0.20, 0.48, 0.78]) {
      canvas.drawLine(
        Offset(size.width * xFactor, 0),
        Offset(size.width * xFactor, size.height),
        minorRoad,
      );
    }

    // Avenidas diagonales principales (Av. Brasil y Av. San Felipe)
    final majorRoad = Paint()
      ..color = Colors.white
      ..strokeWidth = 13.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.12, 0),
      Offset(size.width * 0.88, size.height),
      majorRoad,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.56),
      Offset(size.width, size.height * 0.30),
      majorRoad,
    );

    _drawStreetLabel(
      canvas,
      'Av. San Felipe',
      Offset(size.width * 0.14, size.height * 0.49),
    );
    _drawStreetLabel(
      canvas,
      'Av. Brasil',
      Offset(size.width * 0.56, size.height * 0.72),
    );
  }

  void _drawStreetLabel(Canvas canvas, String text, Offset offset) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: GoogleFonts.poppins(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: AppColors.textMuted,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pantalla de Clubes Cercanos desde el mapa (`05 Exploracion con mapas/02.png`).
class NearbyClubsScreen extends StatefulWidget {
  const NearbyClubsScreen({super.key});

  @override
  State<NearbyClubsScreen> createState() => _NearbyClubsScreenState();
}

class _NearbyClubsScreenState extends State<NearbyClubsScreen> {
  final Set<String> _joinedIds = {};

  static const _clubs = [
    (
      id: 'club_runners_jm',
      initials: 'RJ',
      name: 'Runners Jesús María',
      members: '48 members · Jesús María',
      rating: 9.8,
      tags: ['Running', '5K & 10K'],
    ),
    (
      id: 'club_fuerza',
      initials: 'FC',
      name: 'Fuerza en comunidad',
      members: '34 members · Jesús María',
      rating: 9.5,
      tags: ['Strength', 'Functional'],
    ),
    (
      id: 'club_pilates_lima',
      initials: 'PL',
      name: 'Pilates Lima',
      members: '29 members · San Isidro',
      rating: 9.2,
      tags: ['Pilates', 'Mobility'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(title: 'Clubs'),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.5.rem),
          children: [
            Text(
              'Clubs near Jesús María',
              style: GoogleFonts.poppins(
                fontSize: 0.9375.rem,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 1.0.rem),
            ..._clubs.map((club) {
              final joined = _joinedIds.contains(club.id);
              return Padding(
                padding: EdgeInsets.only(bottom: 0.875.rem),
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
                          Container(
                            width: 2.75.rem,
                            height: 2.75.rem,
                            decoration: BoxDecoration(
                              color: AppColors.inputSurface,
                              borderRadius: BorderRadius.circular(12.0),
                            ),
                            child: Center(
                              child: Text(
                                club.initials,
                                style: GoogleFonts.poppins(
                                  fontSize: 0.875.rem,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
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
                                  club.members,
                                  style: GoogleFonts.poppins(
                                    fontSize: 0.75.rem,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppRatingBadge(rating: club.rating),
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
                                if (!_joinedIds.remove(club.id)) {
                                  _joinedIds.add(club.id);
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(10.0),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 1.0.rem,
                                vertical: 0.4375.rem,
                              ),
                              decoration: BoxDecoration(
                                color: joined
                                    ? AppColors.surface
                                    : AppColors.primaryAction,
                                borderRadius: BorderRadius.circular(10.0),
                                border: Border.all(
                                  color: joined
                                      ? AppColors.border
                                      : AppColors.primaryAction,
                                ),
                              ),
                              child: Text(
                                joined ? 'Joined' : 'Join',
                                style: GoogleFonts.poppins(
                                  fontSize: 0.8125.rem,
                                  fontWeight: FontWeight.w600,
                                  color: joined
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
              );
            }),
          ],
        ),
      ),
    );
  }
}
