import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';
import 'fee_analytics_card.dart';

// Admin Fees module: the admin generates fee vouchers for a class
// (or the whole school) for a month, and each student immediately
// sees their bill on their Fee screen. Payments can be recorded
// here with "Mark Paid".
class ManageFeesScreen extends StatefulWidget {
  const ManageFeesScreen({super.key});

  @override
  State<ManageFeesScreen> createState() => _ManageFeesScreenState();
}

class _ManageFeesScreenState extends State<ManageFeesScreen> {
  String _filter = 'All'; // All | Unpaid | Paid | Overdue

  AdminController get _controller => Get.isRegistered<AdminController>()
      ? Get.find<AdminController>()
      : Get.put(AdminController());

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await _controller.refreshLists();
      await _controller.loadFeeVouchers();
      await _controller.loadFeeStructures();
    });
  }

  String _money(int amount) => 'Rs ${NumberFormat('#,###').format(amount)}';

  String _dueLabel(String raw) {
    final due = DateTime.tryParse(raw);
    if (due == null) return 'No due date';
    return 'Due ${DateFormat('dd MMM yyyy').format(due)}';
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width >= kWebBreakpoint
                  ? 1280
                  : 980,
            ),
            child: Obx(() {
              if (!controller.feesTableReady.value) {
                return RefreshIndicator(
                  color: AppColors.fees,
                  onRefresh: () async {
                    await controller.refreshLists();
                    await controller.loadFeeVouchers();
                    await controller.loadFeeStructures();
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      compact ? 14 : 16,
                      compact ? 11 : 14,
                      compact ? 14 : 16,
                      28,
                    ),
                    children: [
                      ModernInnerHeader(
                        title: 'Fees',
                        subtitle: 'Generate bills, track payments',
                        icon: Icons.payments_rounded,
                        gradientColors: const [
                          Color(0xFF1F7A45),
                          AppColors.fees,
                        ],
                        onBack: () => Get.back(),
                      ),
                      SizedBox(height: compact ? 12 : 16),
                      const SoftCard(
                        tint: AppColors.fees,
                        child: GlassEmptyState(
                          icon: Icons.payments_rounded,
                          title: 'Fee tables are not live yet.',
                          subtitle:
                              'Run supabase/phase3_fees.sql in the Supabase '
                              'SQL Editor, then pull down to refresh.',
                          color: AppColors.fees,
                        ),
                      ),
                    ],
                  ),
                );
              }

              final all = controller.feeVouchers;
              final filtered = _filter == 'All'
                  ? all
                  : all
                        .where(
                          (v) =>
                              (v['status'] as String) == _filter.toLowerCase(),
                        )
                        .toList();

              return RefreshIndicator(
                color: AppColors.fees,
                onRefresh: () async {
                  await controller.refreshLists();
                  await controller.loadFeeVouchers();
                  await controller.loadFeeStructures();
                },
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final isWide = width >= 1024;
                    final columns = width >= 1180
                        ? 3
                        : width >= 760
                        ? 2
                        : 1;
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        compact ? 14 : 16,
                        compact ? 11 : 14,
                        compact ? 14 : 16,
                        28,
                      ),
                      children: [
                        ModernInnerHeader(
                          title: 'Fees',
                          subtitle: 'Generate bills, track payments',
                          icon: Icons.payments_rounded,
                          gradientColors: const [
                            Color(0xFF1F7A45),
                            AppColors.fees,
                          ],
                          onBack: () => Get.back(),
                        ),
                        SizedBox(height: compact ? 12 : 16),
                        // Web: summary + actions beside the analytics
                        // card so the wide screen is fully used.
                        if (isWide && all.isNotEmpty)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: Column(
                                  children: [
                                    _summaryBanner(all),
                                    SizedBox(height: compact ? 11 : 14),
                                    _generateButton(controller),
                                    SizedBox(height: compact ? 8 : 10),
                                    _feesToolsRow(controller),
                                  ],
                                ),
                              ),
                              SizedBox(width: compact ? 12 : 16),
                              Expanded(
                                flex: 6,
                                child: FeeAnalyticsCard(vouchers: all),
                              ),
                            ],
                          )
                        else ...[
                          _summaryBanner(all),
                          if (all.isNotEmpty) ...[
                            SizedBox(height: compact ? 11 : 14),
                            FeeAnalyticsCard(vouchers: all),
                          ],
                          SizedBox(height: compact ? 11 : 14),
                          if (isWide)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 2,
                                  child: _generateButton(controller),
                                ),
                                SizedBox(width: compact ? 10 : 12),
                                Expanded(
                                  flex: 3,
                                  child: _feesToolsRow(controller),
                                ),
                              ],
                            )
                          else ...[
                            _generateButton(controller),
                            SizedBox(height: compact ? 8 : 10),
                            _feesToolsRow(controller),
                          ],
                        ],
                        SizedBox(height: compact ? 12 : 18),
                        _vouchersHeader(filtered.length),
                        SizedBox(height: compact ? 9 : 12),
                        _filterChips(all),
                        SizedBox(height: compact ? 11 : 14),
                        if (filtered.isEmpty)
                          SoftCard(
                            tint: AppColors.fees,
                            child: GlassEmptyState(
                              icon: Icons.receipt_long_rounded,
                              title: all.isEmpty
                                  ? 'No fee vouchers yet.'
                                  : 'No $_filter vouchers.',
                              subtitle: all.isEmpty
                                  ? 'Tap Generate Fees to bill a class.'
                                  : 'Try another filter to see more vouchers.',
                              color: AppColors.fees,
                            ),
                          )
                        else
                          _voucherGrid(controller, filtered, width, columns),
                      ],
                    );
                  },
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _vouchersHeader(int count) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.fees, AppColors.homework],
            ),
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            'Fee Vouchers',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: compact ? 15 : 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 9,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.fees.withOpacity(0.16),
                AppColors.fees.withOpacity(0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(compact ? 16 : 20),
            border: Border.all(color: AppColors.fees.withOpacity(0.22)),
          ),
          child: Text(
            '$count shown',
            style: const TextStyle(
              color: AppColors.fees,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _voucherGrid(
    AdminController controller,
    List<Map<String, dynamic>> filtered,
    double width,
    int columns,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final gap = compact ? 10.0 : 14.0;
    final inner = width - 32;
    final cardWidth = columns == 1
        ? inner
        : (inner - gap * (columns - 1)) / columns;
    return Wrap(
      spacing: gap,
      runSpacing: 0,
      children: [
        for (var i = 0; i < filtered.length; i++)
          SizedBox(
            width: cardWidth,
            child: StaggeredItem(
              index: i,
              child: Padding(
                padding: EdgeInsets.only(bottom: compact ? 10 : 14),
                child: _voucherCard(controller, filtered[i]),
              ),
            ),
          ),
      ],
    );
  }

  // Glass KPI banner: outstanding / collected / vouchers as
  // frosted pills with count-ups, a collection progress bar and
  // paid/unpaid/overdue count pills.
  Widget _summaryBanner(List<Map<String, dynamic>> all) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    var outstanding = 0;
    var collected = 0;
    var paidCount = 0;
    var unpaidCount = 0;
    var overdueCount = 0;
    for (final v in all) {
      final total = (v['total'] as num?)?.toInt() ?? 0;
      if (v['status'] == 'paid') {
        collected += total;
        paidCount++;
      } else {
        outstanding += total;
        if (v['status'] == 'overdue') {
          overdueCount++;
        } else {
          unpaidCount++;
        }
      }
    }
    final billed = collected + outstanding;
    final collectionPercent = billed == 0 ? 0.0 : collected / billed * 100;

    Widget glassStat({
      required IconData icon,
      required String label,
      required Widget value,
      required int index,
    }) {
      return Expanded(
        child: FadeSlideIn(
          delay: Duration(milliseconds: 140 + index * 90),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 12,
              vertical: compact ? 9 : 11,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.26)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: Colors.white, size: 14),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                value,
              ],
            ),
          ),
        ),
      );
    }

    Widget statusPill(IconData icon, String label, int count) {
      return Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 9 : 10,
          vertical: compact ? 4 : 5,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(compact ? 16 : 20),
          border: Border.all(color: Colors.white.withOpacity(0.26)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: Colors.white),
            const SizedBox(width: 5),
            Text(
              '$label $count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    final valueStyle = TextStyle(
      color: Colors.white,
      fontSize: compact ? 15 : 16.5,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.3,
    );

    return FadeSlideIn(
      delay: const Duration(milliseconds: 70),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.fees, AppColors.homework],
          ),
          borderRadius: BorderRadius.circular(compact ? 18 : 24),
          boxShadow: [
            BoxShadow(
              color: AppColors.fees.withOpacity(compact ? 0.2 : 0.3),
              blurRadius: compact ? 13 : 20,
              offset: Offset(0, compact ? 5 : 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 18 : 24),
          child: Stack(
            children: [
              Positioned(
                top: -44,
                right: -14,
                child: Container(
                  width: 124,
                  height: 124,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.10),
                  ),
                ),
              ),
              Positioned(
                bottom: -54,
                left: -22,
                child: Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  compact ? 14 : 18,
                  compact ? 12 : 16,
                  compact ? 14 : 18,
                  compact ? 12 : 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 42,
                          width: 42,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.28),
                            ),
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_rounded,
                            color: Colors.white,
                            size: compact ? 19 : 21,
                          ),
                        ),
                        SizedBox(width: compact ? 10 : 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Fee Collection',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: compact ? 15 : 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Bills issued to students',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 9 : 10,
                            vertical: compact ? 4 : 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              compact ? 16 : 20,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(
                                  compact ? 0.08 : 0.12,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Text(
                            '${collectionPercent.round()}% collected',
                            style: const TextStyle(
                              color: AppColors.fees,
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 11 : 14),
                    Row(
                      children: [
                        glassStat(
                          icon: Icons.schedule_rounded,
                          label: 'Outstanding',
                          index: 0,
                          value: _MoneyCountUp(
                            amount: outstanding,
                            style: valueStyle,
                          ),
                        ),
                        SizedBox(width: compact ? 8 : 10),
                        glassStat(
                          icon: Icons.check_circle_rounded,
                          label: 'Collected',
                          index: 1,
                          value: _MoneyCountUp(
                            amount: collected,
                            style: valueStyle,
                          ),
                        ),
                        SizedBox(width: compact ? 8 : 10),
                        glassStat(
                          icon: Icons.receipt_long_rounded,
                          label: 'Vouchers',
                          index: 2,
                          value: CountUpText(
                            value: all.length,
                            style: valueStyle,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 10 : 13),
                    AnimatedPercentBar(
                      percent: collectionPercent,
                      color: Colors.white,
                      height: 8,
                    ),
                    SizedBox(height: compact ? 9 : 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        statusPill(
                          Icons.check_circle_rounded,
                          'Paid',
                          paidCount,
                        ),
                        statusPill(
                          Icons.schedule_rounded,
                          'Unpaid',
                          unpaidCount,
                        ),
                        statusPill(
                          Icons.warning_rounded,
                          'Overdue',
                          overdueCount,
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

  Widget _generateButton(AdminController controller) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return FadeSlideIn(
      delay: const Duration(milliseconds: 160),
      child: PressScale(
        onTap: () => _showGenerateDialog(controller),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 16,
            vertical: compact ? 10 : 13,
          ),
          decoration: BoxDecoration(
            gradient: AppColors.welcomeGradient,
            borderRadius: BorderRadius.circular(compact ? 16 : 20),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(compact ? 0.2 : 0.3),
                blurRadius: compact ? 10 : 16,
                offset: Offset(0, compact ? 4 : 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.26)),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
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
                      'Generate Fees',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 14.5 : 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Bill a class or the whole school',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterChips(List<Map<String, dynamic>> all) {
    final counts = <String, int>{
      'All': all.length,
      'Unpaid': all.where((v) => v['status'] == 'unpaid').length,
      'Paid': all.where((v) => v['status'] == 'paid').length,
      'Overdue': all.where((v) => v['status'] == 'overdue').length,
    };
    const meta = <String, (IconData, Color)>{
      'All': (Icons.receipt_long_rounded, AppColors.primary),
      'Unpaid': (Icons.schedule_rounded, Color(0xFF8B5CF6)),
      'Paid': (Icons.check_circle_rounded, AppColors.fees),
      'Overdue': (Icons.warning_rounded, AppColors.notification),
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final f in const ['All', 'Unpaid', 'Paid', 'Overdue']) ...[
            _filterChip(f, meta[f]!.$1, meta[f]!.$2, counts[f] ?? 0),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _filterChip(String label, IconData icon, Color color, int count) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final selected = label == _filter;
    return PressScale(
      onTap: () => setState(() => _filter = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, color.withOpacity(0.72)],
                )
              : LinearGradient(colors: [Colors.white, color.withOpacity(0.05)]),
          borderRadius: BorderRadius.circular(compact ? 18 : 22),
          border: Border.all(
            color: selected ? color.withOpacity(0.4) : AppColors.border,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withOpacity(compact ? 0.22 : 0.34),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [
                  BoxShadow(
                    color: color.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: selected ? Colors.white : color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.textPrimary,
                fontSize: compact ? 12 : 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 7),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 6 : 7,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? Colors.white.withOpacity(0.24)
                    : color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(compact ? 16 : 20),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: selected ? Colors.white : color,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _voucherCard(
    AdminController controller,
    Map<String, dynamic> voucher,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final name = voucher['studentName']?.toString() ?? 'Student';
    final className = voucher['className']?.toString() ?? '';
    final roll = voucher['roll']?.toString() ?? '';
    final avatarUrl = voucher['avatarUrl']?.toString() ?? '';
    final status = voucher['status']?.toString() ?? 'unpaid';
    final total = (voucher['total'] as num?)?.toInt() ?? 0;
    final isPaid = status == 'paid';

    // Status colour-coding across the whole card.
    final statusColor = switch (status) {
      'paid' => AppColors.fees,
      'overdue' => AppColors.notification,
      _ => const Color(0xFF8B5CF6),
    };
    final bandColors = switch (status) {
      'paid' => const [AppColors.fees, AppColors.homework],
      'overdue' => const [Color(0xFFE63B4E), AppColors.notification],
      _ => const [Color(0xFF6D28D9), Color(0xFF8B5CF6)],
    };
    final statusLabel = switch (status) {
      'paid' => 'Paid',
      'overdue' => 'Overdue',
      _ => 'Unpaid',
    };
    final statusIcon = switch (status) {
      'paid' => Icons.check_circle_rounded,
      'overdue' => Icons.warning_rounded,
      _ => Icons.schedule_rounded,
    };

    final classLine = [
      if (className.isNotEmpty) className,
      if (roll.isNotEmpty) 'Roll $roll',
    ].join('  •  ');

    final breakdown = [
      'Tuition ${_money((voucher['tuition'] as num?)?.toInt() ?? 0)}',
      if (((voucher['exam'] as num?)?.toInt() ?? 0) > 0)
        'Exam ${_money((voucher['exam'] as num).toInt())}',
      if (((voucher['lab'] as num?)?.toInt() ?? 0) > 0)
        'Lab ${_money((voucher['lab'] as num).toInt())}',
      if (((voucher['discount'] as num?)?.toInt() ?? 0) > 0)
        'Discount -${_money((voucher['discount'] as num).toInt())}',
    ].join('  •  ');

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, statusColor.withOpacity(0.045)],
        ),
        borderRadius: BorderRadius.circular(compact ? 18 : 24),
        border: Border.all(color: statusColor.withOpacity(0.20)),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(compact ? 0.09 : 0.14),
            blurRadius: compact ? 12 : 18,
            offset: Offset(0, compact ? 4 : 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(compact ? 18 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status-coloured gradient header band, photo overlaps it
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: compact ? 50 : 62,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: bandColors,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: -22,
                        right: 52,
                        child: Container(
                          height: 74,
                          width: 74,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.10),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -30,
                        right: -12,
                        child: Container(
                          height: 62,
                          width: 62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                      ),
                      // Elevated status pill on the band
                      Positioned(
                        top: compact ? 10 : 14,
                        right: 14,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 10 : 11,
                            vertical: compact ? 4 : 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(999),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(
                                  compact ? 0.1 : 0.16,
                                ),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon, size: 13, color: statusColor),
                              const SizedBox(width: 5),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Overlapping photo with status ring
                Positioned(
                  left: compact ? 14 : 18,
                  bottom: compact ? -21 : -26,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color.lerp(statusColor, Colors.white, 0.3)!,
                          statusColor,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: statusColor.withOpacity(compact ? 0.23 : 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.white,
                      ),
                      child: CircleAvatar(
                        radius: compact ? 21 : 26,
                        backgroundColor: statusColor.withOpacity(0.12),
                        backgroundImage: avatarUrl.isNotEmpty
                            ? NetworkImage(avatarUrl)
                            : null,
                        child: avatarUrl.isNotEmpty
                            ? null
                            : Text(
                                name.isNotEmpty ? name[0].toUpperCase() : '?',
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: compact ? 17.5 : 19,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 8 : 10),
            // Name and class sit beside the photo
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 18,
                0,
                compact ? 14 : 16,
                0,
              ),
              child: Row(
                children: [
                  SizedBox(width: compact ? 54 : 68),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 15.5 : 17,
                            fontWeight: compact
                                ? FontWeight.w700
                                : FontWeight.w800,
                          ),
                        ),
                        if (classLine.isNotEmpty)
                          Row(
                            children: [
                              Icon(
                                Icons.meeting_room_rounded,
                                size: 13,
                                color: statusColor.withOpacity(0.85),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  classLine,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: compact ? 12 : 12.5,
                                    fontWeight: FontWeight.w600,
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
            Padding(
              padding: EdgeInsets.fromLTRB(
                compact ? 14 : 18,
                compact ? 10 : 12,
                compact ? 14 : 16,
                compact ? 12 : 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _miniChip(
                        voucher['month']?.toString() ?? '',
                        AppColors.fees,
                        icon: Icons.calendar_month_rounded,
                      ),
                      _miniChip(
                        voucher['voucherNo']?.toString() ?? '',
                        AppColors.calendar,
                        icon: Icons.receipt_long_rounded,
                      ),
                      _miniChip(
                        _dueLabel(voucher['dueDate']?.toString() ?? ''),
                        status == 'overdue'
                            ? AppColors.notification
                            : AppColors.timetable,
                        icon: Icons.event_rounded,
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 10 : 13),
                  Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          statusColor.withOpacity(0.25),
                          AppColors.border,
                          AppColors.border.withOpacity(0.4),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 9 : 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Total Payable',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              _money(total),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: isPaid
                                    ? AppColors.fees
                                    : AppColors.textPrimary,
                                fontSize: compact ? 18.5 : 21,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              breakdown,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.5,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: compact ? 8 : 10),
                      if (!isPaid)
                        PressScale(
                          onTap: () => controller.markVoucherPaid(voucher),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 12 : 15,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.fees, AppColors.homework],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.fees.withOpacity(
                                    compact ? 0.22 : 0.34,
                                  ),
                                  blurRadius: 12,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Mark Paid',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: compact ? 12 : 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      PressScale(
                        onTap: () => _confirmDelete(controller, voucher),
                        child: Container(
                          height: 40,
                          width: 40,
                          decoration: BoxDecoration(
                            color: AppColors.notification.withOpacity(0.09),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: AppColors.notification.withOpacity(0.16),
                            ),
                          ),
                          child: const Icon(
                            Icons.delete_rounded,
                            color: AppColors.notification,
                            size: 19,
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
    );
  }

  Widget _miniChip(String label, Color color, {IconData? icon}) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.14), color.withOpacity(0.07)],
        ),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: color.withOpacity(0.20)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.10),
            blurRadius: 7,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    AdminController controller,
    Map<String, dynamic> voucher,
  ) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('Delete Voucher'),
        content: Text(
          'Delete voucher ${voucher['voucherNo']} for '
          '${voucher['studentName']}? The student will no longer '
          'see this bill.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteVoucher(voucher);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.notification),
            ),
          ),
        ],
      ),
    );
  }

  // Generate-fees dialog: pick a class (or the whole school), a
  // month and the amounts — one voucher per student is created
  // and appears on each student's Fee screen.
  void _showGenerateDialog(AdminController controller) {
    final now = DateTime.now();
    final months = [
      for (var i = 0; i < 6; i++)
        DateFormat('MMMM yyyy').format(DateTime(now.year, now.month + i)),
    ];
    var selectedClass = 'All Classes';
    var selectedMonth = months.first;
    var dueDate = DateTime(now.year, now.month, 10);
    final tuitionCtrl = TextEditingController(text: '4500');
    final examCtrl = TextEditingController(text: '500');
    final labCtrl = TextEditingController(text: '300');
    final discountCtrl = TextEditingController(text: '0');

    int amount(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

    Widget amountField(String label, TextEditingController c) {
      return Expanded(
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: label,
            prefixText: 'Rs ',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      );
    }

    Get.dialog(
      StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            backgroundColor: AppColors.white,
            title: const Text('Generate Fees'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Class',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  DropdownButton<String>(
                    value: selectedClass,
                    isExpanded: true,
                    items: [
                      const DropdownMenuItem(
                        value: 'All Classes',
                        child: Text('All Classes (whole school)'),
                      ),
                      for (final c in controller.classes)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedClass = value;
                          // Pre-fill the class's saved fee structure.
                          final structure = controller.feeStructures[value];
                          if (structure != null) {
                            tuitionCtrl.text = '${structure['tuition']}';
                            examCtrl.text = '${structure['exam']}';
                            labCtrl.text = '${structure['lab']}';
                          }
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Month',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  DropdownButton<String>(
                    value: selectedMonth,
                    isExpanded: true,
                    items: [
                      for (final m in months)
                        DropdownMenuItem(value: m, child: Text(m)),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          selectedMonth = value;
                          final parsed = DateFormat('MMMM yyyy').parse(value);
                          dueDate = DateTime(parsed.year, parsed.month, 10);
                        });
                      }
                    },
                  ),
                  if (selectedClass == 'All Classes' &&
                      controller.feeStructuresReady.value) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Each class will be billed at its own saved fee '
                      'structure. The amounts below are only a fallback '
                      'for classes without one.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      amountField('Tuition', tuitionCtrl),
                      const SizedBox(width: 10),
                      amountField('Exam', examCtrl),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      amountField('Lab', labCtrl),
                      const SizedBox(width: 10),
                      amountField('Discount', discountCtrl),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(
                        Icons.event_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Due date: ${DateFormat('dd MMM yyyy').format(dueDate)}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: dueDate,
                            firstDate: DateTime(now.year - 1),
                            lastDate: DateTime(now.year + 2),
                          );
                          if (picked != null) {
                            setDialogState(() => dueDate = picked);
                          }
                        },
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  final total =
                      amount(tuitionCtrl) +
                      amount(examCtrl) +
                      amount(labCtrl) -
                      amount(discountCtrl);
                  if (total <= 0) {
                    Get.snackbar(
                      'Fees',
                      'The total amount must be more than zero.',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                    return;
                  }
                  Get.back();
                  controller.generateFees(
                    className: selectedClass,
                    month: selectedMonth,
                    dueDate: dueDate,
                    tuition: amount(tuitionCtrl),
                    exam: amount(examCtrl),
                    lab: amount(labCtrl),
                    discount: amount(discountCtrl),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.fees,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Generate'),
              ),
            ],
          );
        },
      ),
    );
  }

  // Fee Structure + Defaulters report tiles.
  Widget _feesToolsRow(AdminController controller) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    Widget toolTile(
      IconData icon,
      String label,
      String subtitle,
      Color color,
      VoidCallback onTap,
      int index,
    ) {
      return Expanded(
        child: FadeSlideIn(
          delay: Duration(milliseconds: 200 + index * 80),
          child: PressScale(
            onTap: onTap,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                compact ? 12 : 13,
                compact ? 10 : 12,
                11,
                compact ? 10 : 12,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, color.withOpacity(0.06)],
                ),
                borderRadius: BorderRadius.circular(compact ? 16 : 20),
                border: Border.all(color: color.withOpacity(0.18)),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(compact ? 0.08 : 0.12),
                    blurRadius: compact ? 9 : 14,
                    offset: Offset(0, compact ? 4 : 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [color, color.withOpacity(0.68)],
                      ),
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(compact ? 0.21 : 0.32),
                          blurRadius: 9,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(icon, color: Colors.white, size: 19),
                  ),
                  SizedBox(width: compact ? 8 : 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 12.5 : 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: color.withOpacity(0.7),
                    size: 19,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        toolTile(
          Icons.tune_rounded,
          'Fee Structure',
          'Class-wise amounts',
          AppColors.primary,
          () => _showFeeStructureDialog(controller),
          0,
        ),
        SizedBox(width: compact ? 8 : 10),
        toolTile(
          Icons.assignment_late_rounded,
          'Defaulters',
          'Who has not paid',
          AppColors.notification,
          () => _showDefaultersDialog(controller),
          1,
        ),
      ],
    );
  }

  // Set each class's tuition / exam / lab amounts once; Generate
  // Fees then bills every class at its own structure.
  void _showFeeStructureDialog(AdminController controller) {
    if (!controller.feeStructuresReady.value) {
      Get.snackbar(
        'Fee Structure',
        'Run supabase/phase3b_fee_structures.sql in the Supabase '
            'SQL Editor first, then pull down to refresh.',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );
      return;
    }

    final fields = <String, List<TextEditingController>>{};
    for (final className in controller.classes) {
      final structure = controller.feeStructures[className];
      fields[className] = [
        TextEditingController(text: '${structure?['tuition'] ?? 4500}'),
        TextEditingController(text: '${structure?['exam'] ?? 500}'),
        TextEditingController(text: '${structure?['lab'] ?? 300}'),
      ];
    }

    Widget smallField(String label, TextEditingController c) {
      return Expanded(
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: label,
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      );
    }

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('Class-wise Fee Structure'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Set the monthly amounts for each class. Generate '
                  'Fees will bill every class at its own structure.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                for (final className in controller.classes) ...[
                  Text(
                    className,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      smallField('Tuition', fields[className]![0]),
                      const SizedBox(width: 8),
                      smallField('Exam', fields[className]![1]),
                      const SizedBox(width: 8),
                      smallField('Lab', fields[className]![2]),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              int amount(TextEditingController c) =>
                  int.tryParse(c.text.trim()) ?? 0;
              final structures = <String, Map<String, int>>{
                for (final entry in fields.entries)
                  entry.key: {
                    'tuition': amount(entry.value[0]),
                    'exam': amount(entry.value[1]),
                    'lab': amount(entry.value[2]),
                  },
              };
              final saved = await controller.saveFeeStructures(structures);
              if (saved) Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.fees,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Save Structure'),
          ),
        ],
      ),
    );
  }

  // Who has not paid: totals per class, then every defaulter
  // with a Mark Paid shortcut.
  void _showDefaultersDialog(AdminController controller) {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('Defaulters Report'),
        content: SizedBox(
          width: 560,
          child: Obx(() {
            final byClass = controller.defaultersByClass;
            final list = controller.defaulters;
            if (list.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'No defaulters — every issued bill is paid. 🎉',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              );
            }
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.notification.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total outstanding: '
                          '${_money(controller.totalOutstanding)}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final row in byClass)
                          Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${row['className']} • '
                                  '${row['count']} student'
                                  '${row['count'] == 1 ? '' : 's'}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  _money(row['amount'] as int),
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  for (final v in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${v['studentName']}',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${v['className']} • Roll ${v['roll']} • '
                                  '${v['month']} • '
                                  '${v['status'] == 'overdue' ? 'Overdue' : 'Unpaid'}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _money(v['total'] as int),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => controller.markVoucherPaid(v),
                            child: const Text('Mark Paid'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }
}

/// Rupee amount that counts up when it appears.
class _MoneyCountUp extends StatelessWidget {
  final int amount;
  final TextStyle style;

  const _MoneyCountUp({required this.amount, required this.style});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: amount),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Text(
        'Rs ${NumberFormat('#,###').format(value)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}
