import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/services/creds_api_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/app_rem.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_screen_bar.dart';
import '../../../shared/widgets/app_search_bar.dart';
import '../../../shared/widgets/app_surface_field.dart';
import '../../../shared/widgets/app_tag_pill.dart';
import '../../../shared/widgets/app_user_action_tile.dart';
import '../../../shared/widgets/app_wizard_step_header.dart';

/// Modelo de evento de club (`09 Mis clubes` y `13 Agregar Evento`).
class ClubEventModel {
  final String id;
  final String title;
  final String description;
  final String activity;
  final String dateLabel;
  final String timeRangeLabel;
  final String durationLabel;
  final String locationLabel;
  final int attendeesCount;
  final bool isPast;
  final bool isRegistered;

  const ClubEventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.activity,
    required this.dateLabel,
    required this.timeRangeLabel,
    this.durationLabel = '1 hour 30 minutes',
    required this.locationLabel,
    this.attendeesCount = 16,
    this.isPast = false,
    this.isRegistered = false,
  });

  ClubEventModel copyWith({
    String? title,
    String? description,
    bool? isRegistered,
    int? attendeesCount,
  }) {
    return ClubEventModel(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      activity: activity,
      dateLabel: dateLabel,
      timeRangeLabel: timeRangeLabel,
      durationLabel: durationLabel,
      locationLabel: locationLabel,
      attendeesCount: attendeesCount ?? this.attendeesCount,
      isPast: isPast,
      isRegistered: isRegistered ?? this.isRegistered,
    );
  }
}

/// Detalle de Evento en modo participante (`09 Mis clubes/06.png`) o admin (`11.png`).
class EventDetailScreen extends StatefulWidget {
  final ClubEventModel event;
  final bool isAdmin;

