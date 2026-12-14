import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;

import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/overview_data.dart';
import 'package:phintech/widgets/people_list.dart';
import 'package:phintech/widgets/reports_data.dart' show moneyRs;
import 'package:phintech/widgets/web_layout.dart';

import '../attendance/admin_attendance_screen.dart';
import '../fees/manage_fees_screen.dart';
import '../reports/reports_screen.dart';
import '../students/manage_students_screen.dart';
import '../teachers/manage_teachers_screen.dart';
import '../timetable/admin_timetable_screen.dart';
import 'school_overview_screen.dart';

/// Admin Overview — the whole school on one screen: KPI tiles,
/// today's attendance, fees this month, attendance/fees charts,
/// upcoming events & exams, class strength, recent admissions
/// and quick actions. All real Supabase data via
/// [OverviewDataService] (parallel queries, in-memory cache,
/// pull-to-refresh); deep teal palette, dark-mode aware.
class AdminOverviewScreen extends StatefulWidget {
  /// Injected snapshot (tests); normally the service cache is
  /// painted first and fresh data loads behind it.
  final OverviewData? initialData;

  /// Injected loader (tests); defaults to the live service.
  final Future<OverviewData> Function()? loader;

  const AdminOverviewScreen({super.key, this.initialData, this.loader});

