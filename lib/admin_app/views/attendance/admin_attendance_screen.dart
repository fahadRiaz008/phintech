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
  State<AdminAttendanceScreen> createState() =>
      _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  DateTime _date = DateTime.now();
  List<ClassDaySummary> _summary = const [];
  bool _loading = true;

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

  int get _totalStudents =>
      _summary.fold(0, (sum, c) => sum + c.totalStudents);
  int get _present => _summary.fold(0, (sum, c) => sum + c.present);
  int get _absent => _summary.fold(0, (sum, c) => sum + c.absent);
  int get _leave => _summary.fold(0, (sum, c) => sum + c.leave);
  int get _markedClasses => _summary.where((c) => c.isMarked).length;

  @override
  Widget build(BuildContext context) {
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
            child: _loading
                ? _skeleton()
                : RefreshIndicator(
                    color: AppColors.attendance,
                    onRefresh: _testMode ? () async {} : _load,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final width = constraints.maxWidth;
                        final columns = width >= 1180
                            ? 3
                            : width >= 760
                                ? 2
                                : 1;
                        return ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                          children: [
                            ModernInnerHeader(
                              title: 'Attendance',
                              subtitle: 'Daily report of the whole school',
                              icon: Icons.fact_check_rounded,
                              gradientColors: const [
                                AppColors.attendance,
                                AppColors.primary,
                              ],
                              onBack: () => Get.back(),
                            ),
                            const SizedBox(height: 16),
                            _dateRow(),
                            const SizedBox(height: 14),
                            _overallCard(width),
                            const SizedBox(height: 22),
                            _sectionHeader(),
                            const SizedBox(height: 12),
                            if (_summary.isEmpty)
                              const SoftCard(
                                tint: AppColors.attendance,
                                child: GlassEmptyState(
                                  icon: Icons.meeting_room_rounded,
                                  title: 'No classes yet',
                                  subtitle:
                                      'Classes will appear here once they are set up.',
                                  color: AppColors.attendance,
                                ),
                              )
                            else
                              _classGrid(width, columns),
                          ],
                        );
                      },
                    ),
                  ),
          ),
        ),
      ),
    );
  }


  /// Header + placeholder cards shown immediately while the
  /// first load runs, instead of a bare spinner on empty space.
  Widget _skeleton() {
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
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        ModernInnerHeader(
          title: 'Attendance',
          subtitle: 'Daily report of the whole school',
          icon: Icons.fact_check_rounded,
          gradientColors: const [
            AppColors.attendance,
            AppColors.primary,
          ],
          onBack: () => Get.back(),
        ),
        const SizedBox(height: 16),
        bar(52),
        const SizedBox(height: 14),
        bar(150),
        const SizedBox(height: 22),
        bar(20, width: 180),
        const SizedBox(height: 12),
        for (var i = 0; i < 4; i++) ...[
          bar(92),
          const SizedBox(height: 12),
        ],
        const Center(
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

  Widget _dateRow() {
    final marked = _markedClasses;
    final total = _summary.length;
    return FadeSlideIn(
      delay: const Duration(milliseconds: 80),
      child: Row(
        children: [
          Expanded(
            child: DateSelectorButton(
              date: _date,
              onChanged: (date) {
                setState(() => _date = date);
                if (_testMode) return;
                final cached =
                    AttendanceData.cachedSchoolSummary(date);
                if (cached != null) {
                  setState(() => _summary = cached);
                  _load(silent: true);
                } else {
                  _load();
                }
              },
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.attendance.withOpacity(0.15),
                  AppColors.attendance.withOpacity(0.07),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border:
                  Border.all(color: AppColors.attendance.withOpacity(0.24)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.attendance.withOpacity(0.14),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.fact_check_rounded,
                  size: 16,
                  color: AppColors.attendance,
                ),
                const SizedBox(width: 6),
                Text(
                  '$marked/$total marked',
                  style: const TextStyle(
                    color: AppColors.attendance,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader() {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.attendance, AppColors.primary],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 9),
        const Expanded(
          child: Text(
            'Class-wise Attendance',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.attendance.withOpacity(0.16),
                AppColors.attendance.withOpacity(0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.attendance.withOpacity(0.22)),
          ),
          child: Text(
            '${_summary.length} classes',
            style: const TextStyle(
              color: AppColors.attendance,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  /// Overall card: % ring beside Present/Absent/Leave KPI tiles,
  /// then a marked-classes progress bar. On wide screens the
  /// tiles spread out beside a bigger ring.
  Widget _overallCard(double width) {
    final percent =
        _totalStudents == 0 ? 0.0 : _present / _totalStudents * 100;
    final markedPercent =
        _summary.isEmpty ? 0.0 : _markedClasses / _summary.length * 100;
    final ringSize = width >= 760 ? 140.0 : 116.0;

    double share(int v) =>
        _totalStudents == 0 ? 0 : v / _totalStudents * 100;

    return FadeSlideIn(
      delay: const Duration(milliseconds: 140),
      child: SoftCard(
        tint: AppColors.attendance,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: SectionTitle(
                    text: 'Overall • ${prettyDate(_date)}',
                  ),
                ),
                _elevatedPill(
                  '$_totalStudents students',
                  AppColors.primary,
                  icon: Icons.groups_rounded,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                PercentRing(
                  percent: percent,
                  size: ringSize,
                  caption: 'Present',
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      _StatusKpiTile(
                        status: kStatusPresent,
                        value: _present,
                        percent: share(_present),
                      ),
                      const SizedBox(height: 9),
                      _StatusKpiTile(
                        status: kStatusAbsent,
                        value: _absent,
                        percent: share(_absent),
                      ),
                      const SizedBox(height: 9),
                      _StatusKpiTile(
                        status: kStatusLeave,
                        value: _leave,
                        percent: share(_leave),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.attendance.withOpacity(0.09),
                    AppColors.primary.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border:
                    Border.all(color: AppColors.attendance.withOpacity(0.16)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.fact_check_rounded,
                        size: 16,
                        color: AppColors.attendance,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          _markedClasses == 0
                              ? 'No class has marked attendance for this day yet.'
                              : '$_markedClasses of ${_summary.length} classes '
                                  'have marked attendance for this day.',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${markedPercent.round()}%',
                        style: const TextStyle(
                          color: AppColors.attendance,
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  AnimatedPercentBar(
                    percent: markedPercent,
                    color: AppColors.attendance,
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

  Widget _classGrid(double width, int columns) {
    const gap = 14.0;
    final inner = width - 32; // ListView horizontal padding
    final cardWidth =
        columns == 1 ? inner : (inner - gap * (columns - 1)) / columns;
    return Wrap(
      spacing: gap,
      runSpacing: 0,
      children: [
        for (var i = 0; i < _summary.length; i++)
          SizedBox(
            width: cardWidth,
            child: StaggeredItem(
              index: i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _classRow(_summary[i]),
              ),
            ),
          ),
      ],
    );
  }

  Widget _classRow(ClassDaySummary summary) {
    final cls = summary.classInfo;
    final percent = summary.presentPercent;
    // Colour-code the class by how healthy today's attendance is.
    final healthColor = !summary.isMarked
        ? AppColors.textSecondary
        : percent >= 85
            ? AppColors.fees
            : percent >= 65
                ? const Color(0xFF8B5CF6)
                : AppColors.notification;
    return PressScale(
      onTap: () => Get.to(
        () => ClassAttendanceReportScreen(
          classInfo: cls,
          date: _date,
        ),
      ),
      child: SoftCard(
        tint: AppColors.attendance,
        padding: const EdgeInsets.fromLTRB(15, 14, 13, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.attendance,
                        AppColors.primary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.attendance.withOpacity(0.30),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.meeting_room_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cls.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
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
                        style: const TextStyle(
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          healthColor.withOpacity(0.16),
                          healthColor.withOpacity(0.08),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: healthColor.withOpacity(0.26)),
                      boxShadow: [
                        BoxShadow(
                          color: healthColor.withOpacity(0.16),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '${percent.round()}%',
                      style: TextStyle(
                        color: healthColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  )
                else
                  _elevatedPill(
                    'Not marked yet',
                    const Color(0xFF8B5CF6),
                    icon: Icons.schedule_rounded,
                  ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 12),
            AnimatedPercentBar(
              percent: percent,
              color: summary.isMarked ? healthColor : AppColors.attendance,
              height: 9,
            ),
            const SizedBox(height: 11),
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
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.13), color.withOpacity(0.06)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon(status), size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            '$value $status',
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _elevatedPill(String label, Color color, {IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.15), color.withOpacity(0.07)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.24)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.14),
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

/// Present/Absent/Leave KPI tile: status icon tile, count-up and
/// an animated share-of-school mini bar.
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
    final color = statusColor(status);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.10), color.withOpacity(0.04)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withOpacity(0.7)],
              ),
              borderRadius: BorderRadius.circular(11),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.30),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(statusIcon(status), color: Colors.white, size: 17),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    CountUpText(
                      value: value,
                      style: TextStyle(
                        color: color,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                AnimatedPercentBar(percent: percent, color: color, height: 5),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
