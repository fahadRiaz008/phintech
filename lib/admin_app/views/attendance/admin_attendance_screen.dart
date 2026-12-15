import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/views/attendance/class_attendance_report_screen.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

/// Admin Attendance tab: the whole school's attendance for a day —
/// gradient header, overall % ring with Present/Absent/Leave KPI
/// tiles, a marked-classes progress bar and colour-coded
/// class-wise cards. Changing the date shows that day's history;
/// tapping a class opens its report, tapping a student there
/// opens their full performance screen. On web the class cards
/// flow into a multi-column grid; mobile stays one rich column.
///
/// [initialSummary] exists for widget tests; in the app the data
/// loads from Supabase.
class AdminAttendanceScreen extends StatefulWidget {
  final List<ClassDaySummary>? initialSummary;

  const AdminAttendanceScreen({super.key, this.initialSummary});

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  DateTime _date = DateTime.now();
  List<ClassDaySummary> _summary = const [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _filter = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool get _testMode => widget.initialSummary != null;

  @override
  void initState() {
    super.initState();
    if (_testMode) {
      _summary = widget.initialSummary!;
      _loading = false;
    } else {
      // Instant paint from cache on reopen; refresh silently.
      final cached = AttendanceData.cachedSchoolSummary(_date);
      if (cached != null) {
        _summary = cached;
        _loading = false;
        _load(silent: true);
      } else {
        _load();
      }
    }
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    try {
      final summary = await AttendanceData.schoolSummary(_date);
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      if (!silent) {
        Get.snackbar(
          'Attendance',
          'Could not load the attendance report. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  int get _totalStudents => _summary.fold(0, (sum, c) => sum + c.totalStudents);
  int get _present => _summary.fold(0, (sum, c) => sum + c.present);
  int get _absent => _summary.fold(0, (sum, c) => sum + c.absent);
  int get _leave => _summary.fold(0, (sum, c) => sum + c.leave);
  int get _markedClasses => _summary.where((c) => c.isMarked).length;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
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
                    title: 'Attendance',
                    subtitle: 'Daily report of the whole school',
                    icon: Icons.fact_check_rounded,
                    gradientColors: [
                      AppColors.attendanceDeep,
                      AppColors.attendance,
                      AppColors.primary,
                    ],
                    onBack: () => Get.back(),
                  ),
                ),
                Expanded(
                  child: _loading
                      ? _skeleton()
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final width = constraints.maxWidth;
                            final columns = width >= 1180
                                ? 3
                                : width >= 760
                                ? 2
                                : 1;
                            // Short screens: the tall summary block
                            // scrolls with the list instead of
                            // fixing (fixing would overflow).
                            final wide =
                                MediaQuery.sizeOf(context).width >=
                                    kWebBreakpoint ||
                                MediaQuery.sizeOf(context).height < 720;
                            final horizontal = compact ? 14.0 : 16.0;
                            final top = compact ? 12.0 : 16.0;
                            // Date row + overall summary card: the
                            // fixed-on-mobile summary block.
                            final summaryBlock = Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _dateRow(),
                                SizedBox(height: compact ? 11 : 14),
                                _overallCard(width),
                              ],
                            );
                            final restChildren = <Widget>[
                              _insightsRow(),
                              SizedBox(height: compact ? 14 : 22),
                              _sectionHeader(),
                              SizedBox(height: compact ? 9 : 12),
                              if (_summary.isNotEmpty) ...[
                                _searchAndFilters(),
                                SizedBox(height: compact ? 11 : 14),
                              ],
                              if (_summary.isEmpty)
                                SoftCard(
                                  tint: AppColors.attendance,
                                  child: GlassEmptyState(
                                    icon: Icons.meeting_room_rounded,
                                    title: 'No classes yet',
                                    subtitle:
                                        'Classes will appear here once they are set up.',
                                    color: AppColors.attendance,
                                  ),
                                )
                              else if (_filteredSummary.isEmpty)
                                SoftCard(
                                  tint: AppColors.attendance,
                                  child: GlassEmptyState(
                                    icon: Icons.search_off_rounded,
                                    title: 'No classes match',
                                    subtitle:
                                        'Try a different search or filter.',
                                    color: (AppColors.dark
                                        ? AppColors.attendance
                                        : AppColors.attendanceDeep),
                                  ),
                                )
                              else
                                _classGrid(width, columns),
                            ];
                            // Web (>=1024): summary scrolls with
                            // the class list below the fixed
                            // header. Mobile/tablet (<1024):
                            // header + date/overall summary stay
                            // fixed; insights, search/filters and
                            // classes scroll.
                            if (wide) {
                              return RefreshIndicator(
                                color: AppColors.attendance,
                                onRefresh: _testMode ? () async {} : _load,
                                child: ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(
                                    horizontal,
                                    top,
                                    horizontal,
                                    420,
                                  ),
                                  children: [
                                    summaryBlock,
                                    SizedBox(height: compact ? 11 : 14),
                                    ...restChildren,
                                  ],
                                ),
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.fromLTRB(
                                    horizontal,
                                    top,
                                    horizontal,
                                    0,
                                  ),
                                  child: summaryBlock,
                                ),
                                SizedBox(height: compact ? 11 : 14),
                                Expanded(
                                  child: RefreshIndicator(
                                    color: AppColors.attendance,
                                    onRefresh: _testMode ? () async {} : _load,
                                    child: ListView(
                                      physics:
                                          const AlwaysScrollableScrollPhysics(),
                                      padding: EdgeInsets.fromLTRB(
                                        horizontal,
                                        0,
                                        horizontal,
                                        32,
                                      ),
                                      children: restChildren,
                                    ),
                                  ),
                                ),
                              ],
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

  /// Placeholder cards (below the fixed header) shown while the
  /// first load runs, instead of a bare spinner on empty space.
  Widget _skeleton() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    Widget bar(double height, {double? width}) => Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.attendance.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
    );
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 16,
        compact ? 12 : 16,
        compact ? 14 : 16,
        28,
      ),
      children: [
        bar(52),
        SizedBox(height: compact ? 11 : 14),
        bar(150),
        SizedBox(height: compact ? 14 : 22),
        bar(20, width: 180),
        SizedBox(height: compact ? 9 : 12),
        for (var i = 0; i < 4; i++) ...[
          bar(92),
          SizedBox(height: compact ? 9 : 12),
        ],
        Center(
          child: Padding(
            padding: EdgeInsets.only(top: 6),
            child: SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: AppColors.attendance,
              ),
            ),
          ),
        ),
      ],
    );
  }

  bool get _isToday =>
      _date.year == DateTime.now().year &&
      _date.month == DateTime.now().month &&
      _date.day == DateTime.now().day;

  void _changeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = DateTime(date.year, date.month, date.day);
    if (picked.isAfter(today)) return;
    setState(() => _date = picked);
    if (_testMode) return;
    final cached = AttendanceData.cachedSchoolSummary(picked);
    if (cached != null) {
      setState(() => _summary = cached);
      _load(silent: true);
    } else {
      _load();
    }
  }

  /// Obvious date navigation: previous / next day arrows around
  /// the date picker, plus a one-tap "Today" when browsing
  /// history. Next is disabled on today (no future attendance).
  Widget _dateRow() {
    final compact = MediaQuery.sizeOf(context).width < 600;

    Widget arrow(IconData icon, VoidCallback? onTap, String tooltip) {
      return Tooltip(
        message: tooltip,
        child: PressScale(
          onTap: onTap ?? () {},
          child: Container(
            height: compact ? 40 : 44,
            width: compact ? 40 : 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: onTap == null
                    ? [AppColors.border, AppColors.border]
                    : [
                        AppColors.attendanceDeep,
                        bandShade(AppColors.attendance),
                      ],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: onTap == null
                  ? null
                  : [
                      BoxShadow(
                        color: AppColors.attendance.withOpacity(0.30),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Icon(
              icon,
              color: onTap == null ? AppColors.textSecondary : Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }

    return FadeSlideIn(
      delay: const Duration(milliseconds: 80),
      child: Row(
        children: [
          arrow(
            Icons.chevron_left_rounded,
            () => _changeDate(_date.subtract(const Duration(days: 1))),
            'Previous day',
          ),
          SizedBox(width: compact ? 8 : 10),
          Expanded(
            child: DateSelectorButton(
              date: _date,
              color: (AppColors.dark
                  ? AppColors.attendance
                  : AppColors.attendanceDeep),
              onChanged: _changeDate,
            ),
          ),
          SizedBox(width: compact ? 8 : 10),
          arrow(
            Icons.chevron_right_rounded,
            _isToday
                ? null
                : () => _changeDate(_date.add(const Duration(days: 1))),
            'Next day',
          ),
          if (!_isToday) ...[
            SizedBox(width: compact ? 8 : 10),
            PressScale(
              onTap: () => _changeDate(DateTime.now()),
              child: Container(
                height: compact ? 40 : 44,
                padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primary.withOpacity(0.28),
                  ),
                ),
                child: Text(
                  'Today',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: compact ? 12.5 : 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  ClassDaySummary? get _bestClass {
    final marked = _summary.where((c) => c.isMarked).toList()
      ..sort((a, b) => b.presentPercent.compareTo(a.presentPercent));
    return marked.isEmpty ? null : marked.first;
  }

  ClassDaySummary? get _attentionClass {
    final marked = _summary.where((c) => c.isMarked).toList()
      ..sort((a, b) => a.presentPercent.compareTo(b.presentPercent));
    if (marked.isNotEmpty && marked.first.presentPercent < 85) {
      return marked.first;
    }
    final unmarked = _summary.where((c) => !c.isMarked).toList();
    return unmarked.isEmpty ? null : unmarked.first;
  }

  /// Quick insights: best class today + the class that needs
  /// attention (lowest % or still unmarked). Tap opens its report.
  Widget _insightsRow() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    if (_summary.isEmpty) return const SizedBox.shrink();
    final best = _bestClass;
    final attention = _attentionClass;
    final unmarked = _summary.length - _markedClasses;

    Widget card({
      required IconData icon,
      required String label,
      required String value,
      required String detail,
      required Color color,
      ClassDaySummary? target,
    }) {
      return Expanded(
        child: PressScale(
          onTap: target == null
              ? () {}
              : () => Get.to(
                  () => ClassAttendanceReportScreen(
                    classInfo: target.classInfo,
                    date: _date,
                  ),
                ),
          child: SoftCard(
            tint: color,
            padding: EdgeInsets.fromLTRB(
              compact ? 12 : 14,
              compact ? 10 : 12,
              compact ? 12 : 14,
              compact ? 10 : 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 30,
                      width: 30,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            bandShade(color),
                            bandShade(color).withOpacity(0.68),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: Colors.white, size: 16),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 15 : 16.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return FadeSlideIn(
      delay: const Duration(milliseconds: 200),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          card(
            icon: Icons.emoji_events_rounded,
            label: 'BEST CLASS',
            value: best == null ? '—' : best.classInfo.name,
            detail: best == null
                ? 'No class has marked attendance yet'
                : '${best.presentPercent.round()}% present • '
                      '${best.present}/${best.totalStudents} students',
            color: AppColors.fees,
            target: best,
          ),
          SizedBox(width: compact ? 9 : 12),
          card(
            icon: Icons.priority_high_rounded,
            label: 'NEEDS ATTENTION',
            value: attention == null ? 'All good' : attention.classInfo.name,
            detail: attention == null
                ? 'Every class is marked and healthy'
                : attention.isMarked
                ? '${attention.presentPercent.round()}% present • '
                      '${attention.absent} absent'
                : unmarked == 1
                ? 'Not marked yet'
                : 'Not marked yet • $unmarked classes pending',
            color: AppColors.notification,
            target: attention,
          ),
        ],
      ),
    );
  }

  List<ClassDaySummary> get _filteredSummary {
    final q = _query.trim().toLowerCase();
    return _summary.where((c) {
      if (_filter == 'Marked' && !c.isMarked) return false;
      if (_filter == 'Not marked' && c.isMarked) return false;
      if (q.isNotEmpty && !c.classInfo.name.toLowerCase().contains(q)) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Search + quick filter chips above the class list.
  Widget _searchAndFilters() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    Widget chip(String label) {
      final selected = _filter == label;
      return PressScale(
        onTap: () => setState(() => _filter = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 14,
            vertical: compact ? 7 : 8,
          ),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.attendanceGradient : null,
            color: selected ? null : AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? (AppColors.dark
                        ? AppColors.attendance
                        : AppColors.attendanceDeep)
                  : AppColors.border,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.attendance.withOpacity(0.28),
                      blurRadius: 9,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppColors.textPrimary,
              fontSize: compact ? 12 : 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.attendance.withOpacity(0.28)),
            boxShadow: [
              BoxShadow(
                color: AppColors.attendance.withOpacity(0.07),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.dark
                  ? AppColors.white
                  : const Color(0xFFF4F7FA),
              hintText: 'Search classes...',
              hintStyle: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: (AppColors.dark
                    ? AppColors.attendance
                    : AppColors.attendanceDeep),
                size: 20,
              ),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: 18,
                      ),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
        ),
        SizedBox(height: compact ? 9 : 11),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [chip('All'), chip('Marked'), chip('Not marked')],
        ),
      ],
    );
  }

  Widget _sectionHeader() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            gradient: AppColors.attendanceGradient,
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'Class-wise Attendance',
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
        Flexible(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 8 : 9,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.attendance.withOpacity(0.16),
                  AppColors.attendance.withOpacity(0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(compact ? 16 : 20),
              border: Border.all(color: AppColors.attendance.withOpacity(0.22)),
            ),
            child: Text(
              '${_filteredSummary.length} of ${_summary.length} classes',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: (AppColors.dark
                    ? AppColors.attendance
                    : AppColors.attendanceDeep),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Overall card, refreshed: a bigger deep-blue % ring with a
  /// plain-language insight beside it, a clear Present / Absent /
  /// Leave legend row of KPI tiles, then the marked-classes
  /// progress strip.
  Widget _overallCard(double width) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final percent = _totalStudents == 0 ? 0.0 : _present / _totalStudents * 100;
    final markedPercent = _summary.isEmpty
        ? 0.0
        : _markedClasses / _summary.length * 100;
    final ringSize = width >= 760 ? 152.0 : 124.0;

    double share(int v) => _totalStudents == 0 ? 0 : v / _totalStudents * 100;

    final insight = _markedClasses == 0
        ? 'Attendance not marked yet'
        : percent >= 90
        ? 'Excellent attendance'
        : percent >= 75
        ? 'Good attendance'
        : percent >= 50
        ? 'Attendance needs a push'
        : 'Low attendance today';
    final insightDetail = _totalStudents == 0
        ? 'No students admitted yet'
        : '$_present of $_totalStudents students are present'
              '${_absent > 0 ? ', $_absent absent' : ''}'
              '${_leave > 0 ? ', $_leave on leave' : ''}.';

    return FadeSlideIn(
      delay: const Duration(milliseconds: 140),
      child: SoftCard(
        tint: AppColors.attendance,
        padding: EdgeInsets.fromLTRB(
          compact ? 14 : 18,
          compact ? 12 : 16,
          compact ? 14 : 18,
          compact ? 12 : 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: SectionTitle(
                    text: 'Overall • ${prettyDate(_date)}',
                    color: (AppColors.dark
                        ? AppColors.attendance
                        : AppColors.attendanceDeep),
                  ),
                ),
                Flexible(
                  child: _elevatedPill(
                    '$_totalStudents students',
                    AppColors.primary,
                    icon: Icons.groups_rounded,
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 12 : 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                PercentRing(
                  percent: percent,
                  size: ringSize,
                  color: (AppColors.dark
                      ? AppColors.attendance
                      : AppColors.attendanceDeep),
                  caption: 'Present',
                ),
                SizedBox(width: compact ? 14 : 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        insight,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: compact ? 16.5 : 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        insightDetail,
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: compact ? 12 : 13,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _legendChip(kStatusPresent, _present),
                          _legendChip(kStatusAbsent, _absent),
                          _legendChip(kStatusLeave, _leave),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 12 : 16),
            Row(
              children: [
                Expanded(
                  child: _StatusKpiTile(
                    status: kStatusPresent,
                    value: _present,
                    percent: share(_present),
                  ),
                ),
                SizedBox(width: compact ? 8 : 10),
                Expanded(
                  child: _StatusKpiTile(
                    status: kStatusAbsent,
                    value: _absent,
                    percent: share(_absent),
                  ),
                ),
                SizedBox(width: compact ? 8 : 10),
                Expanded(
                  child: _StatusKpiTile(
                    status: kStatusLeave,
                    value: _leave,
                    percent: share(_leave),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 12 : 16),
            Container(
              padding: EdgeInsets.fromLTRB(
                compact ? 12 : 14,
                compact ? 10 : 12,
                compact ? 12 : 14,
                compact ? 10 : 12,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.attendance.withOpacity(0.10),
                    AppColors.primary.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.attendance.withOpacity(0.18),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.fact_check_rounded,
                        size: 16,
                        color: (AppColors.dark
                            ? AppColors.attendance
                            : AppColors.attendanceDeep),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          _markedClasses == 0
                              ? 'No class has marked attendance for this day yet.'
                              : '$_markedClasses of ${_summary.length} classes '
                                    'have marked attendance for this day.',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 12 : 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${markedPercent.round()}%',
                        style: TextStyle(
                          color: (AppColors.dark
                              ? AppColors.attendance
                              : AppColors.attendanceDeep),
                          fontSize: compact ? 14 : 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  AnimatedPercentBar(
                    percent: markedPercent,
                    color: (AppColors.dark
                        ? AppColors.attendance
                        : AppColors.attendanceDeep),
                    height: 8,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendChip(String status, int value) {
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 7,
            width: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              '$status $value',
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

  Widget _classGrid(double width, int columns) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final gap = compact ? 10.0 : 14.0;
    final inner = width - 32; // ListView horizontal padding
    final cardWidth = columns == 1
        ? inner
        : (inner - gap * (columns - 1)) / columns;
    return Wrap(
      spacing: gap,
      runSpacing: 0,
      children: [
        for (var i = 0; i < _filteredSummary.length; i++)
          SizedBox(
            width: cardWidth,
            child: StaggeredItem(
              index: i,
              child: Padding(
                padding: EdgeInsets.only(bottom: compact ? 9 : 12),
                child: _classRow(_filteredSummary[i]),
              ),
            ),
          ),
      ],
    );
  }

  Widget _classRow(ClassDaySummary summary) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final cls = summary.classInfo;
    final percent = summary.presentPercent;
    // Colour-code the class by how healthy today's attendance is.
    final healthColor = !summary.isMarked
        ? AppColors.textSecondary
        : percent >= 85
        ? AppColors.fees
        : percent >= 65
        ? AppColors.calendar
        : AppColors.notification;
    return PressScale(
      onTap: () => Get.to(
        () => ClassAttendanceReportScreen(classInfo: cls, date: _date),
      ),
      child: SoftCard(
        tint: AppColors.attendance,
        padding: EdgeInsets.fromLTRB(
          compact ? 13 : 15,
          compact ? 11 : 14,
          compact ? 12 : 13,
          compact ? 11 : 14,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: compact ? 40 : 44,
                  height: compact ? 40 : 44,
                  decoration: BoxDecoration(
                    gradient: AppColors.attendanceGradient,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.attendance.withOpacity(
                          compact ? 0.2 : 0.3,
                        ),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.meeting_room_rounded,
                    color: Colors.white,
                    size: compact ? 19 : 21,
                  ),
                ),
                SizedBox(width: compact ? 9 : 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cls.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: compact ? 14 : 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        summary.totalStudents == 0
                            ? 'No students admitted yet'
                            : '${summary.totalStudents} students',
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
                const SizedBox(width: 6),
                if (summary.isMarked)
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 9 : 10,
                      vertical: compact ? 4 : 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          healthColor.withOpacity(0.16),
                          healthColor.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(compact ? 16 : 20),
                      border: Border.all(color: healthColor.withOpacity(0.26)),
                      boxShadow: [
                        BoxShadow(
                          color: healthColor.withOpacity(compact ? 0.1 : 0.16),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '${percent.round()}%',
                      style: TextStyle(
                        color: healthColor,
                        fontSize: compact ? 12 : 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  )
                else
                  Flexible(
                    child: _elevatedPill(
                      'Not marked yet',
                      (AppColors.dark
                          ? AppColors.attendance
                          : AppColors.attendanceDeep),
                      icon: Icons.schedule_rounded,
                    ),
                  ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                  size: compact ? 18 : 20,
                ),
              ],
            ),
            SizedBox(height: compact ? 9 : 12),
            AnimatedPercentBar(
              percent: percent,
              color: summary.isMarked ? healthColor : AppColors.attendance,
              height: 9,
            ),
            SizedBox(height: compact ? 9 : 11),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                _miniStat(kStatusPresent, summary.present),
                _miniStat(kStatusAbsent, summary.absent),
                _miniStat(kStatusLeave, summary.leave),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(String status, int value) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = statusColor(status);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.13), color.withOpacity(0.06)],
        ),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: color.withOpacity(0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), size: 13, color: color),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              '$value $status',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _elevatedPill(String label, Color color, {IconData? icon}) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.15), color.withOpacity(0.07)],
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
}

/// Present/Absent/Leave KPI tile: status icon, big count-up,
/// label and an animated share-of-school mini bar. Three sit
/// side by side as the overall card's legend row.
class _StatusKpiTile extends StatelessWidget {
  final String status;
  final int value;
  final double percent;

  const _StatusKpiTile({
    required this.status,
    required this.value,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = statusColor(status);
    return Container(
      padding: EdgeInsets.fromLTRB(
        compact ? 10 : 12,
        compact ? 10 : 12,
        compact ? 10 : 12,
        compact ? 10 : 12,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.12), color.withOpacity(0.04)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: compact ? 28 : 32,
                width: compact ? 28 : 32,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      bandShade(color),
                      bandShade(color).withOpacity(0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(compact ? 0.2 : 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  statusIcon(status),
                  color: Colors.white,
                  size: compact ? 15 : 17,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${percent.round()}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: color,
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 7 : 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: CountUpText(
              value: value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: compact ? 19 : 22,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
                height: 1,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: compact ? 7 : 9),
          AnimatedPercentBar(percent: percent, color: color, height: 5),
        ],
      ),
    );
  }
}
