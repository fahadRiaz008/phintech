import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/widgets/fee_bill_pdf.dart';
import 'package:printing/printing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum StdFeeStatus { paid, unpaid, overdue }

/// Student fees, backed by the Phase 3 tables `fee_vouchers` and
/// `fee_payments`. The admin issues vouchers; a student sees only
/// their own. The map shapes are kept identical to the old hardcoded
/// version, so StdFeeScreen and the dashboard fee banner need no
/// changes beyond an empty-voucher guard.
///
/// Until `supabase/phase3_fees.sql` has been run, the queries fail
/// and the demo voucher/history below stay on screen, so nothing
/// looks broken in the meantime. Once the tables are live and the
/// admin has issued a voucher, the real data replaces the demo.
class StdFeeController extends GetxController {
  SupabaseClient get _db => Supabase.instance.client;
  String? get _userId => _db.auth.currentUser?.id;

  static const _demoVoucher = <String, dynamic>{
    'voucherId': 'VCH-2026-1004',
    'month': 'October 2026',
    'issueDate': '01 Oct 2026',
    'dueDate': '10 Oct 2026',
    'tuitionFee': 4500,
    'examFee': 500,
    'labCharges': 300,
    'discount': 0,
    'status': StdFeeStatus.unpaid,
  };

  static const _demoHistory = <Map<String, dynamic>>[
    {
      'voucherId': 'VCH-2026-0902',
      'month': 'September 2026',
      'paidDate': '07 Sep 2026',
      'amount': 5300,
      'paymentMethod': 'JazzCash / 1Link',
      'status': StdFeeStatus.paid,
    },
    {
      'voucherId': 'VCH-2026-0811',
      'month': 'August 2026',
      'paidDate': '05 Aug 2026',
      'amount': 5300,
      'paymentMethod': 'EasyPaisa',
      'status': StdFeeStatus.paid,
    },
  ];

  final currentVoucher = Map<String, dynamic>.from(_demoVoucher).obs;
  final paymentHistory = <Map<String, dynamic>>[..._demoHistory].obs;
  final isLoading = false.obs;

  /// True once a real voucher row has been loaded. False while the
  /// demo data is showing and when no voucher has been issued yet.
  bool get hasRealVoucher => currentVoucher['id'] != null;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> refresh() => _load();

  Future<void> _load() async {
    try {
      final userId = _userId;
      if (userId == null) return;
      isLoading.value = true;

      final rows = await _db
          .from('fee_vouchers')
          .select(
            'id, voucher_no, month, issue_date, due_date, '
            'tuition_fee, exam_fee, lab_charges, discount, status',
          )
          .eq('student_id', userId)
          .order('due_date', ascending: false);

      if (rows.isEmpty) {
        // Tables are live but no voucher issued yet — show the
        // empty state instead of the demo voucher.
        currentVoucher.clear();
        paymentHistory.clear();
        return;
      }

      // Current voucher: the latest unpaid/overdue one, otherwise
      // the latest voucher overall.
      var current = rows.first;
      for (final row in rows) {
        if (row['status'] != 'paid') {
          current = row;
          break;
        }
      }
      currentVoucher.assignAll(_voucherMap(current));

      final voucherIds = [for (final row in rows) row['id'] as String];
      final payments = await _db
          .from('fee_payments')
          .select(
            'voucher_id, paid_date, amount, payment_method, '
            'fee_vouchers(voucher_no, month)',
          )
          .inFilter('voucher_id', voucherIds)
          .order('paid_date', ascending: false);
      paymentHistory.assignAll([
        for (final row in payments)
          {
            'voucherId': row['fee_vouchers'] is Map
                ? (row['fee_vouchers']['voucher_no'] ?? '')
                : '',
            'month': row['fee_vouchers'] is Map
                ? (row['fee_vouchers']['month'] ?? '')
                : '',
            'paidDate': _formatDate(row['paid_date']),
            'amount': (row['amount'] as num?)?.toInt() ?? 0,
            'paymentMethod': row['payment_method'] ?? '',
            'status': StdFeeStatus.paid,
          },
      ]);
    } catch (_) {
      // Tables not live yet — keep the demo voucher/history.
    } finally {
      isLoading.value = false;
    }
  }

