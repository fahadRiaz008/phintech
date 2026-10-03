import 'package:get/get.dart';

enum StdFeeStatus { paid, unpaid, overdue }

class StdFeeController extends GetxController {
  final currentVoucher = <String, dynamic>{
    'voucherId': 'VCH-2026-1004',
    'month': 'October 2026',
    'issueDate': '01 Oct 2026',
    'dueDate': '10 Oct 2026',
    'tuitionFee': 4500,
    'examFee': 500,
    'labCharges': 300,
    'discount': 0,
    'status': StdFeeStatus.unpaid,
  }.obs;

  final paymentHistory = <Map<String, dynamic>>[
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
  ].obs;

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

  void payVoucherOnline() {
    currentVoucher['status'] = StdFeeStatus.paid;
    paymentHistory.insert(0, {
      'voucherId': currentVoucher['voucherId'],
      'month': currentVoucher['month'],
      'paidDate': '03 Oct 2026',
      'amount': totalPayable,
      'paymentMethod': 'Online (Card/Wallet)',
      'status': StdFeeStatus.paid,
    });
    currentVoucher.refresh();
    Get.snackbar(
      'Payment Successful',
      'Fee for ${currentVoucher['month']} has been successfully paid.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void downloadVoucher() {
    Get.snackbar(
      'Voucher Downloaded',
      'Voucher #${currentVoucher['voucherId']} saved to storage.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}