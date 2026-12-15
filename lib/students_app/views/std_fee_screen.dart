import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/std_fee_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';

class StdFeeScreen extends StatelessWidget {
  const StdFeeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 600;
    // Fahad's scroll rule: below 1024 the voucher (summary)
    // card stays fixed and only the payment history below
    // scrolls; on web (>=1024) it scrolls with the list.
    final web = width >= 1024;
    final controller = Get.put(StdFeeController());
    final horizontal = compact ? 14.0 : 20.0;
    final summary = FadeSlideIn(
      delay: const Duration(milliseconds: 120),
      child: Obx(
        () => controller.currentVoucher['voucherId'] == null
            ? _buildEmptyVoucherCard()
            : _buildCurrentVoucherCard(compact, controller),
      ),
    );
    final historyScroll = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        horizontal,
        web ? (compact ? 12 : 16) : 0,
        horizontal,
        // Web: extra bottom room so even a short list scrolls
        // enough for the summary card to move.
        web ? 420 : 28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (web) ...[summary, SizedBox(height: compact ? 16 : 20)],
          Text(
            'Payment History',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 15.5 : 17,
              fontWeight: compact ? FontWeight.w700 : FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your previous fee payments',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: compact ? 11 : 14),
          Obx(() => _buildPaymentHistoryList(compact, controller)),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 20,
                compact ? 11 : 14,
                compact ? 14 : 20,
                0,
              ),
              child: ModernInnerHeader(
                title: 'Fee & Payments',
                subtitle: 'Your fee voucher and payment history',
                icon: Icons.payments_rounded,
                gradientColors: [Color(0xFF1F7A45), AppColors.fees],
                onBack: () => Get.back(),
              ),
            ),
            if (!web) ...[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  horizontal,
                  compact ? 12 : 16,
                  horizontal,
                  0,
                ),
                child: summary,
              ),
              SizedBox(height: compact ? 16 : 20),
            ],
            Expanded(child: historyScroll),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyVoucherCard() {
    return SoftCard(
      tint: AppColors.fees,
      padding: EdgeInsets.symmetric(vertical: 8),
      child: GlassEmptyState(
        icon: Icons.receipt_long_rounded,
        title: 'No fee voucher issued yet',
        subtitle: 'Your fee voucher will appear here once the admin issues it.',
        color: AppColors.fees,
      ),
    );
  }

  Widget _buildCurrentVoucherCard(bool compact, StdFeeController controller) {
    final voucher = controller.currentVoucher;
    final isPaid = voucher['status'] == StdFeeStatus.paid;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(compact ? 17 : 20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: (isPaid ? AppColors.fees : AppColors.unpaid).withOpacity(
              compact ? 0.08 : 0.12,
            ),
            blurRadius: compact ? 12 : 18,
            offset: Offset(0, compact ? 5 : 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 14,
              vertical: compact ? 8 : 10,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isPaid
                    ? [Color(0xFF1F7A45), AppColors.fees]
                    : [Color(0xFF881337), AppColors.unpaid],
              ),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(compact ? 17 : 20),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Voucher #${voucher['voucherId']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 12 : 13,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 9 : 10,
                    vertical: compact ? 3 : 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.22),
                    borderRadius: BorderRadius.circular(compact ? 16 : 20),
                    border: Border.all(color: Colors.white.withOpacity(0.35)),
                  ),
                  child: Text(
                    isPaid ? 'PAID' : 'UNPAID',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 12 : 14),
            child: Column(
              children: [
                _feeBreakdownRow(
                  compact,
                  'Tuition Fee',
                  'Rs. ${voucher['tuitionFee']}',
                ),
                _feeBreakdownRow(
                  compact,
                  'Examination Fee',
                  'Rs. ${voucher['examFee']}',
                ),
                _feeBreakdownRow(
                  compact,
                  'Lab Charges',
                  'Rs. ${voucher['labCharges']}',
                ),
                if ((voucher['discount'] as int? ?? 0) > 0)
                  _feeBreakdownRow(
                    compact,
                    'Discount',
                    '- Rs. ${voucher['discount']}',
                  ),
                Divider(height: 16, color: AppColors.border),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total Payable',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: compact ? 14 : 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Amounts must never ellipsise: scale down.
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Rs. ${controller.totalPayable}',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: compact ? 15.5 : 17,
                            fontWeight: FontWeight.bold,
                            color: isPaid ? AppColors.fees : AppColors.unpaid,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Due Date: ${voucher['dueDate']}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                SizedBox(height: compact ? 12 : 16),
                SizedBox(
                  width: double.infinity,
                  child: Obx(
                    () => ElevatedButton.icon(
                      onPressed: controller.isDownloading.value
                          ? null
                          : controller.downloadVoucher,
                      icon: controller.isDownloading.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.download_rounded, size: 19),
                      label: Text(
                        controller.isDownloading.value
                            ? 'Preparing Bill...'
                            : 'Download Bill (PDF)',
                        style: TextStyle(
                          fontSize: compact ? 14 : 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.fees,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          vertical: compact ? 10 : 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
                if (!isPaid) ...[
                  SizedBox(height: compact ? 8 : 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Please pay the fee by the due date at the school office.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentHistoryList(bool compact, StdFeeController controller) {
    if (controller.paymentHistory.isEmpty) {
      return SoftCard(
        tint: AppColors.fees,
        padding: EdgeInsets.symmetric(vertical: 4),
        child: GlassEmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No previous transactions',
          subtitle: 'Paid fee vouchers will be listed here.',
          color: AppColors.fees,
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: controller.paymentHistory.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final item = controller.paymentHistory[index];
        return StaggeredItem(
          index: index,
          child: SoftCard(
            tint: AppColors.fees,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 12 : 14,
              vertical: compact ? 5 : 6,
            ),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: AppColors.fees.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.fees,
                  size: compact ? 19 : 21,
                ),
              ),
              title: Text(
                item['month'] ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: compact ? 13.5 : 14,
                ),
              ),
              subtitle: Text(
                '${item['paymentMethod']} • Paid: ${item['paidDate']}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Rs. ${item['amount']}',
                    maxLines: 1,
                    style: TextStyle(
                      color: AppColors.fees,
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 13.5 : 14,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _feeBreakdownRow(bool compact, String label, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 12 : 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                amount,
                maxLines: 1,
                style: TextStyle(
                  fontSize: compact ? 12 : 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
