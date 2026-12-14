import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Full performance screen for one student: attendance % ring,
/// Present/Absent/Leave counts, attendance history and test
/// results with per-test % bars and an overall average.
///
/// Opened from the Admin attendance report, the Admin class
/// students list and the Teacher class students list.
/// [initialHistory]/[initialResults] exist for widget tests; in
/// the app the screen loads real rows from Supabase.
class StudentPerformanceScreen extends StatefulWidget {
  final StudentInfo student;
  final List<AttendanceDay>? initialHistory;
  final List<TestResult>? initialResults;

  const StudentPerformanceScreen({
    super.key,
    required this.student,
    this.initialHistory,
    this.initialResults,
  });

  @override
  State<StudentPerformanceScreen> createState() =>
      _StudentPerformanceScreenState();
}

class _StudentPerformanceScreenState extends State<StudentPerformanceScreen> {
  List<AttendanceDay> _history = const [];
  List<TestResult> _results = const [];
  bool _loading = true;
  bool _resultsReady = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialHistory != null || widget.initialResults != null) {
      _history = widget.initialHistory ?? const [];
      _results = widget.initialResults ?? const [];
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final history = await AttendanceData.studentHistory(widget.student.id);
      var results = const <TestResult>[];
      var ready = true;
      try {
        results = await AttendanceData.studentResults(widget.student.id);
      } catch (_) {
        ready = await AttendanceData.resultsTableReady();
      }
      if (!mounted) return;
      setState(() {
        _history = history;
        _results = results;
        _resultsReady = ready;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  int _count(String status) => _history.where((d) => d.status == status).length;

  @override
  Widget build(BuildContext context) {
    final student = widget.student;
    return _ScreenShell(
      title: 'Student Performance',
      subtitle: 'Attendance and test results ✦',
      icon: Icons.insights_rounded,
      gradientColors: [AppColors.attendance, AppColors.primary],
      body: _loading
          ? Center(
              child: CircularProgressIndicator(color: AppColors.attendance),
            )
          : RefreshIndicator(
              color: AppColors.attendance,
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  _headerCard(student),
                  const SizedBox(height: 14),
                  // Attendance + results side by side on wide
                  // screens, stacked on mobile.
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 900) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _attendanceCard(),
                            const SizedBox(height: 14),
                            _resultsCard(),
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _attendanceCard()),
                          const SizedBox(width: 14),
                          Expanded(child: _resultsCard()),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Expanded(
                        child: SectionTitle(text: 'Attendance History'),
                      ),
                      if (_history.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.attendance.withOpacity(0.16),
                                AppColors.primary.withOpacity(0.10),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.attendance.withOpacity(0.22),
                            ),
                          ),
                          child: Text(
                            '${_history.length} '
                            '${_history.length == 1 ? 'day' : 'days'}',
                            style: TextStyle(
                              color: AppColors.attendance,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_history.isEmpty)
                    SectionCard(
                      child: GlassEmptyState(
                        icon: Icons.fact_check_rounded,
                        title: 'No attendance marked yet',
                        subtitle:
                            'Days marked by the teacher will appear here.',
                        color: AppColors.attendance,
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Timeline on mobile; card grid on wide.
                        if (constraints.maxWidth < 900) {
                          return Column(
                            children: [
                              for (var i = 0; i < _history.length; i++)
                                StaggeredItem(
                                  index: i,
                                  child: _timelineRow(
                                    _history[i],
                                    isLast: i == _history.length - 1,
                                  ),
                                ),
                            ],
                          );
                        }
                        final cols = constraints.maxWidth >= 1080 ? 3 : 2;
                        final gap = 12.0;
                        final width =
                            (constraints.maxWidth - gap * (cols - 1)) / cols;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (var i = 0; i < _history.length; i++)
                              SizedBox(
                                width: width,
                                child: StaggeredItem(
                                  index: i,
                                  child: _historyCard(_history[i]),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }

  Widget _headerCard(StudentInfo student) {
    return FadeSlideIn(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bandGradient([AppColors.attendance, AppColors.primary]),
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.attendance.withOpacity(0.30),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                top: -48,
                right: -20,
                child: Container(
                  height: 130,
                  width: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.10),
                  ),
                ),
              ),
              Positioned(
                bottom: -60,
                right: 70,
                child: Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.07),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.75),
                            Colors.white.withOpacity(0.25),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.16),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: StudentAvatar(student: student, size: 64),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            student.name.isEmpty ? 'Student' : student.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (student.className.isNotEmpty)
                                _headerPill(
                                  Icons.school_rounded,
                                  student.className,
                                ),
                              if (student.roll.isNotEmpty)
                                _headerPill(
                                  Icons.badge_rounded,
                                  'Roll ${student.roll}',
                                ),
                              _headerPill(
                                Icons.calendar_month_rounded,
                                '${_history.length} marked '
                                '${_history.length == 1 ? 'day' : 'days'}',
                              ),
                              _headerPill(
                                Icons.description_rounded,
                                '${_results.length} '
                                '${_results.length == 1 ? 'test' : 'tests'}',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _headerPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.20),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _attendanceCard() {
    final present = _count(kStatusPresent);
    final absent = _count(kStatusAbsent);
    final leave = _count(kStatusLeave);
    final percent = attendancePercent(
      present: present,
      absent: absent,
      leave: leave,
    );
    return FadeSlideIn(
      delay: const Duration(milliseconds: 90),
      child: SoftCard(
        tint: AppColors.attendance,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(text: 'Attendance'),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final ring = Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.attendance.withOpacity(0.10),
                        AppColors.primary.withOpacity(0.04),
                      ],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.attendance.withOpacity(0.14),
                    ),
                  ),
                  child: PercentRing(
                    percent: percent,
                    size: constraints.maxWidth < 420 ? 96 : 112,
                    caption: 'Present',
                  ),
                );
                final tiles = Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _kpiTile(
                            icon: statusIcon(kStatusPresent),
                            label: 'Present',
                            value: present,
                            color: statusColor(kStatusPresent),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _kpiTile(
                            icon: statusIcon(kStatusAbsent),
                            label: 'Absent',
                            value: absent,
                            color: statusColor(kStatusAbsent),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _kpiTile(
                            icon: statusIcon(kStatusLeave),
                            label: 'Leave',
                            value: leave,
                            color: statusColor(kStatusLeave),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _kpiTile(
                            icon: Icons.calendar_month_rounded,
                            label: 'Marked days',
                            value: _history.length,
                            color: AppColors.attendance,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
                if (constraints.maxWidth < 300) {
                  return Column(
                    children: [
                      Center(child: ring),
                      const SizedBox(height: 14),
                      tiles,
                    ],
                  );
                }
                return Row(
                  children: [
                    ring,
                    const SizedBox(width: 14),
                    Expanded(child: tiles),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpiTile({
    required IconData icon,
    required String label,
    required int value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color.withOpacity(0.13), color.withOpacity(0.05)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 5),
              Expanded(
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
          const SizedBox(height: 4),
          CountUpText(
            value: value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 19,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultsCard() {
    final subjects = _results.map((r) => r.subject).toSet().length;
    return FadeSlideIn(
      delay: const Duration(milliseconds: 170),
      child: SoftCard(
        tint: AppColors.results,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(text: 'Test Results', color: AppColors.results),
            const SizedBox(height: 16),
            if (!_resultsReady)
              _resultsNote(
                Icons.storage_rounded,
                'Test results will appear here once the Phase 4 SQL '
                '(supabase/phase4_results.sql) has been run in Supabase.',
              )
            else if (_results.isEmpty)
              _resultsNote(
                Icons.description_rounded,
                'No test results yet. Published results will appear here.',
              )
            else ...[
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.results.withOpacity(0.10),
                          AppColors.datesheet.withOpacity(0.04),
                        ],
                      ),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.results.withOpacity(0.14),
                      ),
                    ),
                    child: PercentRing(
                      percent: resultsAveragePercent(_results),
                      size: 92,
                      color: AppColors.results,
                      caption: 'Average',
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${_results.length} '
                          '${_results.length == 1 ? 'test' : 'tests'} '
                          '• $subjects '
                          '${subjects == 1 ? 'subject' : 'subjects'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bars show the percentage in each test, '
                          'coloured by subject.',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < _results.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                StaggeredItem(index: i, child: _resultRow(_results[i])),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _resultsNote(IconData icon, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.results.withOpacity(0.08),
            AppColors.datesheet.withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.results.withOpacity(0.16)),
      ),
      child: Column(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: AppColors.results.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.results.withOpacity(0.20)),
            ),
            child: Icon(icon, color: AppColors.results, size: 27),
          ),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              height: 1.45,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(TestResult result) {
    final color = SubjectColors.of(result.subject);
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.white, cardTint(color, 0.05)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.18)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: SubjectPill(subject: result.subject),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (!result.published) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.draft.withOpacity(0.13),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.draft.withOpacity(0.30),
                    ),
                  ),
                  child: Text(
                    'Draft',
                    style: TextStyle(
                      color: AppColors.draft,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${result.obtainedMarks}/${result.totalMarks} '
                    '• ${result.percent.round()}%',
                    maxLines: 1,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            result.testName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            DateFormat('d MMM yyyy').format(result.testDate),
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 9),
          AnimatedPercentBar(percent: result.percent, color: color, height: 8),
        ],
      ),
    );
  }

  /// Mobile timeline entry: status node on a rail + day card.
  Widget _timelineRow(AttendanceDay day, {required bool isLast}) {
    final color = statusColor(day.status);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 26,
            child: Column(
              children: [
                const SizedBox(height: 16),
                Container(
                  height: 15,
                  width: 15,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color, color.withOpacity(0.65)],
                    ),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.dark
                          ? AppColors.background
                          : Colors.white,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.45),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [color.withOpacity(0.35), AppColors.border],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: _historyCard(day),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyCard(AttendanceDay day) {
    final color = statusColor(day.status);
    return SoftCard(
      tint: color,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [bandShade(color), bandShade(color).withOpacity(0.68)],
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.32),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  DateFormat('d').format(day.date),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                Text(
                  DateFormat('MMM').format(day.date).toUpperCase(),
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.88),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  DateFormat('EEEE').format(day.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  day.className.isNotEmpty
                      ? '${DateFormat('d MMM yyyy').format(day.date)} '
                            '• ${day.className}'
                      : DateFormat('d MMM yyyy').format(day.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusPill(status: day.status),
        ],
      ),
    );
  }
}

/// Modern gradient inner-screen shell: gradient header with a
/// glass back tile, centred max-width content on wide screens.
/// (Mirrors ModernInnerHeader's look without its infinite
/// GentleFloat loop, so widget tests can pumpAndSettle.)
class _ScreenShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradientColors;
  final Widget body;

  const _ScreenShell({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradientColors,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 1024;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 1160 : 980),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                  child: _gradientHeader(),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _gradientHeader() {
    return FadeSlideIn(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: bandGradient(gradientColors),
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withOpacity(0.28),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(top: -46, right: -16, child: _circle(124, 0.10)),
              Positioned(bottom: -56, left: 56, child: _circle(104, 0.07)),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                child: Row(
                  children: [
                    PressScale(
                      onTap: () => Get.back(),
                      child: Container(
                        height: 44,
                        width: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.22),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.22),
                        ),
                      ),
                      child: Icon(icon, color: Colors.white, size: 23),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circle(double size, double opacity) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(opacity),
      ),
    );
  }
}
