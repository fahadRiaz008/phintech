import 'package:flutter/material.dart';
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
    if (widget.initialResults != null ||
        widget.initialTableReady != null) {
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
    return AttendanceScaffold(
      title: 'My Results',
      subtitle: 'Published test results ✦',
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.results,
              ),
            )
          : !_tableReady
              ? const GlassEmptyState(
                  icon: Icons.assignment_turned_in_rounded,
                  title: 'Results coming soon',
                  subtitle:
                      'Test results will appear here once your '
                      'school starts publishing them.',
                  color: AppColors.results,
                )
              : RefreshIndicator(
                  color: AppColors.results,
                  onRefresh: widget.initialResults != null
                      ? () async {}
                      : _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                    children: [
                      FadeSlideIn(
                        child: SectionCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SectionTitle(
                                text: 'Overall Performance',
                                color: AppColors.results,
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  PercentRing(
                                    percent:
                                        resultsAveragePercent(_results),
                                    size: 116,
                                    color: AppColors.results,
                                    caption: 'Average',
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: Text(
                                      _results.isEmpty
                                          ? 'No published results yet. '
                                              'When your teacher publishes '
                                              'a test result, it will '
                                              'appear here with your '
                                              'percentage.'
                                          : '${_results.length} '
                                              '${_results.length == 1 ? 'test' : 'tests'} '
                                              'published so far. Keep it '
                                              'up — every test counts '
                                              'towards your average.',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13,
                                        height: 1.5,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      const SectionTitle(
                        text: 'Test by Test',
                        color: AppColors.results,
                      ),
                      const SizedBox(height: 10),
                      if (_results.isEmpty)
                        const SectionCard(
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
                        for (var i = 0; i < _results.length; i++)
                          StaggeredItem(
                            index: i,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _resultCard(_results[i]),
                            ),
                          ),
                    ],
                  ),
                ),
    );
  }

  Widget _resultCard(TestResult result) {
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.results, AppColors.datesheet],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.results.withOpacity(0.28),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.description_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${result.subject} • ${result.testName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      DateFormat('d MMM yyyy').format(result.testDate),
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${result.percent.round()}%',
                    style: const TextStyle(
                      color: AppColors.results,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${result.obtainedMarks} / ${result.totalMarks}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 11),
          AnimatedPercentBar(
            percent: result.percent,
            color: AppColors.results,
          ),
        ],
      ),
    );
  }
}
