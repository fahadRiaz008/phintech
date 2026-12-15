import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/report_pdf.dart';
import 'package:phintech/widgets/reports_data.dart';
import 'package:phintech/widgets/web_layout.dart';

import 'reports_common.dart';

/// The four Admin report screens. Each loads live Supabase data
/// through [ReportsData], shows an animated on-screen preview and
/// downloads a letterhead PDF. Loader callbacks are injectable so
/// widget tests can render the screens with sample data.

typedef ClassesLoader = Future<List<ClassInfo>> Function();
typedef PdfShare = Future<void> Function(Uint8List bytes, String filename);

Future<void> _defaultShare(Uint8List bytes, String filename) =>
    shareReportPdf(bytes: bytes, filename: filename);

/// Filter row: side by side on wide screens, stacked on phones.
Widget _filterRow(bool compact, List<Widget> filters) {
  return LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < 560) {
        return Column(
          children: [
            for (var i = 0; i < filters.length; i++) ...[
              if (i > 0) SizedBox(height: compact ? 9 : 12),
              filters[i],
            ],
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < filters.length; i++) ...[
            if (i > 0) SizedBox(width: compact ? 11 : 14),
            Expanded(child: filters[i]),
          ],
        ],
      );
    },
  );
}

List<DropdownMenuItem<DateTime>> _monthItems() => [
  for (final month in recentMonths())
    DropdownMenuItem(
      value: month,
      child: Text(monthLabel(month), overflow: TextOverflow.ellipsis),
    ),
];

/// Download button right-aligned at a sensible width on web,
/// full width on mobile.
Widget _downloadRow(Widget button) {
  return LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth < kWebBreakpoint) return button;
      return Align(
        alignment: Alignment.centerRight,
        child: SizedBox(width: 340, child: button),
      );
    },
  );
}

// ==================================================================
// Attendance Report
// ==================================================================

class AttendanceReportScreen extends StatefulWidget {
  final ClassesLoader? classesLoader;
  final Future<AttendanceReportData> Function({
    ClassInfo? cls,
    required DateTime month,
  })?
  reportLoader;
  final PdfShare? pdfShare;

  const AttendanceReportScreen({
    super.key,
    this.classesLoader,
    this.reportLoader,
    this.pdfShare,
  });

  @override
  State<AttendanceReportScreen> createState() => _AttendanceReportScreenState();
}

class _AttendanceReportScreenState extends State<AttendanceReportScreen> {
  static Color get _color => AppColors.attendance;
  static const _gradient = [Color(0xFF1D4ED8), Color(0xFF1E3A8A)];

