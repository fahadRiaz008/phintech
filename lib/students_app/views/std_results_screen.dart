import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';

/// Student's published test results: overall average ring and a
/// per-test % bar list. Draft results never reach this screen —
/// RLS only lets a student read their own published rows.
///
/// [initialResults]/[initialTableReady] exist for widget tests.
class StdResultsScreen extends StatefulWidget {
  final List<TestResult>? initialResults;
  final bool? initialTableReady;

  const StdResultsScreen({
    super.key,
    this.initialResults,
    this.initialTableReady,
  });

  @override
  State<StdResultsScreen> createState() => _StdResultsScreenState();
}

class _StdResultsScreenState extends State<StdResultsScreen> {
  List<TestResult> _results = const [];
  bool _loading = true;
  bool _tableReady = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialResults != null || widget.initialTableReady != null) {
      _results = widget.initialResults ?? const [];
      _tableReady = widget.initialTableReady ?? true;
      _loading = false;
    } else {
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final ready = await AttendanceData.resultsTableReady();
      if (!mounted) return;
      setState(() => _tableReady = ready);
      if (!ready) {
        setState(() => _loading = false);
        return;
      }
      final userId = AttendanceData.currentUserId;
      if (userId == null) {
        setState(() => _loading = false);
        return;
      }
      final results = await AttendanceData.studentResults(userId);
      if (!mounted) return;
      setState(() {
        // Belt and braces: RLS already filters drafts out.
        _results = results.where((r) => r.published).toList();
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return _ScreenShell(
      title: 'My Results',
      subtitle: 'Published test results ✦',
      icon: Icons.assignment_turned_in_rounded,
      gradientColors: [AppColors.results, AppColors.datesheet],
      body: _loading
          ? Center(child: CircularProgressIndicator(color: AppColors.results))
          : !_tableReady
          ? GlassEmptyState(
              icon: Icons.assignment_turned_in_rounded,
              title: 'Results coming soon',
              subtitle:
                  'Test results will appear here once your '
                  'school starts publishing them.',
              color: AppColors.results,
            )
          : RefreshIndicator(
              color: AppColors.results,
              onRefresh: widget.initialResults != null ? () async {} : _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  compact ? 14 : 16,
                  4,
                  compact ? 14 : 16,
                  28,
                ),
                children: [
                  // Hero summary + subject strength: side by
                  // side on wide screens, stacked on mobile.
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final summary = _summaryCard();
                      final insight = _subjectCard();
                      if (constraints.maxWidth < 900) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            summary,
                            SizedBox(height: compact ? 9 : 12),
                            insight,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: summary),
                          SizedBox(width: compact ? 11 : 14),
                          Expanded(flex: 2, child: insight),
                        ],
                      );
                    },
                  ),
                  SizedBox(height: compact ? 12 : 20),
                  Row(
                    children: [
                      Expanded(
                        child: SectionTitle(
                          text: 'Test by Test',
                          color: AppColors.results,
                        ),
                      ),
                      if (_results.isNotEmpty)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 9 : 10,
                            vertical: compact ? 4 : 5,
                          ),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.results.withOpacity(0.16),
                                AppColors.datesheet.withOpacity(0.10),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(
                              compact ? 16 : 20,
                            ),
                            border: Border.all(
                              color: AppColors.results.withOpacity(0.22),
                            ),
                          ),
                          child: Text(
                            '${_results.length} '
                            '${_results.length == 1 ? 'test' : 'tests'}',
                            style: TextStyle(
                              color: AppColors.results,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: compact ? 9 : 12),
                  if (_results.isEmpty)
                    SectionCard(
                      child: GlassEmptyState(
                        icon: Icons.description_rounded,
                        title: 'No results yet',
                        subtitle:
                            'Published test results will appear '
                            'here, newest first.',
                        color: AppColors.results,
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cols = constraints.maxWidth >= 1080
                            ? 3
                            : constraints.maxWidth >= 680
                            ? 2
                            : 1;
                        final gap = compact ? 9.0 : 12.0;
                        final width =
                            (constraints.maxWidth - gap * (cols - 1)) / cols;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (var i = 0; i < _results.length; i++)
                              SizedBox(
                                width: width,
                                child: StaggeredItem(
                                  index: i,
                                  child: _resultCard(_results[i]),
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

  Widget _summaryCard() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final subjects = _results.map((r) => r.subject).toSet().length;
    var obtained = 0;
    var total = 0;
    for (final r in _results) {
      obtained += r.obtainedMarks;
      total += r.totalMarks;
    }
    return FadeSlideIn(
      child: SoftCard(
        tint: AppColors.results,
        padding: EdgeInsets.fromLTRB(
          compact ? 14 : 16,
          compact ? 12 : 16,
          compact ? 14 : 16,
          compact ? 12 : 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(text: 'Overall Performance', color: AppColors.results),
            SizedBox(height: compact ? 12 : 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final ring = Container(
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
                    size: compact ? 96 : 118,
                    color: AppColors.results,
                    caption: 'Average',
                  ),
                );
                final tiles = Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _kpiTile(
                            icon: Icons.description_rounded,
                            label: 'Tests',
                            valueText: '${_results.length}',
                            color: AppColors.results,
                          ),
                        ),
                        SizedBox(width: compact ? 8 : 10),
                        Expanded(
                          child: _kpiTile(
                            icon: Icons.menu_book_rounded,
                            label: 'Subjects',
                            valueText: '$subjects',
                            color: AppColors.datesheet,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 8 : 10),
                    Row(
                      children: [
                        Expanded(
                          child: _kpiTile(
                            icon: Icons.star_rounded,
                            label: 'Marks scored',
                            valueText: _results.isEmpty
                                ? '0'
                                : '$obtained/$total',
                            color: AppColors.timetable,
                          ),
                        ),
                        SizedBox(width: compact ? 8 : 10),
                        Expanded(
                          child: _kpiTile(
                            icon: Icons.emoji_events_rounded,
                            label: 'Grade',
                            valueText: _results.isEmpty
                                ? '—'
                                : _grade(resultsAveragePercent(_results)),
                            color: AppColors.fees,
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
                      SizedBox(height: compact ? 11 : 14),
                      tiles,
                    ],
                  );
                }
                return Row(
                  children: [
                    ring,
                    SizedBox(width: compact ? 11 : 14),
                    Expanded(child: tiles),
                  ],
                );
              },
            ),
            SizedBox(height: compact ? 11 : 14),
            Text(
              _results.isEmpty
                  ? 'No published results yet. When your teacher '
                        'publishes a test result, it will appear here '
                        'with your percentage.'
                  : '${_results.length} '
                        '${_results.length == 1 ? 'test' : 'tests'} '
                        'published so far. Keep it up — every test '
                        'counts towards your average.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: compact ? 12 : 12.5,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpiTile({
    required IconData icon,
    required String label,
    required String valueText,
    required Color color,
  }) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.fromLTRB(12, compact ? 9 : 11, 12, compact ? 9 : 11),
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
          // Big mark totals scale down, never ellipsise away.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valueText,
              maxLines: 1,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: compact ? 17.5 : 19,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Subject strength: per-subject average bars in subject
  /// colours (display only, derived from the same results).
  Widget _subjectCard() {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final bySubject = <String, List<TestResult>>{};
    for (final r in _results) {
      bySubject.putIfAbsent(r.subject, () => []).add(r);
    }
    final subjects = bySubject.keys.toList()
      ..sort(
        (a, b) => resultsAveragePercent(
          bySubject[b]!,
        ).compareTo(resultsAveragePercent(bySubject[a]!)),
      );
    return FadeSlideIn(
      delay: const Duration(milliseconds: 90),
      child: Container(
        padding: EdgeInsets.fromLTRB(
          compact ? 14 : 18,
          compact ? 12 : 16,
          compact ? 14 : 18,
          compact ? 12 : 16,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.results, AppColors.datesheet],
          ),
          borderRadius: BorderRadius.circular(compact ? 18 : 22),
          boxShadow: [
            BoxShadow(
              color: AppColors.results.withOpacity(compact ? 0.2 : 0.3),
              blurRadius: compact ? 12 : 18,
              offset: Offset(0, compact ? 5 : 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 18 : 22),
          child: Stack(
            children: [
              Positioned(
                top: -40,
                right: -18,
                child: Container(
                  height: 110,
                  width: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.10),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(13),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.24),
                          ),
                        ),
                        child: Icon(
                          Icons.bar_chart_rounded,
                          color: Colors.white,
                          size: compact ? 19 : 21,
                        ),
                      ),
                      SizedBox(width: compact ? 9 : 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Subject Strength',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 14 : 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subjects.isEmpty
                                  ? 'Bars appear with your first result'
                                  : 'Strongest subject first',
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
                    ],
                  ),
                  SizedBox(height: compact ? 11 : 14),
                  if (subjects.isEmpty)
                    Text(
                      'When results are published, each subject '
                      'gets its own colour bar here so you can '
                      'see your strengths at a glance.',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.92),
                        fontSize: compact ? 12 : 12.5,
                        height: 1.45,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  else
                    for (var i = 0; i < subjects.length; i++) ...[
                      if (i > 0) SizedBox(height: compact ? 9 : 12),
                      _subjectBar(subjects[i], bySubject[subjects[i]]!),
                    ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _subjectBar(String subject, List<TestResult> results) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = SubjectColors.of(subject);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(SubjectColors.iconOf(subject), color: Colors.white, size: 14),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                subject,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: compact ? 12 : 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${results.length} ${results.length == 1 ? 'test' : 'tests'}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.85),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        // White track so the subject colour pops on the gradient.
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.22),
            borderRadius: BorderRadius.circular(12),
          ),
          child: AnimatedPercentBar(
            percent: resultsAveragePercent(results),
            color: color,
            height: 8,
          ),
        ),
      ],
    );
  }

  String _grade(double percent) {
    if (percent >= 90) return 'A+';
    if (percent >= 80) return 'A';
    if (percent >= 70) return 'B';
    if (percent >= 60) return 'C';
    if (percent >= 50) return 'D';
    return 'E';
  }

  Widget _resultCard(TestResult result) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = SubjectColors.of(result.subject);
    return SoftCard(
      tint: color,
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 16,
        compact ? 11 : 14,
        compact ? 14 : 16,
        compact ? 11 : 14,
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
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 7 : 8,
                  vertical: compact ? 3 : 4,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Grade ${_grade(result.percent)}',
                  style: TextStyle(
                    color: color,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 9 : 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: compact ? 40 : 44,
                height: compact ? 40 : 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [color, color.withOpacity(0.68)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(compact ? 0.21 : 0.32),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  SubjectColors.iconOf(result.subject),
                  color: Colors.white,
                  size: compact ? 19 : 21,
                ),
              ),
              SizedBox(width: compact ? 10 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      result.testName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 13.5 : 14.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${result.obtainedMarks} / ${result.totalMarks} marks • '
                      '${DateFormat('d MMM yyyy').format(result.testDate)}',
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
              Text(
                '${result.percent.round()}%',
                style: TextStyle(
                  color: color,
                  fontSize: compact ? 17.5 : 19,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 9 : 12),
          AnimatedPercentBar(percent: result.percent, color: color),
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
    final compact = MediaQuery.sizeOf(context).width < 600;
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
                  padding: EdgeInsets.fromLTRB(
                    compact ? 14 : 16,
                    compact ? 11 : 14,
                    compact ? 14 : 16,
                    compact ? 10 : 12,
                  ),
                  child: _gradientHeader(compact),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _gradientHeader(bool compact) {
    return FadeSlideIn(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(compact ? 18 : 24),
          boxShadow: [
            BoxShadow(
              color: gradientColors.first.withOpacity(compact ? 0.18 : 0.28),
              blurRadius: compact ? 13 : 20,
              offset: Offset(0, compact ? 5 : 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 18 : 24),
          child: Stack(
            children: [
              Positioned(top: -46, right: -16, child: _circle(124, 0.10)),
              Positioned(bottom: -56, left: 56, child: _circle(104, 0.07)),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  12,
                  compact ? 11 : 14,
                  compact ? 12 : 14,
                  compact ? 11 : 14,
                ),
                child: Row(
                  children: [
                    PressScale(
                      onTap: () => Get.back(),
                      child: Container(
                        height: compact ? 40 : 44,
                        width: compact ? 40 : 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.16),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.22),
                          ),
                        ),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                          size: compact ? 19 : 21,
                        ),
                      ),
                    ),
                    SizedBox(width: compact ? 10 : 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: compact ? 17.5 : 19,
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
                    SizedBox(width: compact ? 8 : 10),
                    Container(
                      height: compact ? 40 : 46,
                      width: compact ? 40 : 46,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.16),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.22),
                        ),
                      ),
                      child: Icon(
                        icon,
                        color: Colors.white,
                        size: compact ? 20 : 23,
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
