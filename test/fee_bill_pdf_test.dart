import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/widgets/fee_bill_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('fee bill PDF generates with letterhead data', () async {
    final bytes = await buildFeeBillPdf(
      studentName: 'Ali Raza',
      fatherName: 'Muhammad Raza',
      className: 'Class 5',
      rollNumber: '12',
      admissionNo: 'ADM-104',
      voucherNo: 'VCH-2026-DEC-C5-R12',
      month: 'December 2026',
      issueDate: '01 Dec 2026',
      dueDate: '10 Dec 2026',
      tuitionFee: 4500,
      examFee: 500,
      labCharges: 300,
      discount: 200,
      statusLabel: 'UNPAID',
    );
    expect(bytes.length, greaterThan(2000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
