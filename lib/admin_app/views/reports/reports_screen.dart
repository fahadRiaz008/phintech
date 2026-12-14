import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';

import 'report_screens.dart';
import 'reports_common.dart';

/// Admin Reports centre: attendance, fees collection, defaulters
/// and result sheets — live previews with letterhead PDF download.
class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final cards = <_ReportCardData>[
      _ReportCardData(
        title: 'Attendance Report',
        subtitle:
            'Monthly present, absent and leave for a class or the whole school',
        icon: Icons.fact_check_rounded,
        colors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
        chips: const ['Monthly', 'Per student', 'PDF'],
        onTap: () => Get.to(() => const AttendanceReportScreen()),
      ),
      _ReportCardData(
        title: 'Fees Collection',
        subtitle: 'Billed, collected and outstanding with class-wise breakdown',
        icon: Icons.payments_rounded,
        colors: const [Color(0xFF2E9E5B), Color(0xFF1E7A45)],
        chips: const ['Monthly', 'Class-wise', 'PDF'],
        onTap: () => Get.to(() => const FeesReportScreen()),
      ),
      _ReportCardData(
        title: 'Defaulters Report',
        subtitle: 'Students with unpaid or overdue fee vouchers to follow up',
        icon: Icons.warning_amber_rounded,
        colors: const [Color(0xFF8B5CF6), Color(0xFFE5484D)],
        chips: const ['Monthly', 'Follow-up list', 'PDF'],
        onTap: () => Get.to(() => const DefaultersReportScreen()),
      ),
      _ReportCardData(
        title: 'Result Sheet',
        subtitle: 'Ranked marks, grades and class average for any test',
        icon: Icons.emoji_events_rounded,
        colors: const [Color(0xFFDB2777), Color(0xFF9D174D)],
        chips: const ['Per test', 'Ranked', 'PDF'],
        onTap: () => Get.to(() => const ResultSheetScreen()),
      ),
    ];

    return ReportScaffold(
      title: 'Reports',
      subtitle: 'Attendance, fees and results — with PDF download',
      icon: Icons.assessment_rounded,
      gradientColors: const [AppColors.reports, Color(0xFF155E75)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeSlideIn(
            child: GlassSummaryBand(
              title: 'School Reports Centre',
              subtitle: 'Live data, ready to print on school letterhead',
              icon: Icons.summarize_rounded,
              gradientColors: const [AppColors.reports, Color(0xFF155E75)],
              stats: const [
                GlassStat(
                  icon: Icons.description_rounded,
                  label: 'Reports',
                  value: 4,
                ),
                GlassStat(
                  icon: Icons.picture_as_pdf_rounded,
                  label: 'PDF export',
                  value: 4,
                ),
                GlassStat(
                  icon: Icons.bolt_rounded,
                  label: 'Live data',
                  value: 100,
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? 12 : 18),
          const ReportSectionTitle(
            title: 'Choose a report',
            trailing: 'Tap a card to open',
            color: AppColors.reports,
          ),
          SizedBox(height: compact ? 9 : 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width >= 1100
                  ? 4
                  : width >= 640
                  ? 2
                  : width >= 340
                  ? 2
                  : 1;
              final rows = <Widget>[];
              for (var i = 0; i < cards.length; i += columns) {
                final slice = cards.sublist(
                  i,
                  i + columns > cards.length ? cards.length : i + columns,
                );
                if (rows.isNotEmpty)
                  rows.add(SizedBox(height: compact ? 11 : 14));
                rows.add(
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var j = 0; j < slice.length; j++) ...[
                          if (j > 0) SizedBox(width: compact ? 11 : 14),
                          Expanded(
                            child: StaggeredItem(
                              index: i + j,
                              child: _ReportCard(data: slice[j]),
                            ),
                          ),
                        ],
                        for (var j = slice.length; j < columns; j++) ...[
                          SizedBox(width: compact ? 11 : 14),
                          const Expanded(child: SizedBox.shrink()),
                        ],
                      ],
                    ),
                  ),
                );
              }
              return Column(children: rows);
            },
          ),
          SizedBox(height: compact ? 12 : 18),
          FadeSlideIn(
            delay: const Duration(milliseconds: 320),
            child: SoftCard(
              tint: AppColors.reports,
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 18,
                compact ? 12 : 16,
                compact ? 14 : 18,
                compact ? 12 : 16,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.reports.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.picture_as_pdf_rounded,
                      color: AppColors.reports,
                      size: compact ? 19 : 22,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Print-ready PDFs',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 13.5 : 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Every report downloads as an A4 PDF on the '
                          'Phintech school letterhead, with totals and '
                          'page numbers — ready to print, save or share.',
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
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportCardData {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final List<String> chips;
  final VoidCallback onTap;

  const _ReportCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.chips,
    required this.onTap,
  });
}

class _ReportCard extends StatelessWidget {
  final _ReportCardData data;

  const _ReportCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final color = data.colors.first;
    return PressScale(
      onTap: data.onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, color.withOpacity(0.05)],
          ),
          borderRadius: BorderRadius.circular(compact ? 18 : 24),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.10),
              blurRadius: compact ? 12 : 18,
              offset: Offset(0, compact ? 5 : 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 18 : 24),
          child: Stack(
            children: [
              Positioned(
                top: -34,
                right: -20,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withOpacity(0.08),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 14 : 16,
                  compact ? 12 : 16,
                  compact ? 14 : 16,
                  compact ? 11 : 14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: compact ? 42 : 48,
                          height: compact ? 42 : 48,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: data.colors,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(compact ? 0.23 : 0.35),
                                blurRadius: compact ? 9 : 14,
                                offset: Offset(0, compact ? 4 : 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            data.icon,
                            color: Colors.white,
                            size: compact ? 20 : 25,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.10),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.arrow_outward_rounded,
                            color: color,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 10 : 13),
                    Text(
                      data.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 14.5 : 15.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      data.subtitle,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: compact ? 9 : 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final chip in data.chips)
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 7 : 8,
                              vertical: compact ? 3 : 4,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.10),
                              borderRadius: BorderRadius.circular(
                                compact ? 16 : 20,
                              ),
                            ),
                            child: Text(
                              chip,
                              style: TextStyle(
                                color: color,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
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
}