  Map<String, dynamic> _voucherMap(Map<String, dynamic> row) {
    return {
      'id': row['id'],
      'voucherId': row['voucher_no'] ?? '',
      'month': row['month'] ?? '',
      'issueDate': _formatDate(row['issue_date']),
      'dueDate': _formatDate(row['due_date']),
      'tuitionFee': (row['tuition_fee'] as num?)?.toInt() ?? 0,
      'examFee': (row['exam_fee'] as num?)?.toInt() ?? 0,
      'labCharges': (row['lab_charges'] as num?)?.toInt() ?? 0,
      'discount': (row['discount'] as num?)?.toInt() ?? 0,
      'status': _status(row['status']),
    };
  }

  StdFeeStatus _status(dynamic value) {
    switch (value) {
      case 'paid':
        return StdFeeStatus.paid;
      case 'overdue':
        return StdFeeStatus.overdue;
      default:
        return StdFeeStatus.unpaid;
    }
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) return '';
    return DateFormat('dd MMM yyyy').format(DateTime.parse(value.toString()));
  }

  int get totalPayable {
    final tuition = currentVoucher['tuitionFee'] as int? ?? 0;
    final exam = currentVoucher['examFee'] as int? ?? 0;
    final lab = currentVoucher['labCharges'] as int? ?? 0;
    final discount = currentVoucher['discount'] as int? ?? 0;
    return (tuition + exam + lab) - discount;
  }

  bool get hasPendingDues =>
      currentVoucher['status'] == StdFeeStatus.unpaid ||
      currentVoucher['status'] == StdFeeStatus.overdue;

  final isDownloading = false.obs;

  /// Builds the fee bill PDF on the school letterhead (student
  /// details + breakdown) and hands it to the system share/save
  /// sheet, so the student can save it on their phone. On web it
  /// downloads the file directly.
  Future<void> downloadVoucher() async {
    if (currentVoucher['voucherId'] == null || isDownloading.value) return;
    isDownloading.value = true;
    try {
      var name = '';
      var fatherName = '';
      var className = '';
      var roll = '';
      var admissionNo = '';
      final userId = _userId;
      if (userId != null) {
        final profile = await _db
            .from('profiles')
            .select('full_name')
            .eq('id', userId)
            .maybeSingle();
        name = (profile?['full_name'] ?? '').toString();
        final me = await _db
            .from('students')
            .select('roll_number, admission_no, father_name, classes(name)')
            .eq('profile_id', userId)
            .maybeSingle();
        if (me != null) {
          roll = (me['roll_number'] ?? '').toString();
          admissionNo = (me['admission_no'] ?? '').toString();
          fatherName = (me['father_name'] ?? '').toString();
          final cls = me['classes'];
          if (cls is Map) className = (cls['name'] ?? '').toString();
        }
      }

      final status = currentVoucher['status'] as StdFeeStatus?;
      final bytes = await buildFeeBillPdf(
        studentName: name,
        fatherName: fatherName,
        className: className,
        rollNumber: roll,
        admissionNo: admissionNo,
        voucherNo: '${currentVoucher['voucherId']}',
        month: '${currentVoucher['month'] ?? ''}',
        issueDate: '${currentVoucher['issueDate'] ?? ''}',
        dueDate: '${currentVoucher['dueDate'] ?? ''}',
        tuitionFee: currentVoucher['tuitionFee'] as int? ?? 0,
        examFee: currentVoucher['examFee'] as int? ?? 0,
        labCharges: currentVoucher['labCharges'] as int? ?? 0,
        discount: currentVoucher['discount'] as int? ?? 0,
        statusLabel: status == StdFeeStatus.paid
            ? 'PAID'
            : status == StdFeeStatus.overdue
                ? 'OVERDUE'
                : 'UNPAID',
      );

      final shared = await Printing.sharePdf(
        bytes: bytes,
        filename: 'Phintech-Fee-Bill-${currentVoucher['voucherId']}.pdf',
      );
      if (!shared) {
        // Share sheet unavailable (some devices/browsers) — open
        // the print preview instead, where "Save as PDF" works.
        await Printing.layoutPdf(
          onLayout: (_) async => bytes,
          name: 'Phintech-Fee-Bill-${currentVoucher['voucherId']}',
        );
      }
    } catch (e) {
      Get.snackbar(
        'Download Failed',
        'Could not prepare the bill: $e',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 6),
      );
    } finally {
      isDownloading.value = false;
    }
  }
}