  List<ClassInfo> _classes = const [];
  ClassInfo? _selectedClass; // null = whole school
  DateTime _month = monthStart(DateTime.now());
  AttendanceReportData? _data;
  bool _loading = true;
  bool _downloading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final classes = await (widget.classesLoader ?? ReportsData.classes)();
      final data = await (widget.reportLoader ?? ReportsData.attendanceReport)(
        cls: _selectedClass,
        month: _month,
      );
      if (!mounted) return;
      setState(() {
        _classes = classes;
        _data = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
            'The attendance report could not be loaded. '
            'Please check your internet connection and try again.';
      });
    }
  }

  Future<void> _download() async {
    final data = _data;
    if (data == null) return;
    setState(() => _downloading = true);
    await downloadReportPdf(
      build: () => buildAttendanceReportPdf(data),
      filename: reportPdfFilename('Attendance Report', [
        data.scopeLabel,
        data.monthLabel,
      ]),
      share: (bytes, filename) =>
          (widget.pdfShare ?? _defaultShare)(bytes as Uint8List, filename),
    );
    if (mounted) setState(() => _downloading = false);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return ReportScaffold(
      title: 'Attendance Report',
      subtitle: 'Monthly attendance with PDF download',
      icon: Icons.fact_check_rounded,
      gradientColors: _gradient,
      // Summary-card rule: fixed below the header on
      // mobile/tablet (<1024); scrolls with the filters and
      // preview below on web (>=1024) — see ReportScaffold.
      summary: (!_loading && _error == null && _data != null)
          ? _summaryCard(_data!)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _filterRow(compact, [
            ReportFilterDropdown<ClassInfo?>(
              label: 'Class',
              icon: Icons.groups_rounded,
              color: _color,
              value: _selectedClass,
              items: [
                const DropdownMenuItem<ClassInfo?>(
                  value: null,
                  child: Text('Whole School'),
                ),
                for (final cls in _classes)
                  DropdownMenuItem<ClassInfo?>(
                    value: cls,
                    child: Text(cls.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) {
                setState(() => _selectedClass = value);
                _load();
              },
            ),
            ReportFilterDropdown<DateTime>(
              label: 'Month',
              icon: Icons.calendar_month_rounded,
              color: _color,
              value: _month,
              items: _monthItems(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _month = value);
                _load();
              },
            ),
          ]),
          SizedBox(height: compact ? 12 : 16),
          if (_loading)
            ReportLoading(message: 'Loading attendance...', color: _color)
          else if (_error != null)
            ReportError(message: _error!, onRetry: _load)
          else if (_data != null)
            _preview(_data!),
        ],
      ),
    );
  }

  /// Summary band handed to [ReportScaffold.summary]: the
  /// attendance ring card. Stacked on phones (fixed below the
  /// header there), a horizontal band at wide widths so it
  /// uses the full web width instead of stretching empty.
  Widget _summaryCard(AttendanceReportData data) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final ring = PercentRing(
      percent: data.overallPercent,
      size: 128,
      color: _color,
      caption: 'attendance',
    );
    Widget heading({required bool centered}) => Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          '${data.scopeLabel} • ${data.monthLabel}',
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: compact ? 13.5 : 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '${data.schoolDays} school day${data.schoolDays == 1 ? '' : 's'} marked • '
          '${data.rows.length} student${data.rows.length == 1 ? '' : 's'}',
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
    final stats = Row(
      children: [
        _miniStat('Present', data.totalPresent, AppColors.fees),
        _miniStat('Absent', data.totalAbsent, AppColors.notification),
        _miniStat('Leave', data.totalLeave, AppColors.leave),
      ],
    );
    return SoftCard(
      key: const ValueKey('attendance-report-summary'),
      tint: _color,
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 18,
        compact ? 12 : 16,
        compact ? 14 : 18,
        compact ? 12 : 16,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 760) {
            return Row(
              children: [
                ring,
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heading(centered: false),
                      SizedBox(height: compact ? 11 : 14),
                      stats,
                    ],
                  ),
                ),
              ],
            );
          }
          return Column(
            children: [
              ring,
              SizedBox(height: compact ? 9 : 12),
              heading(centered: true),
              SizedBox(height: compact ? 11 : 14),
              stats,
            ],
          );
        },
      ),
    );
  }

  Widget _preview(AttendanceReportData data) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final table = SoftCard(
      tint: _color,
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 16,
        compact ? 12 : 16,
        compact ? 14 : 16,
        compact ? 8 : 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportSectionTitle(
            title: 'Student-wise attendance',
            trailing: '${data.rows.length} students',
            color: _color,
          ),
          const SizedBox(height: 8),
          if (data.rows.isEmpty)
            GlassEmptyState(
              icon: Icons.groups_rounded,
              title: 'No students found',
              subtitle:
                  'Admit students into this class and their monthly '
                  'attendance will appear here.',
              color: _color,
            )
          else if (data.totalMarked == 0)
            GlassEmptyState(
              icon: Icons.fact_check_rounded,
              title: 'No attendance marked yet',
              subtitle:
                  'No attendance was marked for ${data.scopeLabel} in '
                  '${data.monthLabel}. The PDF will still download '
                  'with a no-records note.',
              color: _color,
            )
          else
            for (var i = 0; i < data.rows.length; i++)
              StaggeredItem(
                index: i,
                child: _attendanceRow(
                  data.rows[i],
                  showClass: data.scopeLabel == 'Whole School',
                ),
              ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        table,
        SizedBox(height: compact ? 12 : 16),
        _downloadRow(
          DownloadPdfButton(
            busy: _downloading,
            gradientColors: _gradient,
            onTap: _download,
          ),
        ),
      ],
    );
  }

  Widget _miniStat(String label, int value, Color color) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: EdgeInsets.symmetric(vertical: compact ? 8 : 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.09),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: CountUpText(
                value: value,
                style: TextStyle(
                  color: color,
                  fontSize: compact ? 15.5 : 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _attendanceRow(StudentAttendanceRow row, {required bool showClass}) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final percentColor = row.percent >= 85
        ? AppColors.fees
        : row.percent >= 65
        ? AppColors.leave
        : AppColors.notification;
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 8 : 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          StudentAvatar(student: row.student, size: 40, color: _color),
          SizedBox(width: compact ? 9 : 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.student.name.isEmpty ? 'Student' : row.student.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 12.5 : 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (showClass && row.student.className.isNotEmpty)
                      row.student.className,
                    if (row.student.roll.isNotEmpty) 'Roll ${row.student.roll}',
                    'P ${row.present} • A ${row.absent} • L ${row.leave}',
                  ].join('  •  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                AnimatedPercentBar(
                  percent: row.percent,
                  color: percentColor,
                  height: 7,
                ),
              ],
            ),
          ),
          SizedBox(width: compact ? 10 : 12),
          Text(
            row.marked == 0 ? '-' : '${row.percent.round()}%',
            style: TextStyle(
              color: percentColor,
              fontSize: compact ? 14 : 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// Fees Collection Report
// ==================================================================

class FeesReportScreen extends StatefulWidget {
  final Future<FeesReportData> Function(String month)? reportLoader;
  final PdfShare? pdfShare;

  const FeesReportScreen({super.key, this.reportLoader, this.pdfShare});

  @override
  State<FeesReportScreen> createState() => _FeesReportScreenState();
}

class _FeesReportScreenState extends State<FeesReportScreen> {
  static Color get _color => AppColors.fees;
  static const _gradient = [Color(0xFF15803D), Color(0xFF1E7A45)];

  DateTime _month = monthStart(DateTime.now());
  FeesReportData? _data;
  bool _loading = true;
  bool _downloading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await (widget.reportLoader ?? ReportsData.feesReport)(
        monthLabel(_month),
      );
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
            'The fees report could not be loaded. '
            'Please check your internet connection and try again.';
      });
    }
  }

  Future<void> _download() async {
    final data = _data;
    if (data == null) return;
    setState(() => _downloading = true);
    await downloadReportPdf(
      build: () => buildFeesReportPdf(data),
      filename: reportPdfFilename('Fees Collection Report', [data.monthLabel]),
      share: (bytes, filename) =>
          (widget.pdfShare ?? _defaultShare)(bytes as Uint8List, filename),
    );
    if (mounted) setState(() => _downloading = false);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return ReportScaffold(
      title: 'Fees Collection Report',
      subtitle: 'Monthly collection with PDF download',
      icon: Icons.payments_rounded,
      gradientColors: _gradient,
      // Summary-card rule: fixed below the header on
      // mobile/tablet (<1024); scrolls with the filters and
      // preview below on web (>=1024) — see ReportScaffold.
      summary: (!_loading && _error == null && _data != null)
          ? _summaryBand(_data!)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _filterRow(compact, [
            ReportFilterDropdown<DateTime>(
              label: 'Month',
              icon: Icons.calendar_month_rounded,
              color: _color,
              value: _month,
              items: _monthItems(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _month = value);
                _load();
              },
            ),
          ]),
          SizedBox(height: compact ? 12 : 16),
          if (_loading)
            ReportLoading(message: 'Loading fees...', color: _color)
          else if (_error != null)
            ReportError(message: _error!, onRetry: _load)
          else if (_data != null)
            _preview(_data!),
        ],
      ),
    );
  }

  /// KPI band handed to [ReportScaffold.summary]: fixed below
  /// the header on mobile/tablet, scrolls with the class-wise
  /// preview and PDF button on web.
  Widget _summaryBand(FeesReportData data) {
    return KpiGrid(
      key: const ValueKey('fees-report-summary'),
      tiles: [
        ReportKpiTile(
          icon: Icons.receipt_long_rounded,
          label: 'Total billed',
          color: AppColors.primary,
          value: MoneyCountUp(amount: data.billed),
        ),
        ReportKpiTile(
          icon: Icons.check_circle_rounded,
          label: 'Collected (${data.paidCount} paid)',
          color: _color,
          value: MoneyCountUp(amount: data.collected),
        ),
        ReportKpiTile(
          icon: Icons.schedule_rounded,
          label: 'Outstanding (${data.unpaidCount} unpaid)',
          color: AppColors.unpaid,
          value: MoneyCountUp(amount: data.outstanding),
        ),
        ReportKpiTile(
          icon: Icons.pie_chart_rounded,
          label: 'Collection rate',
          color: AppColors.calendar,
          value: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: data.collectionPercent),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) =>
                Text('${value.toStringAsFixed(1)}%', style: kKpiValueStyle),
          ),
        ),
      ],
    );
  }

  Widget _preview(FeesReportData data) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SoftCard(
          tint: _color,
          padding: EdgeInsets.fromLTRB(
            compact ? 14 : 16,
            compact ? 12 : 16,
            compact ? 14 : 16,
            compact ? 8 : 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReportSectionTitle(
                title: 'Class-wise collection',
                trailing: data.monthLabel,
                color: _color,
              ),
              SizedBox(height: compact ? 8 : 10),
              // Overall collection bar.
              Row(
                children: [
                  Text(
                    'Overall',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 12 : 12.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: compact ? 10 : 12),
                  Expanded(
                    child: AnimatedPercentBar(
                      percent: data.collectionPercent,
                      color: _color,
                      height: 11,
                    ),
                  ),
                  SizedBox(width: compact ? 10 : 12),
                  Text(
                    '${data.collectionPercent.round()}%',
                    style: TextStyle(
                      color: _color,
                      fontSize: compact ? 13.5 : 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (data.isEmpty)
                GlassEmptyState(
                  icon: Icons.payments_rounded,
                  title: 'No vouchers issued',
                  subtitle:
                      'No fee vouchers were issued for ${data.monthLabel}. '
                      'Generate bills from the Fees screen first.',
                  color: _color,
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoCol = constraints.maxWidth >= 820;
                    if (!twoCol) {
                      return Column(
                        children: [
                          for (var i = 0; i < data.byClass.length; i++)
                            StaggeredItem(
                              index: i,
                              child: _classRow(data.byClass[i]),
                            ),
                        ],
                      );
                    }
                    final half = (data.byClass.length + 1) ~/ 2;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              for (var i = 0; i < half; i++)
                                StaggeredItem(
                                  index: i,
                                  child: _classRow(data.byClass[i]),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          child: Column(
                            children: [
                              for (var i = half; i < data.byClass.length; i++)
                                StaggeredItem(
                                  index: i,
                                  child: _classRow(data.byClass[i]),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
        SizedBox(height: compact ? 12 : 16),
        _downloadRow(
          DownloadPdfButton(
            busy: _downloading,
            gradientColors: _gradient,
            onTap: _download,
          ),
        ),
      ],
    );
  }

  Widget _classRow(ClassFeeBreakdown row) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 9 : 11),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  row.className.isEmpty ? 'No class' : row.className,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 12.5 : 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              SizedBox(width: compact ? 8 : 10),
              Text(
                '${row.collectionPercent.round()}%',
                style: TextStyle(
                  color: _color,
                  fontSize: compact ? 13.5 : 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          AnimatedPercentBar(
            percent: row.collectionPercent,
            color: _color,
            height: 8,
          ),
          const SizedBox(height: 6),
          Text(
            '${moneyRs(row.collected)} collected of ${moneyRs(row.billed)} • '
            '${row.paidCount} paid • ${row.unpaidCount} unpaid • '
            '${moneyRs(row.outstanding)} outstanding',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// Defaulters Report
// ==================================================================

class DefaultersReportScreen extends StatefulWidget {
  final Future<DefaultersReportData> Function(String month)? reportLoader;
  final PdfShare? pdfShare;

  const DefaultersReportScreen({super.key, this.reportLoader, this.pdfShare});

  @override
  State<DefaultersReportScreen> createState() => _DefaultersReportScreenState();
}

class _DefaultersReportScreenState extends State<DefaultersReportScreen> {
  static Color get _color => AppColors.notification;
  static const _gradient = [Color(0xFF881337), Color(0xFFE5484D)];

  DateTime _month = monthStart(DateTime.now());
  DefaultersReportData? _data;
  bool _loading = true;
  bool _downloading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await (widget.reportLoader ?? ReportsData.defaultersReport)(
        monthLabel(_month),
      );
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
            'The defaulters report could not be loaded. '
            'Please check your internet connection and try again.';
      });
    }
  }

  Future<void> _download() async {
    final data = _data;
    if (data == null) return;
    setState(() => _downloading = true);
    await downloadReportPdf(
      build: () => buildDefaultersReportPdf(data),
      filename: reportPdfFilename('Defaulters Report', [data.monthLabel]),
      share: (bytes, filename) =>
          (widget.pdfShare ?? _defaultShare)(bytes as Uint8List, filename),
    );
    if (mounted) setState(() => _downloading = false);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return ReportScaffold(
      title: 'Defaulters Report',
      subtitle: 'Unpaid and overdue fees with PDF download',
      icon: Icons.warning_amber_rounded,
      gradientColors: _gradient,
      // Summary-card rule: fixed below the header on
      // mobile/tablet (<1024); scrolls with the filters and
      // preview below on web (>=1024) — see ReportScaffold.
      summary: (!_loading && _error == null && _data != null)
          ? _summaryBand(_data!)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _filterRow(compact, [
            ReportFilterDropdown<DateTime>(
              label: 'Month',
              icon: Icons.calendar_month_rounded,
              color: _color,
              value: _month,
              items: _monthItems(),
              onChanged: (value) {
                if (value == null) return;
                setState(() => _month = value);
                _load();
              },
            ),
          ]),
          SizedBox(height: compact ? 12 : 16),
          if (_loading)
            ReportLoading(message: 'Loading defaulters...', color: _color)
          else if (_error != null)
            ReportError(message: _error!, onRetry: _load)
          else if (_data != null)
            _preview(_data!),
        ],
      ),
    );
  }

  /// KPI band handed to [ReportScaffold.summary]: fixed below
  /// the header on mobile/tablet, scrolls with the follow-up
  /// list and PDF button on web.
  Widget _summaryBand(DefaultersReportData data) {
    return KpiGrid(
      key: const ValueKey('defaulters-report-summary'),
      tiles: [
        ReportKpiTile(
          icon: Icons.account_balance_wallet_rounded,
          label: 'Total outstanding',
          color: _color,
          value: MoneyCountUp(amount: data.totalOutstanding),
        ),
        ReportKpiTile(
          icon: Icons.people_rounded,
          label: 'Defaulters',
          color: AppColors.unpaid,
          value: CountUpText(value: data.rows.length, style: kKpiValueStyle),
        ),
        ReportKpiTile(
          icon: Icons.warning_amber_rounded,
          label: 'Overdue vouchers',
          color: _color,
          value: CountUpText(value: data.overdueCount, style: kKpiValueStyle),
        ),
        ReportKpiTile(
          icon: Icons.schedule_rounded,
          label: 'Unpaid (not overdue)',
          color: AppColors.calendar,
          value: CountUpText(
            value: data.rows.length - data.overdueCount,
            style: kKpiValueStyle,
          ),
        ),
      ],
    );
  }

  Widget _preview(DefaultersReportData data) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SoftCard(
          tint: _color,
          padding: EdgeInsets.fromLTRB(
            compact ? 14 : 16,
            compact ? 12 : 16,
            compact ? 14 : 16,
            compact ? 8 : 10,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ReportSectionTitle(
                title: 'Students to follow up',
                trailing: data.monthLabel,
                color: _color,
              ),
              const SizedBox(height: 8),
              if (data.isEmpty)
                GlassEmptyState(
                  icon: Icons.celebration_rounded,
                  title: 'No defaulters',
                  subtitle:
                      'Every voucher issued for ${data.monthLabel} is '
                      'paid. The PDF will still download with this note.',
                  color: AppColors.fees,
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    final twoCol = constraints.maxWidth >= 900;
                    if (!twoCol) {
                      return Column(
                        children: [
                          for (var i = 0; i < data.rows.length; i++)
                            StaggeredItem(
                              index: i,
                              child: _defaulterRow(data.rows[i]),
                            ),
                        ],
                      );
                    }
                    final half = (data.rows.length + 1) ~/ 2;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              for (var i = 0; i < half; i++)
                                StaggeredItem(
                                  index: i,
                                  child: _defaulterRow(data.rows[i]),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 28),
                        Expanded(
                          child: Column(
                            children: [
                              for (var i = half; i < data.rows.length; i++)
                                StaggeredItem(
                                  index: i,
                                  child: _defaulterRow(data.rows[i]),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
        SizedBox(height: compact ? 12 : 16),
        _downloadRow(
          DownloadPdfButton(
            busy: _downloading,
            gradientColors: _gradient,
            onTap: _download,
          ),
        ),
      ],
    );
  }

  Widget _defaulterRow(FeeVoucherRow row) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final statusColor = voucherStatusColor(row.status);
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 9 : 11),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  bandShade(Color.lerp(statusColor, Colors.white, 0.25)!),
                  bandShade(statusColor),
                ],
              ),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),
          SizedBox(width: compact ? 9 : 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.studentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 12.5 : 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (row.className.isNotEmpty) row.className,
                    if (row.roll.isNotEmpty) 'Roll ${row.roll}',
                    if (row.dueDate != null)
                      'Due ${DateFormat('d MMM').format(row.dueDate!)}',
                  ].join('  •  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: compact ? 8 : 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                moneyRs(row.total),
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: compact ? 12.5 : 13.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              ReportStatusPill(label: row.statusLabel, color: statusColor),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// Result Sheet
// ==================================================================

class ResultSheetScreen extends StatefulWidget {
  final ClassesLoader? classesLoader;
  final Future<List<ClassTest>> Function(String classId)? testsLoader;
  final Future<ResultSheetData> Function({
    required ClassInfo cls,
    required ClassTest test,
  })?
  sheetLoader;
  final PdfShare? pdfShare;

  const ResultSheetScreen({
    super.key,
    this.classesLoader,
    this.testsLoader,
    this.sheetLoader,
    this.pdfShare,
  });

  @override
  State<ResultSheetScreen> createState() => _ResultSheetScreenState();
}

class _ResultSheetScreenState extends State<ResultSheetScreen> {
  static Color get _color => AppColors.results;
  static const _gradient = [Color(0xFF881337), Color(0xFF5F0F27)];

  List<ClassInfo> _classes = const [];
  ClassInfo? _selectedClass;
  List<ClassTest> _tests = const [];
  ClassTest? _selectedTest;
  ResultSheetData? _data;
  bool _loading = true;
  bool _downloading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final classes = await (widget.classesLoader ?? ReportsData.classes)();
      if (!mounted) return;
      setState(() {
        _classes = classes;
        _selectedClass = classes.isEmpty ? null : classes.first;
      });
      await _loadTests();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
            'Classes could not be loaded. '
            'Please check your internet connection and try again.';
      });
    }
  }

  Future<void> _loadTests() async {
    final cls = _selectedClass;
    if (cls == null) {
      setState(() {
        _tests = const [];
        _selectedTest = null;
        _data = null;
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tests = await (widget.testsLoader ?? ReportsData.testsForClass)(
        cls.id,
      );
      if (!mounted) return;
      setState(() {
        _tests = tests;
        _selectedTest = tests.isEmpty ? null : tests.first;
      });
      await _loadSheet();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
            'Tests for ${cls.name} could not be loaded. '
            'Please try again.';
      });
    }
  }

  Future<void> _loadSheet() async {
    final cls = _selectedClass;
    final test = _selectedTest;
    if (cls == null || test == null) {
      setState(() {
        _data = null;
        _loading = false;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await (widget.sheetLoader ?? ReportsData.resultSheet)(
        cls: cls,
        test: test,
      );
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error =
            'The result sheet could not be loaded. '
            'Please try again.';
      });
    }
  }

  Future<void> _download() async {
    final data = _data;
    if (data == null) return;
    setState(() => _downloading = true);
    await downloadReportPdf(
      build: () => buildResultSheetPdf(data),
      filename: reportPdfFilename('Result Sheet', [
        data.className,
        data.subject,
        data.testName,
      ]),
      share: (bytes, filename) =>
          (widget.pdfShare ?? _defaultShare)(bytes as Uint8List, filename),
    );
    if (mounted) setState(() => _downloading = false);
  }

  String _testLabel(ClassTest test) =>
      '${test.subject} • ${test.testName} • '
      '${DateFormat('d MMM yyyy').format(test.testDate)}';

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return ReportScaffold(
      title: 'Result Sheet',
      subtitle: 'Ranked test results with PDF download',
      icon: Icons.emoji_events_rounded,
      gradientColors: _gradient,
      // Summary-card rule: fixed below the header on
      // mobile/tablet (<1024); scrolls with the filters and
      // preview below on web (>=1024) — see ReportScaffold.
      summary: (!_loading && _error == null && _data != null)
          ? _summaryCard(_data!)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _filterRow(compact, [
            ReportFilterDropdown<ClassInfo>(
              label: 'Class',
              icon: Icons.groups_rounded,
              color: _color,
              value: _selectedClass,
              items: [
                for (final cls in _classes)
                  DropdownMenuItem<ClassInfo>(
                    value: cls,
                    child: Text(cls.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _selectedClass = value);
                _loadTests();
              },
            ),
            ReportFilterDropdown<ClassTest>(
              label: 'Test',
              icon: Icons.assignment_rounded,
              color: _color,
              value: _selectedTest,
              items: [
                for (final test in _tests)
                  DropdownMenuItem<ClassTest>(
                    value: test,
                    child: Text(
                      _testLabel(test),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() => _selectedTest = value);
                _loadSheet();
              },
            ),
          ]),
          SizedBox(height: compact ? 12 : 16),
          if (_loading)
            ReportLoading(message: 'Loading result sheet...', color: _color)
          else if (_error != null)
            ReportError(message: _error!, onRetry: _loadClasses)
          else if (_selectedClass == null)
            SoftCard(
              tint: _color,
              child: GlassEmptyState(
                icon: Icons.groups_rounded,
                title: 'No classes yet',
                subtitle: 'Classes will appear here once they are set up.',
                color: _color,
              ),
            )
          else if (_selectedTest == null)
            SoftCard(
              tint: _color,
              child: GlassEmptyState(
                icon: Icons.assignment_rounded,
                title: 'No tests for ${_selectedClass!.name} yet',
                subtitle:
                    'When a teacher enters test results for this class, '
                    'the ranked result sheet will appear here.',
                color: _color,
              ),
            )
          else if (_data != null)
            _preview(_data!),
        ],
      ),
    );
  }

  /// Summary band handed to [ReportScaffold.summary]: the
  /// class-average ring card with the topper strip. Stacked on
  /// phones (fixed below the header there), a horizontal band
  /// at wide widths so it uses the full web width instead of
  /// stretching empty.
  Widget _summaryCard(ResultSheetData data) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final topper = data.topper;
    final ring = PercentRing(
      percent: data.averagePercent,
      size: 122,
      color: _color,
      caption: 'class average',
    );
    Widget info({required bool centered}) => Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          '${data.className} • ${data.subject}',
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: compact ? 13.5 : 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '${data.testName} • '
          '${DateFormat('d MMM yyyy').format(data.testDate)} • '
          'Total ${data.totalMarks} marks',
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: compact ? 8 : 10),
        ReportStatusPill(
          label: data.published ? 'PUBLISHED' : 'DRAFT',
          color: data.published ? AppColors.fees : AppColors.draft,
        ),
      ],
    );
    final Widget? topperCard = topper == null
        ? null
        : Container(
            padding: EdgeInsets.fromLTRB(
              compact ? 12 : 14,
              compact ? 10 : 12,
              compact ? 12 : 14,
              compact ? 10 : 12,
            ),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFD4AF37), Color(0xFFB8860B)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(
                    0xFFD4AF37,
                  ).withOpacity(compact ? 0.23 : 0.35),
                  blurRadius: compact ? 9 : 14,
                  offset: Offset(0, compact ? 4 : 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: compact ? 21 : 26,
                ),
                SizedBox(width: compact ? 9 : 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TOPPER',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        topper.student.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: compact ? 13.5 : 14.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${topper.obtainedMarks}/${topper.totalMarks}',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: compact ? 14 : 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          );
    return SoftCard(
      key: const ValueKey('result-sheet-summary'),
      tint: _color,
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 18,
        compact ? 12 : 16,
        compact ? 14 : 18,
        compact ? 12 : 16,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 760) {
            return Row(
              children: [
                ring,
                const SizedBox(width: 24),
                Expanded(child: info(centered: false)),
                if (topperCard != null) ...[
                  const SizedBox(width: 24),
                  Expanded(child: topperCard),
                ],
              ],
            );
          }
          return Column(
            children: [
              ring,
              SizedBox(height: compact ? 9 : 12),
              info(centered: true),
              if (topperCard != null) ...[
                SizedBox(height: compact ? 11 : 14),
                topperCard,
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _preview(ResultSheetData data) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final table = SoftCard(
      tint: _color,
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 16,
        compact ? 12 : 16,
        compact ? 14 : 16,
        compact ? 8 : 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReportSectionTitle(
            title: 'Ranked results',
            trailing: '${data.rows.length} students',
            color: _color,
          ),
          const SizedBox(height: 8),
          if (data.isEmpty)
            GlassEmptyState(
              icon: Icons.assignment_rounded,
              title: 'No results recorded',
              subtitle: 'No student has marks for this test yet.',
              color: _color,
            )
          else
            for (var i = 0; i < data.rows.length; i++)
              StaggeredItem(index: i, child: _resultRow(data.rows[i])),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        table,
        SizedBox(height: compact ? 12 : 16),
        _downloadRow(
          DownloadPdfButton(
            busy: _downloading,
            enabled: !data.isEmpty,
            gradientColors: _gradient,
            onTap: _download,
          ),
        ),
      ],
    );
  }

  Widget _resultRow(ResultSheetRow row) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final medal = row.rank == 1
        ? const Color(0xFFD4AF37)
        : row.rank == 2
        ? const Color(0xFF94A3B8)
        : row.rank == 3
        ? const Color(0xFF8C6239)
        : AppColors.textSecondary;
    final subjectColor = SubjectColors.of(_data?.subject ?? '');
    return Container(
      padding: EdgeInsets.symmetric(vertical: compact ? 8 : 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: medal.withOpacity(0.14),
              shape: BoxShape.circle,
              border: Border.all(color: medal.withOpacity(0.35)),
            ),
            alignment: Alignment.center,
            child: Text(
              '${row.rank}',
              style: TextStyle(
                color: medal,
                fontSize: compact ? 12 : 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          SizedBox(width: compact ? 9 : 11),
          StudentAvatar(student: row.student, size: 40, color: subjectColor),
          SizedBox(width: compact ? 9 : 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.student.name.isEmpty ? 'Student' : row.student.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 12.5 : 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (row.student.roll.isNotEmpty) 'Roll ${row.student.roll}',
                    '${row.obtainedMarks} of ${row.totalMarks} marks',
                  ].join('  •  '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 7),
                AnimatedPercentBar(
                  percent: row.percent,
                  color: subjectColor,
                  height: 7,
                ),
              ],
            ),
          ),
          SizedBox(width: compact ? 10 : 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${row.percent.round()}%',
                style: TextStyle(
                  color: subjectColor,
                  fontSize: compact ? 14 : 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              ReportStatusPill(label: row.grade, color: subjectColor),
            ],
          ),
        ],
      ),
    );
  }
}
