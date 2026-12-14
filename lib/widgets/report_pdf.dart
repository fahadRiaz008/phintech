import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/reports_data.dart';

/// Shared PDF builder for Admin reports, on the same school
/// letterhead as the student fee bill (fee_bill_pdf.dart): logo +
/// PHINTECH band, report title, generated date, filter summary,
/// KPI summary strip, then a zebra-striped table that flows over
/// as many A4 pages as needed with page numbers in the footer.
/// Poppins is embedded the same way as the fee bill so names with
/// non-English characters render correctly.

const _indigo = PdfColor.fromInt(0xFF5B5FEF);
const _indigoDark = PdfColor.fromInt(0xFF474BC7);
const _ink = PdfColor.fromInt(0xFF171A2C);
const _grey = PdfColor.fromInt(0xFF858A9A);
const _line = PdfColor.fromInt(0xFFE9EAF1);
const _tint = PdfColor.fromInt(0xFFF0F1FE);
const _zebra = PdfColor.fromInt(0xFFF7F8FC);

class ReportPdfColumn {
  final String label;

  /// Relative width share of the table.
  final double flex;
  final pw.TextAlign align;

  const ReportPdfColumn(
    this.label, {
    this.flex = 1,
    this.align = pw.TextAlign.left,
  });

  const ReportPdfColumn.center(this.label, {this.flex = 1})
      : align = pw.TextAlign.center;

  const ReportPdfColumn.right(this.label, {this.flex = 1})
      : align = pw.TextAlign.right;
}

