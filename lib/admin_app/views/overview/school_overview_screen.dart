import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

/// Events & Exams (Admin): modern gradient header, KPI tiles with
/// count-ups and share bars, then colour-coded timeline cards —
/// events in calendar teal, exams in datesheet burgundy with subject
/// colour-coding. On web the two lists sit side by side so the
/// wide screen is fully used; mobile stays a single rich column.
class SchoolOverviewScreen extends StatefulWidget {
  /// Test hooks: when provided, the screen renders these rows
  /// without touching Supabase.
  final List<Map<String, String>>? initialEvents;
  final List<Map<String, String>>? initialExams;

  const SchoolOverviewScreen({
    super.key,
    this.initialEvents,
    this.initialExams,
  });

  @override
  State<SchoolOverviewScreen> createState() => _SchoolOverviewScreenState();
}

class _SchoolOverviewScreenState extends State<SchoolOverviewScreen> {
  late final AdminController _controller;

  bool get _testMode =>
      widget.initialEvents != null || widget.initialExams != null;

  @override
  void initState() {
    super.initState();
    if (_testMode) {
      _controller = AdminController();
      _controller.events.assignAll(widget.initialEvents ?? const []);
      _controller.exams.assignAll(widget.initialExams ?? const []);
      _controller.classes.assignAll(const ['Class 5', 'Class 6']);
    } else {
      _controller = Get.isRegistered<AdminController>()
          ? Get.find<AdminController>()
          : Get.put(AdminController());
      // Always reload on open: previously this tab only ever
      // showed whatever the one-time login load fetched, so a
      // failed/stale load left it empty forever.
      Future.microtask(_controller.loadEventsAndExams);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width >= kWebBreakpoint
                  ? 1280
                  : 980,
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 14 : 16,
                    compact ? 11 : 14,
                    compact ? 14 : 16,
                    0,
                  ),
                  child: ModernInnerHeader(
                    title: 'Events & Exams',
                    subtitle: 'Everything coming up at school',
                    icon: Icons.event_rounded,
                    gradientColors: [AppColors.calendar, AppColors.datesheet],
                    onBack: () => Get.back(),
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 1024;
                      // Mobile (<1024): KPI summary fixed under
                      // the header, lists scroll. Web: summary
                      // scrolls with the lists.
                      Widget buildList() => RefreshIndicator(
                        color: AppColors.calendar,
                        onRefresh: _testMode
                            ? () async {}
                            : controller.loadEventsAndExams,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            compact ? 14 : 16,
                            compact ? 12 : 16,
                            compact ? 14 : 16,
                            isWide ? 420 : 28,
                          ),
                          children: [
                            if (isWide) _kpiRow(compact, controller),
                            _statusBanner(compact, controller),
                            SizedBox(height: compact ? 14 : 22),
                            if (isWide)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _eventsSection(context, controller),
                                  ),
                                  const SizedBox(width: 22),
                                  Expanded(
                                    child: _examsSection(context, controller),
                                  ),
                                ],
                              )
                            else ...[
                              _eventsSection(context, controller),
                              const SizedBox(height: 24),
                              _examsSection(context, controller),
                            ],
                          ],
                        ),
                      );
                      return Obx(
                        () => isWide
                            ? buildList()
                            : Column(
                                children: [
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      compact ? 14 : 16,
                                      compact ? 12 : 16,
                                      compact ? 14 : 16,
                                      0,
                                    ),
                                    child: _kpiRow(compact, controller),
                                  ),
                                  Expanded(child: buildList()),
                                ],
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // KPI tiles: count-up numbers + animated share bars
  // ---------------------------------------------------------------------------

  /// Loading / error strip: a failed load now says so with a
  /// Retry button instead of silently showing empty lists.
  Widget _statusBanner(bool compact, AdminController controller) {
    if (controller.eventsExamsLoading.value &&
        controller.events.isEmpty &&
        controller.exams.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: compact ? 12 : 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: AppColors.calendar,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'Loading events & exams...',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }
    final error = controller.eventsExamsError.value;
    if (error.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: compact ? 12 : 16),
      child: SoftCard(
        tint: AppColors.notification,
        padding: EdgeInsets.fromLTRB(
          compact ? 12 : 14,
          compact ? 10 : 12,
          compact ? 12 : 14,
          compact ? 10 : 12,
        ),
        child: Row(
          children: [
            Icon(
              Icons.cloud_off_rounded,
              color: AppColors.notification,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                error,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 10),
            PressScale(
              onTap: controller.loadEventsAndExams,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: bandGradient([
                      AppColors.calendar,
                      AppColors.primary,
                    ]),
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Retry',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpiRow(bool compact, AdminController controller) {
    final events = controller.events.length;
    final exams = controller.exams.length;
    final total = events + exams;
    double share(int v) => total == 0 ? 0 : v / total * 100;
    return Row(
      children: [
        Expanded(
          child: _KpiTile(
            icon: Icons.event_rounded,
            label: 'Events',
            value: events,
            percent: share(events),
            color: AppColors.calendar,
            delay: 0,
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        Expanded(
          child: _KpiTile(
            icon: Icons.description_rounded,
            label: 'Exams',
            value: exams,
            percent: share(exams),
            color: AppColors.datesheet,
            delay: 1,
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        Expanded(
          child: _KpiTile(
            icon: Icons.upcoming_rounded,
            label: 'Total Upcoming',
            value: total,
            percent: total == 0 ? 0 : 100,
            color: AppColors.primary,
            delay: 2,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Sections
  // ---------------------------------------------------------------------------
  Widget _eventsSection(BuildContext context, AdminController controller) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          compact,
          title: 'Upcoming Events',
          count: controller.events.length,
          color: AppColors.calendar,
          addLabel: 'Add Event',
          addIcon: Icons.event_rounded,
          onAdd: () => _showEventForm(context, controller),
        ),
        SizedBox(height: compact ? 9 : 12),
        if (controller.events.isEmpty)
          SoftCard(
            tint: AppColors.calendar,
            child: GlassEmptyState(
              icon: Icons.event_rounded,
              title: 'No events scheduled',
              subtitle: 'Tap Add Event to schedule the first one.',
              color: AppColors.calendar,
            ),
          ),
        for (var i = 0; i < controller.events.length; i++)
          StaggeredItem(
            index: i,
            child: _timelineRow(
              compact,
              dateRaw: controller.events[i]['dateRaw'] ?? '',
              color: AppColors.calendar,
              isLast: i == controller.events.length - 1,
              child: _eventCard(context, controller, controller.events[i]),
            ),
          ),
      ],
    );
  }

  Widget _examsSection(BuildContext context, AdminController controller) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          compact,
          title: 'Exams / Date Sheet',
          count: controller.exams.length,
          color: AppColors.datesheet,
          addLabel: 'Add Exam',
          addIcon: Icons.description_rounded,
          onAdd: () => _showExamForm(context, controller),
        ),
        SizedBox(height: compact ? 9 : 12),
        if (controller.exams.isEmpty)
          SoftCard(
            tint: AppColors.datesheet,
            child: GlassEmptyState(
              icon: Icons.description_rounded,
              title: 'No exams scheduled',
              subtitle: 'Tap Add Exam to publish a date sheet.',
              color: AppColors.datesheet,
            ),
          ),
        for (var i = 0; i < controller.exams.length; i++)
          StaggeredItem(
            index: i,
            child: _timelineRow(
              compact,
              dateRaw: controller.exams[i]['dateRaw'] ?? '',
              color: SubjectColors.of(controller.exams[i]['subject']),
              isLast: i == controller.exams.length - 1,
              child: _examCard(context, controller, controller.exams[i]),
            ),
          ),
      ],
    );
  }

  Widget _sectionHeader(
    bool compact, {
    required String title,
    required int count,
    required Color color,
    required String addLabel,
    required IconData addIcon,
    required VoidCallback onAdd,
  }) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color, color.withOpacity(0.45)],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 15 : 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 7 : 8,
              vertical: 2.5,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.16), color.withOpacity(0.08)],
              ),
              borderRadius: BorderRadius.circular(compact ? 16 : 20),
              border: Border.all(color: color.withOpacity(0.22)),
            ),
            child: Text(
              '$count',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        PressScale(
          onTap: onAdd,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [bandShade(color), bandShade(color).withOpacity(0.72)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(compact ? 0.22 : 0.34),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(addIcon, color: Colors.white, size: 16),
                const SizedBox(width: 6),
                Text(
                  addLabel,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 12 : 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Timeline rail: gradient date badge, glowing node and a
  /// fading connector line running into the next card.
  Widget _timelineRow(
    bool compact, {
    required String dateRaw,
    required Color color,
    required bool isLast,
    required Widget child,
  }) {
    final date = DateTime.tryParse(dateRaw);
    final isToday = date != null && DateUtils.isSameDay(date, DateTime.now());
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: compact ? 42 : 52,
            child: Column(
              children: [
                Container(
                  width: compact ? 42 : 48,
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isToday
                          ? [
                              bandShade(color),
                              bandShade(color).withOpacity(0.7),
                            ]
                          : [color.withOpacity(0.14), color.withOpacity(0.06)],
                    ),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: color.withOpacity(isToday ? 0.4 : 0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(isToday ? 0.35 : 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        date == null ? '—' : '${date.day}',
                        style: TextStyle(
                          color: isToday ? Colors.white : color,
                          fontSize: compact ? 15.5 : 17,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        date == null
                            ? ''
                            : DateFormat('MMM').format(date).toUpperCase(),
                        style: TextStyle(
                          color: isToday
                              ? Colors.white.withOpacity(0.9)
                              : color.withOpacity(0.8),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2.5,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [color.withOpacity(0.4), AppColors.border],
                        ),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Cards
  // ---------------------------------------------------------------------------
  Widget _eventCard(
    BuildContext context,
    AdminController controller,
    Map<String, String> event,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final className = event['className'] ?? '';
    final type = event['type'] ?? '';
    final color = _eventTypeColor(type);
    return SoftCard(
      tint: color,
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 14,
        compact ? 10 : 13,
        10,
        compact ? 10 : 13,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _gradientIconTile(compact, _eventTypeIcon(type), color),
          SizedBox(width: compact ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        event['title'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: compact ? 14 : 15,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                    ),
                    if (type.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(child: _elevatedPill(compact, type, color)),
                    ],
                  ],
                ),
                const SizedBox(height: 7),
                _metaRow(
                  Icons.calendar_month_rounded,
                  [
                    event['date'] ?? '',
                    if ((event['time'] ?? '').isNotEmpty) event['time']!,
                  ].join('  •  '),
                  color,
                ),
                if ((event['location'] ?? '').isNotEmpty) ...[
                  const SizedBox(height: 4),
                  _metaRow(
                    Icons.location_on_rounded,
                    event['location']!,
                    AppColors.timetable,
                  ),
                ],
                const SizedBox(height: 8),
                _elevatedPill(
                  compact,
                  className.isEmpty ? 'Whole School' : className,
                  AppColors.primary,
                  icon: Icons.groups_rounded,
                ),
              ],
            ),
          ),
          _cardActions(
            onEdit: () => _showEventForm(context, controller, existing: event),
            onDelete: () => _confirmDelete(
              'Delete Event',
              event['title'] ?? '',
              () => controller.deleteEvent(event),
            ),
          ),
        ],
      ),
    );
  }

  Widget _examCard(
    BuildContext context,
    AdminController controller,
    Map<String, String> exam,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final subject = exam['subject'] ?? '';
    final color = SubjectColors.of(subject);
    final type = exam['type'] ?? '';
    return SoftCard(
      tint: color,
      padding: EdgeInsets.fromLTRB(
        compact ? 12 : 14,
        compact ? 10 : 13,
        10,
        compact ? 10 : 13,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _gradientIconTile(compact, SubjectColors.iconOf(subject), color),
          SizedBox(width: compact ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        subject,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: compact ? 14 : 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (type.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: _elevatedPill(
                          compact,
                          type,
                          AppColors.datesheet,
                          icon: type == 'Practical'
                              ? Icons.science_rounded
                              : Icons.edit_note_rounded,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 7),
                _metaRow(
                  Icons.calendar_month_rounded,
                  [
                    exam['date'] ?? '',
                    if ((exam['day'] ?? '').isNotEmpty) exam['day']!,
                    if ((exam['time'] ?? '').isNotEmpty) exam['time']!,
                  ].join('  •  '),
                  color,
                ),
                const SizedBox(height: 4),
                _metaRow(
                  Icons.meeting_room_rounded,
                  [
                    if ((exam['class'] ?? '').isNotEmpty) exam['class']!,
                    if ((exam['room'] ?? '').isNotEmpty) exam['room']!,
                  ].join('  •  '),
                  AppColors.calendar,
                ),
                const SizedBox(height: 8),
                SubjectPill(subject: subject),
              ],
            ),
          ),
          _cardActions(
            onEdit: () => _showExamForm(context, controller, existing: exam),
            onDelete: () => _confirmDelete(
              'Delete Exam',
              exam['subject'] ?? '',
              () => controller.deleteExam(exam),
            ),
          ),
        ],
      ),
    );
  }

  Color _eventTypeColor(String type) {
    switch (type) {
      case 'Holiday':
        return AppColors.fees;
      case 'Exam':
        return AppColors.datesheet;
      case 'Meeting':
        return AppColors.calendar;
      default:
        return AppColors.timetable;
    }
  }

  IconData _eventTypeIcon(String type) {
    switch (type) {
      case 'Holiday':
        return Icons.celebration_rounded;
      case 'Exam':
        return Icons.description_rounded;
      case 'Meeting':
        return Icons.groups_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  Widget _gradientIconTile(bool compact, IconData icon, Color color) {
    return Container(
      height: compact ? 40 : 46,
      width: compact ? 40 : 46,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [bandShade(color), bandShade(color).withOpacity(0.68)],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(compact ? 0.22 : 0.34),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.white, size: compact ? 19 : 22),
    );
  }

  Widget _metaRow(IconData icon, String text, Color color) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _elevatedPill(
    bool compact,
    String label,
    Color color, {
    IconData? icon,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.16), color.withOpacity(0.08)],
        ),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: color.withOpacity(0.24)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(compact ? 0.09 : 0.14),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ] else ...[
            Container(
              height: 6,
              width: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardActions({
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    Widget tile(IconData icon, Color color, VoidCallback onTap) {
      return PressScale(
        onTap: onTap,
        child: Container(
          height: 34,
          width: 34,
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: color.withOpacity(0.16)),
          ),
          child: Icon(icon, color: color, size: 17),
        ),
      );
    }

    return Column(
      children: [
        tile(Icons.edit_rounded, AppColors.primary, onEdit),
        const SizedBox(height: 7),
        tile(Icons.delete_rounded, AppColors.notification, onDelete),
      ],
    );
  }

  void _confirmDelete(String title, String name, VoidCallback onDelete) {
    Get.defaultDialog(
      backgroundColor: AppColors.surfaceRaised,
      title: title,
      middleText: 'Are you sure you want to delete $name?',
      textCancel: 'Cancel',
      textConfirm: 'Delete',
      confirmTextColor: Colors.white,
      buttonColor: bandShade(AppColors.notification),
      onConfirm: () {
        onDelete();
        Get.back();
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Forms
  // ---------------------------------------------------------------------------
  static String _fmtDate(String raw) {
    final d = DateTime.tryParse(raw);
    return d == null ? raw : DateFormat('dd MMM yyyy').format(d);
  }

  static String _fmtTime(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2) return raw;
    final dt = DateTime(
      2000,
      1,
      1,
      int.tryParse(parts[0]) ?? 0,
      int.tryParse(parts[1]) ?? 0,
    );
    return DateFormat('hh:mm a').format(dt);
  }

  static String _timeRaw(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

  Widget _dateField(
    BuildContext context,
    String label,
    String raw,
    void Function(String) onPicked,
    StateSetter setDialogState,
  ) {
    return TextField(
      readOnly: true,
      controller: TextEditingController(text: raw.isEmpty ? '' : _fmtDate(raw)),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_month_rounded),
      ),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.tryParse(raw) ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          setDialogState(
            () => onPicked(DateFormat('yyyy-MM-dd').format(picked)),
          );
        }
      },
    );
  }

  Widget _timeField(
    BuildContext context,
    String label,
    String raw,
    void Function(String) onPicked,
    StateSetter setDialogState,
  ) {
    return TextField(
      readOnly: true,
      controller: TextEditingController(text: raw.isEmpty ? '' : _fmtTime(raw)),
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.access_time_rounded),
      ),
      onTap: () async {
        final parts = raw.split(':');
        final initial = parts.length >= 2
            ? TimeOfDay(
                hour: int.tryParse(parts[0]) ?? 9,
                minute: int.tryParse(parts[1]) ?? 0,
              )
            : const TimeOfDay(hour: 9, minute: 0);
        final picked = await showTimePicker(
          context: context,
          initialTime: initial,
        );
        if (picked != null) {
          setDialogState(() => onPicked(_timeRaw(picked)));
        }
      },
    );
  }

  void _showEventForm(
    BuildContext context,
    AdminController controller, {
    Map<String, String>? existing,
  }) {
    final titleCtrl = TextEditingController(text: existing?['title'] ?? '');
    final locationCtrl = TextEditingController(
      text: existing?['location'] ?? '',
    );
    String dateRaw =
        existing?['dateRaw'] ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
    String startRaw = existing?['startRaw'] ?? '';
    String endRaw = existing?['endRaw'] ?? '';
    String type = existing?['type'] ?? 'Meeting';
    if (!['Meeting', 'Holiday', 'Exam', 'Other'].contains(type)) {
      type = 'Other';
    }
    String className = existing?['className'] ?? '';
    if (className.isNotEmpty && !controller.classes.contains(className)) {
      className = '';
    }

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        title: Text(existing == null ? 'Add Event' : 'Edit Event'),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  _dateField(
                    dialogContext,
                    'Date',
                    dateRaw,
                    (v) => dateRaw = v,
                    setDialogState,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _timeField(
                          dialogContext,
                          'Start (optional)',
                          startRaw,
                          (v) => startRaw = v,
                          setDialogState,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _timeField(
                          dialogContext,
                          'End (optional)',
                          endRaw,
                          (v) => endRaw = v,
                          setDialogState,
                        ),
                      ),
                    ],
                  ),
                  TextField(
                    controller: locationCtrl,
                    decoration: const InputDecoration(labelText: 'Location'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceRaised,
                    value: type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                        value: 'Meeting',
                        child: Text('Meeting'),
                      ),
                      DropdownMenuItem(
                        value: 'Holiday',
                        child: Text('Holiday'),
                      ),
                      DropdownMenuItem(value: 'Exam', child: Text('Exam')),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    onChanged: (value) {
                      if (value != null) setDialogState(() => type = value);
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceRaised,
                    value: className,
                    decoration: const InputDecoration(
                      labelText: 'Class (empty = whole school)',
                    ),
                    items: [
                      const DropdownMenuItem<String>(
                        value: '',
                        child: Text('Whole School'),
                      ),
                      ...controller.classes.map(
                        (c) => DropdownMenuItem<String>(
                          value: c,
                          child: Text(c, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() => className = value ?? '');
                    },
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bandShade(AppColors.primary),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (titleCtrl.text.trim().isEmpty) {
                Get.snackbar(
                  'Required',
                  'Please enter the event title',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              final data = <String, String>{
                'title': titleCtrl.text.trim(),
                'dateRaw': dateRaw,
                'startRaw': startRaw,
                'endRaw': endRaw,
                'location': locationCtrl.text.trim(),
                'type': type,
                'className': className,
              };
              final saved = existing == null
                  ? await controller.addEvent(data)
                  : await controller.updateEvent(existing, data);
              if (saved) Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showExamForm(
    BuildContext context,
    AdminController controller, {
    Map<String, String>? existing,
  }) {
    final subjectCtrl = TextEditingController(text: existing?['subject'] ?? '');
    final roomCtrl = TextEditingController(text: existing?['room'] ?? '');
    String dateRaw =
        existing?['dateRaw'] ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
    String startRaw = existing?['startRaw'] ?? '09:00:00';
    String endRaw = existing?['endRaw'] ?? '11:00:00';
    String type = existing?['type'] ?? 'Written';
    if (!['Written', 'Practical'].contains(type)) type = 'Written';
    String className =
        existing?['className'] ??
        (controller.classes.isNotEmpty ? controller.classes.first : '');
    if (!controller.classes.contains(className) &&
        controller.classes.isNotEmpty) {
      className = controller.classes.first;
    }

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        title: Text(existing == null ? 'Add Exam' : 'Edit Exam'),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: subjectCtrl,
                    decoration: const InputDecoration(labelText: 'Subject'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceRaised,
                    value: className.isEmpty ? null : className,
                    decoration: const InputDecoration(labelText: 'Class'),
                    items: controller.classes
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c,
                            child: Text(c, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => className = value);
                      }
                    },
                  ),
                  _dateField(
                    dialogContext,
                    'Exam Date',
                    dateRaw,
                    (v) => dateRaw = v,
                    setDialogState,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _timeField(
                          dialogContext,
                          'Start Time',
                          startRaw,
                          (v) => startRaw = v,
                          setDialogState,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _timeField(
                          dialogContext,
                          'End Time',
                          endRaw,
                          (v) => endRaw = v,
                          setDialogState,
                        ),
                      ),
                    ],
                  ),
                  TextField(
                    controller: roomCtrl,
                    decoration: const InputDecoration(labelText: 'Room'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceRaised,
                    value: type,
                    decoration: const InputDecoration(labelText: 'Type'),
                    items: const [
                      DropdownMenuItem(
                        value: 'Written',
                        child: Text('Written'),
                      ),
                      DropdownMenuItem(
                        value: 'Practical',
                        child: Text('Practical'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) setDialogState(() => type = value);
                    },
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: bandShade(AppColors.primary),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              if (subjectCtrl.text.trim().isEmpty || className.isEmpty) {
                Get.snackbar(
                  'Required',
                  'Please enter subject and class',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              final data = <String, String>{
                'subject': subjectCtrl.text.trim(),
                'className': className,
                'dateRaw': dateRaw,
                'startRaw': startRaw,
                'endRaw': endRaw,
                'room': roomCtrl.text.trim(),
                'type': type,
              };
              final saved = existing == null
                  ? await controller.addExam(data)
                  : await controller.updateExam(existing, data);
              if (saved) Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

/// KPI metric tile: tinted gradient icon, count-up value and an
/// animated share bar — the Dribbble dashboard stat-card look.
class _KpiTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final double percent;
  final Color color;
  final int delay;

  const _KpiTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.percent,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return FadeSlideIn(
      delay: Duration(milliseconds: 90 + delay * 90),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          compact ? 10 : 13,
          compact ? 10 : 13,
          compact ? 10 : 13,
          compact ? 10 : 12,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.white, cardTint(color, 0.07)],
          ),
          borderRadius: BorderRadius.circular(compact ? 16 : 20),
          border: Border.all(color: color.withOpacity(0.16)),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(compact ? 0.08 : 0.12),
              blurRadius: compact ? 10 : 16,
              offset: Offset(0, compact ? 4 : 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: compact ? 30 : 34,
                  width: compact ? 30 : 34,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        bandShade(color),
                        bandShade(color).withOpacity(0.68),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(compact ? 0.21 : 0.32),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 17),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            CountUpText(
              value: value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: compact ? 20 : 24,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                height: 1,
              ),
            ),
            const SizedBox(height: 9),
            AnimatedPercentBar(percent: percent, color: color, height: 6),
          ],
        ),
      ),
    );
  }
}
