import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

/// Builds the student fee bill as a PDF on the school letterhead:
/// logo + PHINTECH header band, student details, fee breakdown
/// table, total, status and due date.
Future<Uint8List> buildFeeBillPdf({
  required String studentName,
  required String fatherName,
  required String className,
  required String rollNumber,
  required String admissionNo,
  required String voucherNo,
  required String month,
  required String issueDate,
  required String dueDate,
  required int tuitionFee,
  required int examFee,
  required int labCharges,
  required int discount,
  required String statusLabel, // PAID / UNPAID / OVERDUE
}) async {
  final total = tuitionFee + examFee + labCharges - discount;
  final money = NumberFormat('#,##0');
  String rs(int v) => 'Rs. ${money.format(v)}';

  pw.ImageProvider? logo;
  try {
    final bytes = await rootBundle.load('assets/images/phintech_logo.jpeg');
    logo = pw.MemoryImage(bytes.buffer.asUint8List());
  } catch (_) {
    logo = null;
  }

  const indigo = PdfColor.fromInt(0xFF5B5FEF);
  const indigoDark = PdfColor.fromInt(0xFF474BC7);
  const ink = PdfColor.fromInt(0xFF171A2C);
  const grey = PdfColor.fromInt(0xFF858A9A);
  const line = PdfColor.fromInt(0xFFE9EAF1);
  const tint = PdfColor.fromInt(0xFFF0F1FE);

  final statusColor = statusLabel == 'PAID'
      ? const PdfColor.fromInt(0xFF2E9E5B)
      : statusLabel == 'OVERDUE'
          ? const PdfColor.fromInt(0xFFE5484D)
          : const PdfColor.fromInt(0xFFE5484D);

  pw.Widget detailRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 130,
            child: pw.Text(
              label,
              style: const pw.TextStyle(fontSize: 10.5, color: grey),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value.isEmpty ? '-' : value,
              style: pw.TextStyle(
                fontSize: 10.5,
                color: ink,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget feeRow(String label, int amount, {bool negative = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: line, width: 0.7)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: const pw.TextStyle(fontSize: 11, color: ink)),
          pw.Text(
            negative ? '- ${rs(amount)}' : rs(amount),
            style: pw.TextStyle(
              fontSize: 11,
              color: ink,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // Embed Poppins so the bill matches the app and names with
  // non-English characters render correctly (the built-in
  // Helvetica has no Unicode support). Falls back to Helvetica
  // if the font cannot be fetched.
  pw.ThemeData? theme;
  try {
    theme = pw.ThemeData.withFont(
      base: await PdfGoogleFonts.poppinsRegular(),
      bold: await PdfGoogleFonts.poppinsBold(),
    );
  } catch (_) {
    theme = null;
  }

  final doc = pw.Document();
  doc.addPage(
    pw.Page(
      theme: theme,
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // ---- School letterhead band ----
            pw.Container(
              padding: const pw.EdgeInsets.all(18),
              decoration: pw.BoxDecoration(
                gradient: const pw.LinearGradient(
                  colors: [indigo, indigoDark],
                  begin: pw.Alignment.topLeft,
                  end: pw.Alignment.bottomRight,
                ),
                borderRadius: pw.BorderRadius.circular(16),
              ),
              child: pw.Row(
                children: [
                  if (logo != null)
                    pw.Container(
                      width: 58,
                      height: 58,
                      padding: const pw.EdgeInsets.all(5),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.white,
                        borderRadius: pw.BorderRadius.circular(13),
                      ),
                      child: pw.Image(logo, fit: pw.BoxFit.contain),
                    ),
                  if (logo != null) pw.SizedBox(width: 14),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'PHINTECH',
                          style: pw.TextStyle(
                            fontSize: 24,
                            color: PdfColors.white,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'School Learning Management System',
                          style: const pw.TextStyle(
                            fontSize: 10.5,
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
                        'FEE BILL',
                        style: pw.TextStyle(
                          fontSize: 16,
                          color: PdfColors.white,
                          fontWeight: pw.FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        voucherNo,
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColor.fromInt(0xFFD9DAFC),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // ---- Student details ----
            pw.Container(
              padding: const pw.EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: pw.BoxDecoration(
                color: tint,
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'STUDENT DETAILS',
                    style: pw.TextStyle(
                      fontSize: 10,
                      color: indigo,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  detailRow('Student Name', studentName),
                  detailRow('Father / Guardian', fatherName),
                  detailRow('Class', className),
                  detailRow('Roll No', rollNumber),
                  detailRow('Admission No', admissionNo),
                  detailRow('Fee Month', month),
                ],
              ),
            ),
            pw.SizedBox(height: 18),

            // ---- Fee breakdown ----
            pw.Container(
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: line, width: 0.9),
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Column(
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 14, vertical: 9),
                    decoration: const pw.BoxDecoration(
                      color: tint,
                      borderRadius: pw.BorderRadius.vertical(
                          top: pw.Radius.circular(12)),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'DESCRIPTION',
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            color: indigo,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        pw.Text(
                          'AMOUNT',
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            color: indigo,
                            fontWeight: pw.FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  feeRow('Tuition Fee', tuitionFee),
                  feeRow('Examination Fee', examFee),
                  feeRow('Lab Charges', labCharges),
                  if (discount > 0)
                    feeRow('Discount', discount, negative: true),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: const pw.BoxDecoration(
                      color: indigo,
                      borderRadius: pw.BorderRadius.vertical(
                          bottom: pw.Radius.circular(12)),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          'Total Payable',
                          style: pw.TextStyle(
                            fontSize: 13,
                            color: PdfColors.white,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          rs(total),
                          style: pw.TextStyle(
                            fontSize: 15,
                            color: PdfColors.white,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),

            // ---- Dates + status ----
            pw.Row(
              children: [
                pw.Expanded(child: detailRow('Issue Date', issueDate)),
                pw.Expanded(child: detailRow('Due Date', dueDate)),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: pw.BoxDecoration(
                    color: statusColor,
                    borderRadius: pw.BorderRadius.circular(20),
                  ),
                  child: pw.Text(
                    statusLabel,
                    style: pw.TextStyle(
                      fontSize: 11,
                      color: PdfColors.white,
                      fontWeight: pw.FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 26),

            // ---- Note + footer ----
            pw.Text(
              statusLabel == 'PAID'
                  ? 'This fee has been received. Thank you.'
                  : 'Please pay the fee by the due date at the school office.',
              style: const pw.TextStyle(fontSize: 10.5, color: grey),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              'This is a computer-generated bill from the Phintech app. '
              'Generated on ${DateFormat('dd MMM yyyy').format(DateTime.now())}.',
              style: const pw.TextStyle(fontSize: 9.5, color: grey),
            ),
            pw.Spacer(),
            pw.Container(height: 1, color: line),
            pw.SizedBox(height: 8),
            pw.Text(
              'Phintech - School LMS',
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(
                fontSize: 9.5,
                color: grey,
                fontWeight: pw.FontWeight.bold,
                letterSpacing: 0.6,
              ),
            ),
          ],
        );
      },
    ),
  );

  return doc.save();
}