  const EventDetailScreen({
    super.key,
    required this.event,
    this.isAdmin = false,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late bool _isRegistered;
  final Set<String> _friendRequestedIds = {};
  late List<({String id, String initials, String name, String handle})>
  _attendees;

  @override
  void initState() {
    super.initState();
    _isRegistered = widget.event.isRegistered;
    _attendees = [
      (
        id: 'att_1',
        initials: 'SM',
        name: 'Sofía Martínez',
        handle: '@sofi.m · Member',
      ),
      (
        id: 'att_2',
        initials: 'LM',
        name: 'Luis Méndez',
        handle: '@luis.mueve · Member',
      ),
      (
        id: 'att_3',
        initials: 'CR',
        name: 'Camila Rojas',
        handle: '@camila.rojas · Member',
      ),
    ];
    if (CredsApiService.instance.hasSession && widget.event.id.contains('-')) {
      _loadEventAttendees();
    }
  }

  Future<void> _loadEventAttendees() async {
    try {
      final list = await CredsApiService.instance.getEventAttendees(widget.event.id);
      if (!mounted || list.isEmpty) return;
      setState(() {
        _attendees = list
            .map(
              (a) => (
                id: (a['userId'] ?? '') as String,
                initials: ((a['displayName'] as String?) ?? 'U').characters.take(2).toString().toUpperCase(),
                name: (a['displayName'] ?? 'Member') as String,
                handle: a['username'] != null ? '@${a['username']}' : 'Registered',
              ),
            )
            .toList();
      });
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppScreenBar(title: 'Event'),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.5.rem, 1.5.rem, 1.5.rem),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: AppTagPill(label: widget.event.activity),
            ),
            SizedBox(height: 0.625.rem),
            Text(
              widget.event.title,
              style: GoogleFonts.poppins(
                fontSize: 1.375.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.5.rem),
            Text(
              widget.event.description,
              style: GoogleFonts.poppins(
                fontSize: 0.875.rem,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            SizedBox(height: 1.25.rem),
            _buildInfoCard(
              icon: Icons.calendar_today_outlined,
              title: '${widget.event.dateLabel} · ${widget.event.timeRangeLabel}',
              subtitle: 'Duration: ${widget.event.durationLabel}',
            ),
            SizedBox(height: 0.75.rem),
            _buildInfoCard(
              icon: Icons.location_on_outlined,
              title: widget.event.locationLabel,
              subtitle: 'Meeting point',
            ),
            SizedBox(height: 1.25.rem),
            if (widget.isAdmin)
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Edit event',
                      variant: AppButtonVariant.secondary,
                      onPressed: () =>
                          AppFeedback.show(context, 'Event details unlocked'),
                    ),
                  ),
                  SizedBox(width: 0.75.rem),
                  Expanded(
                    child: AppButton(
                      text: 'Invite',
                      onPressed: () => AppFeedback.showSuccess(
                        context,
                        'Event invite link copied',
                      ),
                    ),
                  ),
                ],
              )
            else
              AppButton(
                text: _isRegistered ? 'Registered' : 'Register',
                variant: _isRegistered
                    ? AppButtonVariant.secondary
                    : AppButtonVariant.primary,
                onPressed: () async {
                  HapticFeedback.selectionClick();
                  final nextRegistered = !_isRegistered;
                  if (CredsApiService.instance.hasSession &&
                      widget.event.id.contains('-')) {
                    try {
                      if (nextRegistered) {
                        await CredsApiService.instance
                            .registerToEvent(widget.event.id);
                      } else {
                        await CredsApiService.instance
                            .unregisterFromEvent(widget.event.id);
                      }
                    } catch (_) {}
                  }
                  if (!mounted) return;
                  setState(() => _isRegistered = nextRegistered);
                  AppFeedback.showSuccess(
                    context,
                    _isRegistered
                        ? 'You are registered for ${widget.event.title}'
                        : 'Registration cancelled',
                  );
                },
              ),
            SizedBox(height: 1.75.rem),
            Text(
              'Attendees (${_attendees.length})',
              style: GoogleFonts.poppins(
                fontSize: 1.0.rem,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 0.375.rem),
            ..._attendees.map((person) {
              final requested = _friendRequestedIds.contains(person.id);
              return Column(
                children: [
                  AppUserActionTile(
                    initials: person.initials,
                    name: person.name,
                    subtitle: person.handle,
                    actionLabel: widget.isAdmin
                        ? 'Remove'
                        : (requested ? 'Added' : 'Add friend'),
                    isActionFilled: !widget.isAdmin && !requested,
                    onActionTap: () {
                      HapticFeedback.selectionClick();
                      if (widget.isAdmin) {
                        setState(() {
                          _attendees.removeWhere((a) => a.id == person.id);
                        });
                        AppFeedback.show(
                          context,
                          '${person.name} removed from event',
                        );
                      } else {
                        setState(() {
                          if (!_friendRequestedIds.remove(person.id)) {
                            _friendRequestedIds.add(person.id);
                          }
                        });
                      }
                    },
                  ),
                  const Divider(height: 1, color: AppColors.border),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: EdgeInsets.all(1.0.rem),
      decoration: BoxDecoration(
        color: AppColors.inputSurface,
        borderRadius: BorderRadius.circular(14.0),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textPrimary),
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
        ],
      ),
    );
  }
}

/// Asistente de 4 pasos para crear un evento (`09 Mis clubes/13 Agregar Evento/01–04.png`).
class AddEventWizardScreen extends StatefulWidget {
  final ValueChanged<ClubEventModel> onEventCreated;

  const AddEventWizardScreen({
    super.key,
    required this.onEventCreated,
  });

  @override
  State<AddEventWizardScreen> createState() => _AddEventWizardScreenState();
}

class _AddEventWizardScreenState extends State<AddEventWizardScreen> {
  static const List<String> _activities = [
    'Running',
    'Strength',
    'Pilates',
    'Yoga',
    'Functional',
    'Cycling',
  ];

  static const List<({String name, String address})> _locations = [
    (name: 'Campo de Marte', address: 'Jesús María, Lima'),
    (name: 'Atlas Fitness', address: 'Av. San Felipe 410, Jesús María'),
    (name: 'Parque El Olivar', address: 'San Isidro, Lima'),
    (name: 'Estudio Flow', address: 'Av. Brasil 1420, Jesús María'),
  ];

  final TextEditingController _nameController = TextEditingController(
    text: 'Saturday 5K Social Run',
  );
  final TextEditingController _descController = TextEditingController(
    text: 'Easy pace community run followed by stretching and coffee.',
  );
  final TextEditingController _activitySearchController =
      TextEditingController();
  final TextEditingController _locationSearchController =
      TextEditingController();

  int _step = 1;
  String _startDate = 'Sat, Nov 30';
  String _startTime = '08:00 AM';
  String _endDate = 'Sat, Nov 30';
  String _endTime = '09:30 AM';
  String _selectedActivity = 'Running';
  String _selectedLocation = 'Campo de Marte · Jesús María, Lima';

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _activitySearchController.dispose();
    _locationSearchController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (_step > 1) {
      setState(() => _step--);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _submitEvent() async {
    final title = _nameController.text.trim().isEmpty
        ? 'Club Session'
        : _nameController.text.trim();
    final description = _descController.text.trim().isEmpty
        ? 'Community workout session.'
        : _descController.text.trim();
    String eventId = 'ev_${DateTime.now().millisecondsSinceEpoch}';
    if (CredsApiService.instance.hasSession) {
      try {
        final clubsRes = await CredsApiService.instance.getClubs(mode: 'mine');
        final mine = (clubsRes['items'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? const [];
        final clubId = mine.isNotEmpty ? mine.first['id'] as String? : null;
        if (clubId != null) {
          final createdEvent = await CredsApiService.instance.createClubEvent(clubId, {
            'title': title,
            'description': description,
            'category': _selectedActivity.toLowerCase(),
            'locality': _selectedLocation,
            'startsAt': DateTime.now().add(const Duration(days: 3)).toUtc().toIso8601String(),
          });
          eventId = (createdEvent['id'] as String?) ?? eventId;
        }
      } catch (_) {}
    }

    final created = ClubEventModel(
      id: eventId,
      title: title,
      description: description,
      activity: _selectedActivity,
      dateLabel: _startDate,
      timeRangeLabel: '$_startTime – $_endTime',
      durationLabel: '1 hour 30 minutes',
      locationLabel: _selectedLocation,
      attendeesCount: 1,
      isRegistered: true,
    );

    if (!mounted) return;
    widget.onEventCreated(created);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => EventCreatedScreen(event: created),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppScreenBar(onBack: _handleBack),
      body: SafeArea(
        child: switch (_step) {
          1 => _buildStep1(),
          2 => _buildStep2(),
          3 => _buildStep3(),
          _ => _buildStep4(),
        },
      ),
    );
  }

  Widget _buildStep1() {
    final valid =
        _nameController.text.trim().isNotEmpty &&
        _descController.text.trim().isNotEmpty;
    return Column(
      children: [
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            children: [
              const AppWizardStepHeader(
                currentStep: 1,
                totalSteps: 4,
                title: 'Tell us more about your event.',
                subtitle: 'Give members a clear idea of what to expect.',
              ),
              SizedBox(height: 1.5.rem),
              AppSurfaceField(
                label: 'Event Name *',
                controller: _nameController,
                hintText: 'e.g. Morning 5K Run',
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 1.125.rem),
              AppSurfaceField(
                label: 'Event Description *',
                controller: _descController,
                hintText: 'Pace, equipment needed, post-workout plans...',
                maxLines: 4,
                minLines: 3,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
          child: AppButton(
            text: 'Continue',
            onPressed: valid ? () => setState(() => _step = 2) : null,
          ),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            children: [
              const AppWizardStepHeader(
                currentStep: 2,
                totalSteps: 4,
                title: 'When is the event?',
                subtitle: 'Set start and end date and time.',
              ),
              SizedBox(height: 1.5.rem),
              Row(
                children: [
                  Expanded(
                    child: _ScheduleFieldTile(
                      label: 'Start Date *',
                      value: _startDate,
                      icon: Icons.calendar_today_outlined,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().add(
                            const Duration(days: 2),
                          ),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (picked != null && mounted) {
                          setState(() {
                            _startDate = '${picked.day}/${picked.month}/${picked.year}';
                            _endDate = _startDate;
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 0.75.rem),
                  Expanded(
                    child: _ScheduleFieldTile(
                      label: 'Start time *',
                      value: _startTime,
                      icon: Icons.access_time_rounded,
                      onTap: () => setState(() => _startTime = '07:30 AM'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.125.rem),
              Row(
                children: [
                  Expanded(
                    child: _ScheduleFieldTile(
                      label: 'End Date *',
                      value: _endDate,
                      icon: Icons.calendar_today_outlined,
                      onTap: () {},
                    ),
                  ),
                  SizedBox(width: 0.75.rem),
                  Expanded(
                    child: _ScheduleFieldTile(
                      label: 'End time *',
                      value: _endTime,
                      icon: Icons.access_time_rounded,
                      onTap: () => setState(() => _endTime = '09:00 AM'),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.25.rem),
              Container(
                padding: EdgeInsets.all(0.875.rem),
                decoration: BoxDecoration(
                  color: AppColors.inputSurface,
                  borderRadius: BorderRadius.circular(12.0),
                ),
                child: Text(
                  'Duration: 1 hour 30 minutes',
                  style: GoogleFonts.poppins(
                    fontSize: 0.8125.rem,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
          child: AppButton(
            text: 'Continue',
            onPressed: () => setState(() => _step = 3),
          ),
        ),
      ],
    );
  }

  Widget _buildStep3() {
    final q = _activitySearchController.text.trim().toLowerCase();
    final filtered = _activities
        .where((a) => q.isEmpty || a.toLowerCase().contains(q))
        .toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            children: [
              const AppWizardStepHeader(
                currentStep: 3,
                totalSteps: 4,
                title: 'Choose an activity',
                subtitle: 'Select the main workout discipline for this event.',
              ),
              SizedBox(height: 1.25.rem),
              AppSearchBar(
                controller: _activitySearchController,
                hintText: 'Search activities',
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 1.0.rem),
              ...filtered.map((activity) {
                final isSelected = _selectedActivity == activity;
                return Padding(
                  padding: EdgeInsets.only(bottom: 0.625.rem),
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedActivity = activity);
                    },
                    borderRadius: BorderRadius.circular(14.0),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 1.0.rem,
                        vertical: 0.9375.rem,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.inputSurface
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryAction
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              activity,
                              style: GoogleFonts.poppins(
                                fontSize: 0.9375.rem,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            isSelected
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? AppColors.primaryAction
                                : AppColors.border,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
          child: AppButton(
            text: 'Continue',
            onPressed: () => setState(() => _step = 4),
          ),
        ),
      ],
    );
  }

  Widget _buildStep4() {
    final q = _locationSearchController.text.trim().toLowerCase();
    final filtered = _locations
        .where(
          (l) =>
              q.isEmpty ||
              l.name.toLowerCase().contains(q) ||
              l.address.toLowerCase().contains(q),
        )
        .toList();

    return Column(
      children: [
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(1.5.rem, 0.25.rem, 1.5.rem, 1.5.rem),
            children: [
              const AppWizardStepHeader(
                currentStep: 4,
                totalSteps: 4,
                title: 'Where will they meet?',
                subtitle: 'Pick a venue, studio or outdoor meeting spot.',
              ),
              SizedBox(height: 1.25.rem),
              AppSearchBar(
                controller: _locationSearchController,
                hintText: 'Search places or parks',
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 1.0.rem),
              ...filtered.map((loc) {
                final full = '${loc.name} · ${loc.address}';
                final isSelected = _selectedLocation == full;
                return Padding(
                  padding: EdgeInsets.only(bottom: 0.625.rem),
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _selectedLocation = full);
                    },
                    borderRadius: BorderRadius.circular(14.0),
                    child: Container(
                      padding: EdgeInsets.all(1.0.rem),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.inputSurface
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(14.0),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryAction
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loc.name,
                                  style: GoogleFonts.poppins(
                                    fontSize: 0.9375.rem,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  loc.address,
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
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            color: isSelected
                                ? AppColors.primaryAction
                                : AppColors.border,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(1.5.rem, 0.75.rem, 1.5.rem, 1.25.rem),
          child: AppButton(
            text: 'Register an event',
            onPressed: _submitEvent,
          ),
        ),
      ],
    );
  }
}

class _ScheduleFieldTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _ScheduleFieldTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 0.8125.rem,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 0.375.rem),
        InkWell(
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
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      fontSize: 0.8125.rem,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Icon(icon, size: 16, color: AppColors.textSecondary),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Pantalla de confirmación `'Event created!'` (`09 Mis clubes/13 Agregar Evento/05.png`).
class EventCreatedScreen extends StatefulWidget {
  final ClubEventModel event;

  const EventCreatedScreen({super.key, required this.event});

  @override
  State<EventCreatedScreen> createState() => _EventCreatedScreenState();
}

class _EventCreatedScreenState extends State<EventCreatedScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _invitedIds = {};

  static const _friends = [
    (id: 'f1', initials: 'SM', name: 'Sofía Martínez', handle: '@sofi.m'),
    (id: 'f2', initials: 'LM', name: 'Luis Méndez', handle: '@luis.mueve'),
    (id: 'f3', initials: 'DP', name: 'Diego Pérez', handle: '@diego.activo'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchController.text.trim().toLowerCase();
    final filtered = _friends
        .where((f) => q.isEmpty || f.name.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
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
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  1.5.rem,
                  0.25.rem,
                  1.5.rem,
                  1.5.rem,
                ),
                children: [
                  Text(
                    'Event created!',
                    style: GoogleFonts.poppins(
                      fontSize: 1.5.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.375.rem),
                  Text(
                    'Your event is live in the club calendar.',
                    style: GoogleFonts.poppins(
                      fontSize: 0.875.rem,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: 1.25.rem),
                  Container(
                    padding: EdgeInsets.all(1.125.rem),
                    decoration: BoxDecoration(
                      color: AppColors.inputSurface,
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTagPill(label: widget.event.activity, dense: true),
                        SizedBox(height: 0.5.rem),
                        Text(
                          widget.event.title,
                          style: GoogleFonts.poppins(
                            fontSize: 1.0625.rem,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 0.25.rem),
                        Text(
                          '${widget.event.dateLabel} · ${widget.event.timeRangeLabel}',
                          style: GoogleFonts.poppins(
                            fontSize: 0.8125.rem,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 0.125.rem),
                        Text(
                          widget.event.locationLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 0.8125.rem,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 1.5.rem),
                  Text(
                    'Invite friends',
                    style: GoogleFonts.poppins(
                      fontSize: 1.0.rem,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 0.625.rem),
                  AppSearchBar(
                    controller: _searchController,
                    hintText: 'Search friends',
                    onChanged: (_) => setState(() {}),
                  ),
                  SizedBox(height: 0.5.rem),
                  ...filtered.map((friend) {
                    final invited = _invitedIds.contains(friend.id);
                    return Column(
                      children: [
                        AppUserActionTile(
                          initials: friend.initials,
                          name: friend.name,
                          subtitle: friend.handle,
                          actionLabel: invited ? 'Invited' : 'Invite',
                          isActionFilled: !invited,
                          onActionTap: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              if (!_invitedIds.remove(friend.id)) {
                                _invitedIds.add(friend.id);
                              }
                            });
                          },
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
                text: 'Done',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