  @override
  State<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  OverviewData? _data;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _data = widget.initialData ?? OverviewDataService.cached;
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await (widget.loader ?? OverviewDataService.load)();
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
        _failed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = _data == null;
      });
    }
  }

  Future<void> _refresh() async {
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final wide = MediaQuery.sizeOf(context).width >= kWebBreakpoint;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _refresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              wide ? 28 : (compact ? 14 : 16),
              wide ? 22 : (compact ? 11 : 14),
              wide ? 28 : (compact ? 14 : 16),
              28,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ModernInnerHeader(
                      title: 'Overview',
                      subtitle:
                          'Whole school at a glance • '
                          '${DateFormat('EEE, d MMM yyyy').format(DateTime.now())}',
                      icon: Icons.dashboard_rounded,
                      gradientColors: [
                        AppColors.primary,
                        const Color(0xFF155E75),
                      ],
                      onBack: () => Get.back(),
                    ),
                    SizedBox(height: compact ? 12 : 16),
                    if (_data == null && _loading)
                      const _OverviewSkeleton()
                    else if (_data == null && _failed)
                      _errorState()
                    else
                      _content(_data!, compact),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _errorState() {
    return SectionCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassEmptyState(
            icon: Icons.cloud_off_rounded,
            title: 'Overview could not be loaded',
            subtitle: 'Please check your internet connection and try again.',
            color: AppColors.primary,
          ),
          const SizedBox(height: 6),
          FilledButton.icon(
            onPressed: () {
              setState(() {
                _loading = true;
                _failed = false;
              });
              _load();
            },
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _content(OverviewData data, bool compact) {
    final gap = compact ? 11.0 : 14.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final twoCol = constraints.maxWidth >= 900;
        final left = <Widget>[
          _todayCard(data, compact),
          SizedBox(height: gap),
          _attendanceChartCard(data, compact),
          SizedBox(height: gap),
          _classStrengthCard(data, compact),
        ];
        final right = <Widget>[
          _feesCard(data, compact),
          SizedBox(height: gap),
          _feesChartCard(data, compact),
          SizedBox(height: gap),
          _upcomingCard(data, compact),
          SizedBox(height: gap),
          _recentCard(data, compact),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeSlideIn(child: _kpiRow(data, compact)),
            SizedBox(height: gap),
            FadeSlideIn(
              delay: const Duration(milliseconds: 70),
              child: _quickActions(compact),
            ),
            SizedBox(height: gap),
            if (twoCol)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: left,
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: right,
                    ),
                  ),
                ],
              )
            else ...[
              _todayCard(data, compact),
              SizedBox(height: gap),
              _feesCard(data, compact),
              SizedBox(height: gap),
              _attendanceChartCard(data, compact),
              SizedBox(height: gap),
              _upcomingCard(data, compact),
              SizedBox(height: gap),
              _feesChartCard(data, compact),
              SizedBox(height: gap),
              _classStrengthCard(data, compact),
              SizedBox(height: gap),
              _recentCard(data, compact),
            ],
          ],
        );
      },
    );
  }

  // ----------------------------------------------------------------
  // KPI row + quick actions
  // ----------------------------------------------------------------

  Widget _kpiRow(OverviewData data, bool compact) {
    final tiles = <Widget>[
      _KpiTile(
        icon: Icons.school_rounded,
        label: 'Students',
        value: data.totalStudents,
        detail: 'Admitted in school',
        color: AppColors.homework,
        onTap: () => Get.to(() => const ManageStudentsScreen()),
      ),
      _KpiTile(
        icon: Icons.person_rounded,
        label: 'Teachers',
        value: data.totalTeachers,
        detail: 'On staff',
        color: AppColors.classes,
        onTap: () => Get.to(() => const ManageTeachersScreen()),
      ),
      _KpiTile(
        icon: Icons.meeting_room_rounded,
        label: 'Classes',
        value: data.totalClasses,
        detail: 'Nursery to Class 10',
        color: AppColors.calendar,
        onTap: () => Get.to(() => const AdminTimetableScreen()),
      ),
      _KpiTile(
        icon: Icons.fact_check_rounded,
        label: 'Attendance Today',
        value: data.today.percent.round(),
        suffix: '%',
        detail: data.today.isMarked
            ? '${data.today.present} present of '
                  '${data.today.totalStudents}'
            : 'Not marked yet',
        color: AppColors.attendance,
        onTap: () => Get.to(() => const AdminAttendanceScreen()),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640 ? 4 : 2;
        final gap = compact ? 10.0 : 12.0;
        final rows = <Widget>[];
        for (var i = 0; i < tiles.length; i += columns) {
          final slice = tiles.sublist(i, math.min(i + columns, tiles.length));
          if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < slice.length; j++) ...[
                    if (j > 0) SizedBox(width: gap),
                    Expanded(child: slice[j]),
                  ],
                  for (var j = slice.length; j < columns; j++) ...[
                    SizedBox(width: gap),
                    const Expanded(child: SizedBox.shrink()),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }

  Widget _quickActions(bool compact) {
    final actions = <(IconData, String, Color, VoidCallback)>[
      (
        Icons.person_rounded,
        'Teachers',
        AppColors.classes,
        () => Get.to(() => const ManageTeachersScreen()),
      ),
      (
        Icons.person_add_rounded,
        'Admissions',
        AppColors.datesheet,
        () => Get.to(() => const ManageStudentsScreen()),
      ),
      (
        Icons.payments_rounded,
        'Fees',
        AppColors.fees,
        () => Get.to(() => const ManageFeesScreen()),
      ),
      (
        Icons.fact_check_rounded,
        'Attendance',
        AppColors.attendance,
        () => Get.to(() => const AdminAttendanceScreen()),
      ),
      (
        Icons.assessment_rounded,
        'Reports',
        AppColors.reports,
        () => Get.to(() => const ReportsScreen()),
      ),
      (
        Icons.schedule_rounded,
        'Timetable',
        AppColors.timetable,
        () => Get.to(() => const AdminTimetableScreen()),
      ),
    ];
    return SizedBox(
      height: compact ? 82 : 94,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: actions.length,
        separatorBuilder: (_, _) => SizedBox(width: compact ? 9 : 11),
        itemBuilder: (context, i) {
          final (icon, label, color, onTap) = actions[i];
          return PressScale(
            onTap: onTap,
            child: Container(
              width: compact ? 82 : 96,
              padding: EdgeInsets.symmetric(
                horizontal: 6,
                vertical: compact ? 9 : 11,
              ),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(compact ? 17 : 20),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(compact ? 0.06 : 0.08),
                    blurRadius: compact ? 10 : 14,
                    offset: Offset(0, compact ? 3 : 5),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: compact ? 36 : 40,
                    height: compact ? 36 : 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: bandGradient([
                          color,
                          Color.lerp(color, const Color(0xFF155E75), 0.35)!,
                        ]),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: Colors.white, size: 19),
                  ),
                  SizedBox(height: compact ? 5 : 7),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 11.5 : 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ----------------------------------------------------------------
  // Cards
  // ----------------------------------------------------------------

  Widget _cardHeader({
    required String title,
    required Color color,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      children: [
        Expanded(
          child: SectionTitle(text: title, color: color),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: color,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, size: 16),
              ],
            ),
          ),
      ],
    );
  }

  Widget _todayCard(OverviewData data, bool compact) {
    final today = data.today;
    return FadeSlideIn(
      delay: const Duration(milliseconds: 120),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cardHeader(
              title: "Today's Attendance",
              color: AppColors.attendance,
              actionLabel: 'Open',
              onAction: () => Get.to(() => const AdminAttendanceScreen()),
            ),
            SizedBox(height: compact ? 10 : 14),
            if (today.totalStudents == 0)
              GlassEmptyState(
                icon: Icons.school_rounded,
                title: 'No students admitted yet',
                subtitle: 'Admit students to see attendance here.',
                color: AppColors.attendance,
              )
            else ...[
              Row(
                children: [
                  PercentRing(
                    percent: today.percent,
                    size: compact ? 104 : 124,
                    color: AppColors.attendance,
                    caption: 'present',
                  ),
                  SizedBox(width: compact ? 14 : 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _legendRow(
                          'Present',
                          today.present,
                          AppColors.fees,
                          Icons.check_circle_rounded,
                        ),
                        const SizedBox(height: 7),
                        _legendRow(
                          'Absent',
                          today.absent,
                          AppColors.notification,
                          Icons.cancel_rounded,
                        ),
                        const SizedBox(height: 7),
                        _legendRow(
                          'Leave',
                          today.leave,
                          AppColors.leave,
                          Icons.schedule_rounded,
                        ),
                        SizedBox(height: compact ? 10 : 12),
                        Text(
                          today.isMarked
                              ? '${today.markedClasses} of '
                                    '${today.activeClasses} classes marked'
                              : 'No class has marked attendance yet',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 5),
                        AnimatedPercentBar(
                          percent: today.markedProgress * 100,
                          color: AppColors.attendance,
                          height: 8,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (today.bestClass != null || today.attentionClass != null) ...[
                SizedBox(height: compact ? 12 : 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _insightMini(
                        icon: Icons.emoji_events_rounded,
                        label: 'BEST CLASS',
                        value: today.bestClass?.classInfo.name ?? '—',
                        detail: today.bestClass == null
                            ? 'Nothing marked yet'
                            : '${today.bestClass!.presentPercent.round()}% '
                                  'present',
                        color: AppColors.fees,
                      ),
                    ),
                    SizedBox(width: compact ? 9 : 12),
                    Expanded(
                      child: _insightMini(
                        icon: Icons.priority_high_rounded,
                        label: 'NEEDS ATTENTION',
                        value:
                            today.attentionClass?.classInfo.name ?? 'All good',
                        detail: today.attentionClass == null
                            ? 'Every class is healthy'
                            : today.attentionClass!.isMarked
                            ? '${today.attentionClass!.presentPercent.round()}% '
                                  'present'
                            : 'Not marked yet',
                        color: AppColors.datesheet,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _legendRow(String label, int count, Color color, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        CountUpText(
          value: count,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _insightMini({
    required IconData icon,
    required String label,
    required String value,
    required String detail,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: cardTint(color, 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _feesCard(OverviewData data, bool compact) {
    final fees = data.feesThisMonth;
    return FadeSlideIn(
      delay: const Duration(milliseconds: 160),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cardHeader(
              title: 'Fees • ${fees.month}',
              color: AppColors.fees,
              actionLabel: 'Open',
              onAction: () => Get.to(() => const ManageFeesScreen()),
            ),
            SizedBox(height: compact ? 10 : 14),
            if (fees.isEmpty)
              GlassEmptyState(
                icon: Icons.payments_rounded,
                title: 'No bills generated this month',
                subtitle: 'Generate fee bills from the Fees screen.',
                color: AppColors.fees,
              )
            else ...[
              Row(
                children: [
                  _Donut(
                    fraction: fees.collectionPercent / 100,
                    size: compact ? 104 : 124,
                    color: AppColors.fees,
                    centerText: '${fees.collectionPercent.round()}%',
                    caption: 'collected',
                  ),
                  SizedBox(width: compact ? 14 : 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _moneyRow('Billed', fees.billed, AppColors.calendar),
                        const SizedBox(height: 7),
                        _moneyRow('Collected', fees.collected, AppColors.fees),
                        const SizedBox(height: 7),
                        _moneyRow(
                          'Outstanding',
                          fees.outstanding,
                          AppColors.datesheet,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: compact ? 12 : 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _pill(
                    Icons.check_circle_rounded,
                    '${fees.paidCount} paid',
                    AppColors.fees,
                  ),
                  _pill(
                    Icons.hourglass_bottom_rounded,
                    '${fees.defaulters} defaulters',
                    AppColors.datesheet,
                  ),
                  if (fees.overdueCount > 0)
                    _pill(
                      Icons.warning_amber_rounded,
                      '${fees.overdueCount} overdue',
                      AppColors.notification,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _moneyRow(String label, int amount, Color color) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              moneyRs(amount),
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pill(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: cardTint(color, 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 5),
          Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _attendanceChartCard(OverviewData data, bool compact) {
    final days = data.attendanceWeek;
    return FadeSlideIn(
      delay: const Duration(milliseconds: 200),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cardHeader(
              title: 'Attendance • Last School Days',
              color: AppColors.attendance,
              actionLabel: 'Reports',
              onAction: () => Get.to(() => const ReportsScreen()),
            ),
            SizedBox(height: compact ? 10 : 14),
            if (days.isEmpty)
              GlassEmptyState(
                icon: Icons.bar_chart_rounded,
                title: 'No attendance marked yet',
                subtitle: 'Daily attendance will chart here.',
                color: AppColors.attendance,
              )
            else
              _AttendanceBars(days: days, compact: compact),
          ],
        ),
      ),
    );
  }

  Widget _feesChartCard(OverviewData data, bool compact) {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 240),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cardHeader(
              title: 'Fees • Last 6 Months',
              color: AppColors.fees,
              actionLabel: 'Reports',
              onAction: () => Get.to(() => const ReportsScreen()),
            ),
            SizedBox(height: compact ? 10 : 14),
            if (!data.feesChartHasData)
              GlassEmptyState(
                icon: Icons.payments_rounded,
                title: 'No fee bills yet',
                subtitle: 'Monthly collection will chart here.',
                color: AppColors.fees,
              )
            else ...[
              _FeesBars(months: data.feesMonths, compact: compact),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _chartLegend('Collected', AppColors.fees),
                  _chartLegend('Billed', AppColors.calendar),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _chartLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _upcomingCard(OverviewData data, bool compact) {
    final now = DateTime.now();
    return FadeSlideIn(
      delay: const Duration(milliseconds: 280),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cardHeader(
              title: 'Upcoming Events & Exams',
              color: AppColors.calendar,
              actionLabel: 'Open',
              onAction: () => Get.to(() => const SchoolOverviewScreen()),
            ),
            SizedBox(height: compact ? 10 : 12),
            if (data.upcoming.isEmpty)
              GlassEmptyState(
                icon: Icons.event_note_rounded,
                title: 'Nothing scheduled',
                subtitle: 'Upcoming events and exams will show here.',
                color: AppColors.calendar,
              )
            else
              for (var i = 0; i < data.upcoming.length; i++) ...[
                if (i > 0) SizedBox(height: compact ? 8 : 10),
                _upcomingTile(data.upcoming[i], now, compact),
              ],
          ],
        ),
      ),
    );
  }

  Widget _upcomingTile(UpcomingItem item, DateTime now, bool compact) {
    final color = item.isExam ? AppColors.datesheet : AppColors.calendar;
    return PressScale(
      onTap: () => Get.to(() => const SchoolOverviewScreen()),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 9 : 11,
        ),
        decoration: BoxDecoration(
          color: cardTint(color, 0.05),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 46 : 52,
              padding: const EdgeInsets.symmetric(vertical: 7),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: bandGradient([
                    color,
                    Color.lerp(color, const Color(0xFF155E75), 0.4)!,
                  ]),
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${item.date.day}',
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      height: 1.05,
                    ),
                  ),
                  Text(
                    DateFormat('MMM').format(item.date).toUpperCase(),
                    maxLines: 1,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: compact ? 10 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 13.5 : 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.subtitle} • ${item.timeLabel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _pill(
              item.isExam ? Icons.assignment_rounded : Icons.event_rounded,
              item.countdownLabel(now),
              color,
            ),
          ],
        ),
      ),
    );
  }

  Widget _classStrengthCard(OverviewData data, bool compact) {
    final rows = data.classStrength;
    final maxStudents = rows.fold<int>(0, (m, r) => math.max(m, r.students));
    return FadeSlideIn(
      delay: const Duration(milliseconds: 320),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cardHeader(
              title: 'Class Strength',
              color: AppColors.classes,
              actionLabel: 'Admissions',
              onAction: () => Get.to(() => const ManageStudentsScreen()),
            ),
            SizedBox(height: compact ? 10 : 12),
            if (rows.isEmpty || maxStudents == 0)
              GlassEmptyState(
                icon: Icons.groups_rounded,
                title: 'No students admitted yet',
                subtitle: 'Class strength will show here.',
                color: AppColors.classes,
              )
            else
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                Row(
                  children: [
                    SizedBox(
                      width: compact ? 74 : 88,
                      child: Text(
                        rows[i].className,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AnimatedPercentBar(
                        percent: rows[i].students / maxStudents * 100,
                        color: AppColors.calendar,
                        height: 9,
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${rows[i].students}',
                        maxLines: 1,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
          ],
        ),
      ),
    );
  }

  Widget _recentCard(OverviewData data, bool compact) {
    return FadeSlideIn(
      delay: const Duration(milliseconds: 360),
      child: SectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _cardHeader(
              title: 'Recent Admissions',
              color: AppColors.homework,
              actionLabel: 'Open',
              onAction: () => Get.to(() => const ManageStudentsScreen()),
            ),
            SizedBox(height: compact ? 10 : 12),
            if (data.recentAdmissions.isEmpty)
              GlassEmptyState(
                icon: Icons.person_add_rounded,
                title: 'No admissions yet',
                subtitle: 'Newly admitted students will show here.',
                color: AppColors.homework,
              )
            else
              for (var i = 0; i < data.recentAdmissions.length; i++) ...[
                if (i > 0) SizedBox(height: compact ? 8 : 10),
                PersonTile(
                  name: data.recentAdmissions[i].name.isEmpty
                      ? 'Student'
                      : data.recentAdmissions[i].name,
                  meta: [
                    if (data.recentAdmissions[i].className.isNotEmpty)
                      data.recentAdmissions[i].className,
                    if (data.recentAdmissions[i].roll.isNotEmpty)
                      'Roll ${data.recentAdmissions[i].roll}',
                    if (data.recentAdmissions[i].admissionDate != null)
                      DateFormat(
                        'd MMM yyyy',
                      ).format(data.recentAdmissions[i].admissionDate!),
                  ].join(' • '),
                  avatarUrl: data.recentAdmissions[i].avatarUrl,
                  color: AppColors.homework,
                  pillLabel: data.recentAdmissions[i].className.isEmpty
                      ? null
                      : data.recentAdmissions[i].className,
                  onTap: () => Get.to(() => const ManageStudentsScreen()),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// KPI tile
// ------------------------------------------------------------------

class _KpiTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final String suffix;
  final String detail;
  final Color color;
  final VoidCallback onTap;

  const _KpiTile({
    required this.icon,
    required this.label,
    required this.value,
    this.suffix = '',
    required this.detail,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return PressScale(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(compact ? 12 : 15),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.white, cardTint(color, 0.05)],
          ),
          borderRadius: BorderRadius.circular(compact ? 18 : 22),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(compact ? 0.06 : 0.08),
              blurRadius: compact ? 10 : 16,
              offset: Offset(0, compact ? 3 : 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Container(
                  width: compact ? 34 : 38,
                  height: compact ? 34 : 38,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: bandGradient([
                        color,
                        Color.lerp(color, const Color(0xFF155E75), 0.35)!,
                      ]),
                    ),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: compact ? 11.5 : 12.5,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 8 : 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: CountUpText(
                    value: value,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 24 : 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                if (suffix.isNotEmpty)
                  Text(
                    suffix,
                    style: TextStyle(
                      color: color,
                      fontSize: compact ? 16 : 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// Charts (custom painters, animated)
// ------------------------------------------------------------------

class _Donut extends StatelessWidget {
  final double fraction; // 0..1
  final double size;
  final Color color;
  final String centerText;
  final String caption;

  const _Donut({
    required this.fraction,
    required this.size,
    required this.color,
    required this.centerText,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: fraction.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size(size, size),
              painter: _DonutPainter(
                fraction: value,
                color: color,
                track: AppColors.border,
              ),
            ),
            SizedBox(
              width: size * 0.78,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerText,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: size * 0.23,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      caption,
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double fraction;
  final Color color;
  final Color track;

  const _DonutPainter({
    required this.fraction,
    required this.color,
    required this.track,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.13;
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final trackPaint = Paint()
      ..color = track.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);
    if (fraction <= 0) return;
    final paint = Paint()
      ..shader = SweepGradient(
        colors: [color, Color.lerp(color, AppColors.primary, 0.45)!],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * fraction, false, paint);
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.fraction != fraction || old.color != color || old.track != track;
}

class _AttendanceBars extends StatelessWidget {
  final List<DayAttendance> days;
  final bool compact;

  const _AttendanceBars({required this.days, required this.compact});

  @override
  Widget build(BuildContext context) {
    final height = compact ? 148.0 : 168.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 950),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => SizedBox(
        height: height,
        child: CustomPaint(
          size: Size.infinite,
          painter: _AttendanceBarsPainter(
            days: days,
            progress: t,
            barColor: AppColors.attendance,
            barTop: AppColors.primary,
            gridColor: AppColors.border,
            labelColor: AppColors.textSecondary,
            valueColor: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _AttendanceBarsPainter extends CustomPainter {
  final List<DayAttendance> days;
  final double progress;
  final Color barColor;
  final Color barTop;
  final Color gridColor;
  final Color labelColor;
  final Color valueColor;

  const _AttendanceBarsPainter({
    required this.days,
    required this.progress,
    required this.barColor,
    required this.barTop,
    required this.gridColor,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty) return;
    const topPad = 22.0;
    const bottomPad = 34.0;
    final chartH = size.height - topPad - bottomPad;
    final slot = size.width / days.length;
    final barW = math.min(slot * 0.52, 44.0);

    // Grid lines at 0 / 50 / 100%.
    final gridPaint = Paint()
      ..color = gridColor.withOpacity(0.7)
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      final y = topPad + chartH * (1 - f);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    for (var i = 0; i < days.length; i++) {
      final day = days[i];
      final cx = slot * i + slot / 2;
      final frac = (day.percent / 100).clamp(0.0, 1.0) * progress;
      final barH = math.max(chartH * frac, frac > 0 ? 4.0 : 0.0);
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - barW / 2, topPad + chartH - barH, barW, barH),
        topLeft: const Radius.circular(7),
        topRight: const Radius.circular(7),
      );
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [barColor, barTop],
        ).createShader(rect.outerRect);
      canvas.drawRRect(rect, paint);

      _text(
        canvas,
        '${day.percent.round()}%',
        Offset(cx, topPad + chartH - barH - 18),
        TextStyle(color: valueColor, fontSize: 11, fontWeight: FontWeight.w800),
      );
      _text(
        canvas,
        day.dayLabel,
        Offset(cx, topPad + chartH + 5),
        TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.w700),
      );
      _text(
        canvas,
        day.dateLabel,
        Offset(cx, topPad + chartH + 19),
        TextStyle(
          color: labelColor,
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
        ),
      );
    }
  }

  void _text(Canvas canvas, String text, Offset center, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    painter.paint(canvas, Offset(center.dx - painter.width / 2, center.dy));
  }

  @override
  bool shouldRepaint(_AttendanceBarsPainter old) =>
      old.days != days ||
      old.progress != progress ||
      old.barColor != barColor ||
      old.labelColor != labelColor;
}

class _FeesBars extends StatelessWidget {
  final List<MonthFees> months;
  final bool compact;

  const _FeesBars({required this.months, required this.compact});

  @override
  Widget build(BuildContext context) {
    final height = compact ? 148.0 : 168.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 950),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => SizedBox(
        height: height,
        child: CustomPaint(
          size: Size.infinite,
          painter: _FeesBarsPainter(
            months: months,
            progress: t,
            billedColor: AppColors.calendar,
            collectedColor: AppColors.fees,
            gridColor: AppColors.border,
            labelColor: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _FeesBarsPainter extends CustomPainter {
  final List<MonthFees> months;
  final double progress;
  final Color billedColor;
  final Color collectedColor;
  final Color gridColor;
  final Color labelColor;

  const _FeesBarsPainter({
    required this.months,
    required this.progress,
    required this.billedColor,
    required this.collectedColor,
    required this.gridColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (months.isEmpty) return;
    const topPad = 10.0;
    const bottomPad = 24.0;
    final chartH = size.height - topPad - bottomPad;
    final slot = size.width / months.length;
    final barW = math.min(slot * 0.26, 24.0);
    final maxBilled = months.fold<int>(0, (m, x) => math.max(m, x.billed));
    if (maxBilled == 0) return;

    final gridPaint = Paint()
      ..color = gridColor.withOpacity(0.7)
      ..strokeWidth = 1;
    for (final f in [0.0, 0.5, 1.0]) {
      final y = topPad + chartH * (1 - f);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    void bar(double cx, int amount, Color color) {
      final frac = amount / maxBilled * progress;
      final barH = math.max(chartH * frac, frac > 0 ? 4.0 : 0.0);
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - barW / 2, topPad + chartH - barH, barW, barH),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            color,
            Color.lerp(color, Colors.white, AppColors.dark ? 0.10 : 0.25)!,
          ],
        ).createShader(rect.outerRect);
      canvas.drawRRect(rect, paint);
    }

    for (var i = 0; i < months.length; i++) {
      final month = months[i];
      final cx = slot * i + slot / 2;
      bar(cx - barW * 0.62, month.billed, billedColor);
      bar(cx + barW * 0.62, month.collected, collectedColor);
      final painter = TextPainter(
        text: TextSpan(
          text: month.shortLabel,
          style: TextStyle(
            color: labelColor,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      painter.paint(
        canvas,
        Offset(cx - painter.width / 2, topPad + chartH + 6),
      );
    }
  }

  @override
  bool shouldRepaint(_FeesBarsPainter old) =>
      old.months != months ||
      old.progress != progress ||
      old.billedColor != billedColor ||
      old.collectedColor != collectedColor;
}

// ------------------------------------------------------------------
// Skeleton (first load, no cache yet)
// ------------------------------------------------------------------

class _OverviewSkeleton extends StatefulWidget {
  const _OverviewSkeleton();

  @override
  State<_OverviewSkeleton> createState() => _OverviewSkeletonState();
}

class _OverviewSkeletonState extends State<_OverviewSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Widget _box(double height, {double? width}) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted.withOpacity(0.55 + _pulse.value * 0.45),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final gap = compact ? 11.0 : 14.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _box(compact ? 104 : 118)),
            SizedBox(width: gap),
            Expanded(child: _box(compact ? 104 : 118)),
            if (!compact) ...[
              SizedBox(width: gap),
              Expanded(child: _box(118)),
              SizedBox(width: gap),
              Expanded(child: _box(118)),
            ],
          ],
        ),
        SizedBox(height: gap),
        _box(compact ? 82 : 94),
        SizedBox(height: gap),
        _box(230),
        SizedBox(height: gap),
        _box(230),
      ],
    );
  }
}