/// Builds one report PDF. [summary] and [filters] are label/value
/// pairs shown under the letterhead; [rows] are plain cell strings
/// matching [columns]; [totalsRow] is drawn as a bold footer row.
/// With no rows, a "No records" note is printed instead of a table
/// so an empty month still produces a clean letterhead report.
Future<Uint8List> buildReportPdf({
  required String title,
  required String subtitle,
  List<(String, String)> filters = const [],
  List<(String, String)> summary = const [],
  required List<ReportPdfColumn> columns,
  required List<List<String>> rows,
  List<String>? totalsRow,
  String emptyNote = 'No records found for the selected filters.',
  PdfColor accent = _indigo,
}) async {
  pw.ImageProvider? logo;
  try {
    final bytes = await rootBundle.load('assets/images/phintech_logo.jpeg');
    logo = pw.MemoryImage(bytes.buffer.asUint8List());
  } catch (_) {
    logo = null;
  }

  pw.ThemeData? theme;
  try {
    theme = pw.ThemeData.withFont(
      base: await PdfGoogleFonts.poppinsRegular(),
      bold: await PdfGoogleFonts.poppinsBold(),
    );
  } catch (_) {
    theme = null;
  }

  final generated = DateFormat('dd MMM yyyy').format(DateTime.now());

  pw.Widget letterhead() {
    return pw.Container(
      padding: const pw.EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: pw.BoxDecoration(
        gradient: const pw.LinearGradient(
          colors: [_indigo, _indigoDark],
          begin: pw.Alignment.topLeft,
          end: pw.Alignment.bottomRight,
        ),
        borderRadius: pw.BorderRadius.circular(14),
      ),
      child: pw.Row(
        children: [
          if (logo != null)
            pw.Container(
              width: 46,
              height: 46,
              padding: const pw.EdgeInsets.all(4),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                borderRadius: pw.BorderRadius.circular(11),
              ),
              child: pw.Image(logo, fit: pw.BoxFit.contain),
            ),
          if (logo != null) pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'PHINTECH',
                  style: pw.TextStyle(
                    fontSize: 19,
                    color: PdfColors.white,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                pw.Text(
                  'School Learning Management System',
                  style: const pw.TextStyle(
                    fontSize: 9.5,
                    color: PdfColor.fromInt(0xFFD9DAFC),
                  ),
                ),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                title.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: 13,
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                subtitle,
                style: const pw.TextStyle(
                  fontSize: 9.5,
                  color: PdfColor.fromInt(0xFFD9DAFC),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget metaLine() {
    final parts = <String>[
      for (final (label, value) in filters) '$label: $value',
      'Generated: $generated',
    ];
    return pw.Text(
      parts.join('   ·   '),
      style: const pw.TextStyle(fontSize: 9.5, color: _grey),
    );
  }

  pw.Widget summaryStrip() {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: pw.BoxDecoration(
        color: _tint,
        borderRadius: pw.BorderRadius.circular(12),
      ),
      child: pw.Row(
        children: [
          for (var i = 0; i < summary.length; i++) ...[
            if (i > 0) pw.SizedBox(width: 10),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    summary[i].$1.toUpperCase(),
                    style: pw.TextStyle(
                      fontSize: 8,
                      color: accent,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    summary[i].$2,
                    style: pw.TextStyle(
                      fontSize: 12.5,
                      color: _ink,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  pw.Widget cell(
    String text,
    ReportPdfColumn column, {
    bool header = false,
    bool bold = false,
    PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: pw.Text(
        text,
        textAlign: column.align,
        style: pw.TextStyle(
          fontSize: header ? 8.5 : 10,
          color: color ?? (header ? PdfColors.white : _ink),
          fontWeight:
              (header || bold) ? pw.FontWeight.bold : pw.FontWeight.normal,
          letterSpacing: header ? 0.7 : 0,
        ),
      ),
    );
  }

  pw.Widget table() {
    return pw.Table(
      columnWidths: {
        for (var i = 0; i < columns.length; i++)
          i: pw.FlexColumnWidth(columns[i].flex),
      },
      border: pw.TableBorder.all(color: _line, width: 0.7),
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: accent),
          children: [
            for (final column in columns)
              cell(column.label.toUpperCase(), column, header: true),
          ],
        ),
        for (var r = 0; r < rows.length; r++)
          pw.TableRow(
            decoration:
                pw.BoxDecoration(color: r.isOdd ? _zebra : PdfColors.white),
            children: [
              for (var c = 0; c < columns.length; c++)
                cell(
                  c < rows[r].length ? rows[r][c] : '',
                  columns[c],
                  bold: c == 0,
                ),
            ],
          ),
        if (totalsRow != null)
          pw.TableRow(
            decoration: const pw.BoxDecoration(color: _tint),
            children: [
              for (var c = 0; c < columns.length; c++)
                cell(
                  c < totalsRow.length ? totalsRow[c] : '',
                  columns[c],
                  bold: true,
                  color: _indigoDark,
                ),
            ],
          ),
      ],
    );
  }

  final doc = pw.Document(title: 'Phintech $title', author: 'Phintech');
  doc.addPage(
    pw.MultiPage(
      theme: theme,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 30, 36, 36),
      header: (context) => context.pageNumber == 1
          ? pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                letterhead(),
                pw.SizedBox(height: 10),
                metaLine(),
                pw.SizedBox(height: 12),
              ],
            )
          : pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Text(
                'PHINTECH  ·  $title  ·  $subtitle',
                style: pw.TextStyle(
                  fontSize: 9,
                  color: _grey,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 0.6,
                ),
              ),
            ),
      footer: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 10),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Phintech - School LMS  ·  Computer-generated report',
              style: const pw.TextStyle(fontSize: 8.5, color: _grey),
            ),
            pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: pw.TextStyle(
                fontSize: 8.5,
                color: _grey,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      build: (context) => [
        if (summary.isNotEmpty) ...[
          summaryStrip(),
          pw.SizedBox(height: 14),
        ],
        if (rows.isEmpty)
          pw.Container(
            padding: const pw.EdgeInsets.all(22),
            decoration: pw.BoxDecoration(
              color: _zebra,
              borderRadius: pw.BorderRadius.circular(12),
              border: pw.Border.all(color: _line, width: 0.8),
            ),
            child: pw.Text(
              emptyNote,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 11, color: _grey),
            ),
          )
        else
          table(),
      ],
    ),
  );
  return doc.save();
}

// ------------------------------------------------------------------
// The four Admin reports
// ------------------------------------------------------------------

String _pct(double value) => '${value.toStringAsFixed(1)}%';

Future<Uint8List> buildAttendanceReportPdf(AttendanceReportData data) {
  final wholeSchool = data.scopeLabel == 'Whole School';
  return buildReportPdf(
    title: 'Attendance Report',
    subtitle: '${data.scopeLabel} · ${data.monthLabel}',
    accent: const PdfColor.fromInt(0xFF8B5CF6),
    filters: [
      ('Class', data.scopeLabel),
      ('Month', data.monthLabel),
      ('School days marked', '${data.schoolDays}'),
    ],
    summary: [
      ('Overall attendance', _pct(data.overallPercent)),
      ('Present', '${data.totalPresent}'),
      ('Absent', '${data.totalAbsent}'),
      ('Leave', '${data.totalLeave}'),
      ('Students', '${data.rows.length}'),
    ],
    columns: [
      const ReportPdfColumn.center('#', flex: 0.5),
      const ReportPdfColumn('Student', flex: 3),
      if (wholeSchool) const ReportPdfColumn('Class', flex: 1.4),
      const ReportPdfColumn.center('Roll', flex: 0.9),
      const ReportPdfColumn.center('Present', flex: 1),
      const ReportPdfColumn.center('Absent', flex: 1),
      const ReportPdfColumn.center('Leave', flex: 1),
      const ReportPdfColumn.right('Attendance', flex: 1.3),
    ],
    rows: [
      for (var i = 0; i < data.rows.length; i++)
        [
          '${i + 1}',
          data.rows[i].student.name,
          if (wholeSchool) data.rows[i].student.className,
          data.rows[i].student.roll.isEmpty
              ? '-'
              : data.rows[i].student.roll,
          '${data.rows[i].present}',
          '${data.rows[i].absent}',
          '${data.rows[i].leave}',
          data.rows[i].marked == 0 ? '-' : _pct(data.rows[i].percent),
        ],
    ],
    totalsRow: [
      '',
      'Total',
      if (wholeSchool) '',
      '',
      '${data.totalPresent}',
      '${data.totalAbsent}',
      '${data.totalLeave}',
      _pct(data.overallPercent),
    ],
    emptyNote:
        'No attendance was marked for ${data.scopeLabel} in ${data.monthLabel}.',
  );
}

Future<Uint8List> buildFeesReportPdf(FeesReportData data) {
  return buildReportPdf(
    title: 'Fees Collection Report',
    subtitle: data.monthLabel,
    accent: const PdfColor.fromInt(0xFF2E9E5B),
    filters: [
      ('Month', data.monthLabel),
      ('Vouchers', '${data.vouchers.length}'),
    ],
    summary: [
      ('Billed', moneyRs(data.billed)),
      ('Collected', moneyRs(data.collected)),
      ('Outstanding', moneyRs(data.outstanding)),
      ('Collection', _pct(data.collectionPercent)),
    ],
    columns: const [
      ReportPdfColumn('Class', flex: 2),
      ReportPdfColumn.center('Vouchers', flex: 1.1),
      ReportPdfColumn.center('Paid', flex: 0.9),
      ReportPdfColumn.center('Unpaid', flex: 1),
      ReportPdfColumn.right('Billed', flex: 1.6),
      ReportPdfColumn.right('Collected', flex: 1.6),
      ReportPdfColumn.right('Outstanding', flex: 1.6),
      ReportPdfColumn.right('Collection', flex: 1.2),
    ],
    rows: [
      for (final row in data.byClass)
        [
          row.className.isEmpty ? 'No class' : row.className,
          '${row.voucherCount}',
          '${row.paidCount}',
          '${row.unpaidCount}',
          moneyRs(row.billed),
          moneyRs(row.collected),
          moneyRs(row.outstanding),
          _pct(row.collectionPercent),
        ],
    ],
    totalsRow: [
      'Total',
      '${data.vouchers.length}',
      '${data.paidCount}',
      '${data.unpaidCount}',
      moneyRs(data.billed),
      moneyRs(data.collected),
      moneyRs(data.outstanding),
      _pct(data.collectionPercent),
    ],
    emptyNote: 'No fee vouchers were issued for ${data.monthLabel}.',
  );
}

Future<Uint8List> buildDefaultersReportPdf(DefaultersReportData data) {
  return buildReportPdf(
    title: 'Defaulters Report',
    subtitle: data.monthLabel,
    accent: const PdfColor.fromInt(0xFFE5484D),
    filters: [
      ('Month', data.monthLabel),
      ('Defaulters', '${data.rows.length}'),
    ],
    summary: [
      ('Total outstanding', moneyRs(data.totalOutstanding)),
      ('Students', '${data.rows.length}'),
      ('Overdue', '${data.overdueCount}'),
      ('Unpaid', '${data.rows.length - data.overdueCount}'),
    ],
    columns: const [
      ReportPdfColumn.center('#', flex: 0.5),
      ReportPdfColumn('Student', flex: 3),
      ReportPdfColumn('Class', flex: 1.4),
      ReportPdfColumn.center('Roll', flex: 0.9),
      ReportPdfColumn('Voucher', flex: 1.8),
      ReportPdfColumn.center('Due Date', flex: 1.4),
      ReportPdfColumn.right('Amount', flex: 1.4),
      ReportPdfColumn.center('Status', flex: 1.1),
    ],
    rows: [
      for (var i = 0; i < data.rows.length; i++)
        [
          '${i + 1}',
          data.rows[i].studentName,
          data.rows[i].className,
          data.rows[i].roll.isEmpty ? '-' : data.rows[i].roll,
          data.rows[i].voucherNo.isEmpty ? '-' : data.rows[i].voucherNo,
          data.rows[i].dueDate == null
              ? '-'
              : DateFormat('dd MMM yyyy').format(data.rows[i].dueDate!),
          moneyRs(data.rows[i].total),
          data.rows[i].statusLabel,
        ],
    ],
    totalsRow: [
      '',
      'Total outstanding',
      '',
      '',
      '',
      '',
      moneyRs(data.totalOutstanding),
      '',
    ],
    emptyNote:
        'No defaulters for ${data.monthLabel} — every issued voucher is paid.',
  );
}

Future<Uint8List> buildResultSheetPdf(ResultSheetData data) {
  final topper = data.topper;
  return buildReportPdf(
    title: 'Result Sheet',
    subtitle: '${data.className} · ${data.subject}',
    accent: const PdfColor.fromInt(0xFFDB2777),
    filters: [
      ('Class', data.className),
      ('Subject', data.subject),
      ('Test', data.testName),
      ('Date', DateFormat('dd MMM yyyy').format(data.testDate)),
      ('Status', data.published ? 'Published' : 'Draft'),
    ],
    summary: [
      ('Class average', _pct(data.averagePercent)),
      (
        'Topper',
        topper == null
            ? '-'
            : '${topper.student.name} (${topper.obtainedMarks}/${topper.totalMarks})',
      ),
      ('Students', '${data.rows.length}'),
      ('Total marks', '${data.totalMarks}'),
    ],
    columns: const [
      ReportPdfColumn.center('Rank', flex: 0.8),
      ReportPdfColumn('Student', flex: 3),
      ReportPdfColumn.center('Roll', flex: 0.9),
      ReportPdfColumn.center('Obtained', flex: 1.2),
      ReportPdfColumn.center('Total', flex: 1),
      ReportPdfColumn.right('Percentage', flex: 1.3),
      ReportPdfColumn.center('Grade', flex: 0.9),
    ],
    rows: [
      for (final row in data.rows)
        [
          '${row.rank}',
          row.student.name,
          row.student.roll.isEmpty ? '-' : row.student.roll,
          '${row.obtainedMarks}',
          '${row.totalMarks}',
          _pct(row.percent),
          row.grade,
        ],
    ],
    totalsRow: [
      '',
      'Class average',
      '',
      '',
      '',
      _pct(data.averagePercent),
      gradeForPercent(data.averagePercent),
    ],
    emptyNote: 'No results recorded for this test yet.',
  );
}

/// Saves/shares a built report PDF the same way the fee bill does:
/// share sheet first (Save to Files / Drive / WhatsApp), print
/// preview with "Save as PDF" as the fallback.
Future<void> shareReportPdf({
  required Uint8List bytes,
  required String filename,
}) async {
  final shared = await Printing.sharePdf(bytes: bytes, filename: filename);
  if (!shared) {
    await Printing.layoutPdf(
      onLayout: (_) async => bytes,
      name: filename.replaceAll('.pdf', ''),
    );
  }
}

/// 'Phintech-Attendance-Report-Class-5-December-2026.pdf'
String reportPdfFilename(String report, List<String> parts) {
  String clean(String value) => value
      .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final pieces = [
    'Phintech',
    clean(report),
    for (final part in parts)
      if (clean(part).isNotEmpty) clean(part),
  ];
  return '${pieces.join('-')}.pdf';
}

// Re-exported so screens only need this file for date labels.
String reportDateLabel(DateTime date) => prettyDate(date);
