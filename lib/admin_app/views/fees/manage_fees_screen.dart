import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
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
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Fees',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 19,
              ),
            ),
            Text(
              'Generate bills, track payments ✦',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width >= kWebBreakpoint
                ? double.infinity
                : 980,
          ),
          child: Obx(() {
            if (!controller.feesTableReady.value) {
              return RefreshIndicator(
                onRefresh: () async {
                  await controller.refreshLists();
                  await controller.loadFeeVouchers();
                  await controller.loadFeeStructures();
                },
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: const [
                    SizedBox(height: 120),
                    Icon(
                      Icons.payments_rounded,
                      size: 44,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(height: 14),
                    Text(
                      'Fee tables are not live yet.\n'
                      'Run supabase/phase3_fees.sql in the Supabase '
                      'SQL Editor, then pull down to refresh.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              );
            }

            final all = controller.feeVouchers;
            final filtered = _filter == 'All'
                ? all
                : all
                    .where((v) =>
                        (v['status'] as String) == _filter.toLowerCase())
                    .toList();

            return RefreshIndicator(
              onRefresh: () async {
                await controller.refreshLists();
                await controller.loadFeeVouchers();
                await controller.loadFeeStructures();
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  _summaryBanner(all),
                  if (all.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    FeeAnalyticsCard(vouchers: all),
                  ],
                  const SizedBox(height: 14),
                  _generateButton(controller),
                  const SizedBox(height: 10),
                  _feesToolsRow(controller),
                  const SizedBox(height: 14),
                  _filterChips(),
                  const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 48),
                      child: Text(
                        all.isEmpty
                            ? 'No fee vouchers yet.\nTap Generate Fees to bill a class.'
                            : 'No $_filter vouchers.',
                        textAlign: TextAlign.center,
                        style:
                            const TextStyle(color: AppColors.textSecondary),
                      ),
                    )
                  else
                    ...filtered.map((v) => _voucherCard(controller, v)),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  // Gradient summary: outstanding, collected and voucher count.
  Widget _summaryBanner(List<Map<String, dynamic>> all) {
    var outstanding = 0;
    var collected = 0;
    for (final v in all) {
      final total = (v['total'] as num?)?.toInt() ?? 0;
      if (v['status'] == 'paid') {
        collected += total;
      } else {
        outstanding += total;
      }
    }

    Widget stat(String label, String value) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withOpacity(0.85),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.fees, AppColors.homework],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.fees.withOpacity(0.28),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          stat('Outstanding', _money(outstanding)),
          stat('Collected', _money(collected)),
          stat('Vouchers', '${all.length}'),
        ],
      ),
    );
  }

  Widget _generateButton(AdminController controller) {
    return GestureDetector(
      onTap: () => _showGenerateDialog(controller),
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          gradient: AppColors.welcomeGradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.28),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text(
              'Generate Fees',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChips() {
    const filters = ['All', 'Unpaid', 'Paid', 'Overdue'];
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        itemBuilder: (context, index) {
          final f = filters[index];
          final isSelected = f == _filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f),
              selected: isSelected,
              onSelected: (_) => setState(() => _filter = f),
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.white
                    : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              backgroundColor: AppColors.white,
              selectedColor: AppColors.fees,
              side: BorderSide(
                color: isSelected ? AppColors.fees : AppColors.border,
              ),
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _voucherCard(
    AdminController controller,
    Map<String, dynamic> voucher,
  ) {
    final name = voucher['studentName']?.toString() ?? 'Student';
    final className = voucher['className']?.toString() ?? '';
    final roll = voucher['roll']?.toString() ?? '';
    final avatarUrl = voucher['avatarUrl']?.toString() ?? '';
    final status = voucher['status']?.toString() ?? 'unpaid';
    final total = (voucher['total'] as num?)?.toInt() ?? 0;
    final isPaid = status == 'paid';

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
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.fees.withOpacity(0.14)),
        boxShadow: [
          BoxShadow(
            color: AppColors.fees.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gradient header band, photo overlaps it
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 62,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.fees, AppColors.homework],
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
                      // Status pill on the right side of the band
                      Positioned(
                        top: 15,
                        right: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.22),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(statusIcon,
                                  size: 12, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                statusLabel,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Overlapping photo
                Positioned(
                  left: 18,
                  bottom: -26,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.white,
                    ),
                    child: CircleAvatar(
                      radius: 27,
                      backgroundColor: AppColors.fees.withOpacity(0.12),
                      backgroundImage: avatarUrl.isNotEmpty
                          ? NetworkImage(avatarUrl)
                          : null,
                      child: avatarUrl.isNotEmpty
                          ? null
                          : Text(
                              name.isNotEmpty
                                  ? name[0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: AppColors.fees,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Name and class sit beside the photo
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 16, 0),
              child: Row(
                children: [
                  const SizedBox(width: 66),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (classLine.isNotEmpty)
                          Text(
                            classLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _miniChip(
                        voucher['month']?.toString() ?? '',
                        AppColors.fees,
                      ),
                      _miniChip(
                        voucher['voucherNo']?.toString() ?? '',
                        AppColors.calendar,
                      ),
                      _miniChip(
                        _dueLabel(voucher['dueDate']?.toString() ?? ''),
                        status == 'overdue'
                            ? AppColors.notification
                            : AppColors.timetable,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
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
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _money(total),
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              breakdown,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!isPaid)
                        ElevatedButton.icon(
                          onPressed: () =>
                              controller.markVoucherPaid(voucher),
                          icon: const Icon(Icons.check_rounded, size: 16),
                          label: const Text('Mark Paid'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.fees,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      const SizedBox(width: 6),
                      IconButton(
                        onPressed: () =>
                            _confirmDelete(controller, voucher),
                        icon: const Icon(
                          Icons.delete_rounded,
                          color: AppColors.notification,
                          size: 20,
                        ),
                        tooltip: 'Delete voucher',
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

  Widget _miniChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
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
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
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

    int amount(TextEditingController c) =>
        int.tryParse(c.text.trim()) ?? 0;

    Widget amountField(String label, TextEditingController c) {
      return Expanded(
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: label,
            prefixText: 'Rs ',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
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
                          final parsed =
                              DateFormat('MMMM yyyy').parse(value);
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
                  final total = amount(tuitionCtrl) +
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
  // Fee Structure + Defaulters report buttons.
  Widget _feesToolsRow(AdminController controller) {
    Widget toolButton(
      IconData icon,
      String label,
      Color color,
      VoidCallback onTap,
    ) {
      return Expanded(
        child: OutlinedButton.icon(
          onPressed: onTap,
          icon: Icon(icon, size: 18, color: color),
          label: Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.white,
            side: BorderSide(color: color.withOpacity(0.45)),
            padding: const EdgeInsets.symmetric(vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        toolButton(
          Icons.tune_rounded,
          'Fee Structure',
          AppColors.primary,
          () => _showFeeStructureDialog(controller),
        ),
        const SizedBox(width: 10),
        toolButton(
          Icons.assignment_late_rounded,
          'Defaulters',
          AppColors.notification,
          () => _showDefaultersDialog(controller),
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
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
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
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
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
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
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
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
