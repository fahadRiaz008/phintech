import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/student_performance_screen.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

// Read-only class-wise student viewer for the Admin: pick a class,
// see its admitted students sorted by roll number, and tap any
// student to see their full record. (Adding/editing students lives
// in Admissions.)
class ClassStudentsScreen extends StatefulWidget {
  const ClassStudentsScreen({super.key});

  @override
  State<ClassStudentsScreen> createState() => _ClassStudentsScreenState();
}

class _ClassStudentsScreenState extends State<ClassStudentsScreen> {
  String? _selectedClass;

  AdminController get _controller => Get.isRegistered<AdminController>()
      ? Get.find<AdminController>()
      : Get.put(AdminController());

  @override
  void initState() {
    super.initState();
    // Fresh data (incl. profile photos) every time this screen opens.
    Future.microtask(() => _controller.refreshLists());
  }

  int _rollNum(Map<String, String> s) {
    final digits = (s['roll'] ?? '').replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(digits) ?? 999999;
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
                  ? double.infinity
                  : 980,
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 14 : 16,
                    compact ? 10 : 12,
                    compact ? 14 : 16,
                    0,
                  ),
                  child: ModernInnerHeader(
                    title: 'Students',
                    subtitle: 'Students of the class, in roll number order ✦',
                    icon: Icons.groups_rounded,
                    gradientColors: [AppColors.calendar, AppColors.primary],
                    onBack: _goBack,
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    final classes = controller.classes.toList();

                    if (classes.isEmpty) {
                      return const GlassEmptyState(
                        icon: Icons.meeting_room_rounded,
                        title: 'No classes yet',
                        subtitle:
                            'Classes will appear here once they are set up.',
                        color: AppColors.calendar,
                      );
                    }

                    // 'All' (the first chip) shows every student in
                    // the school.
                    final selected =
                        (_selectedClass != null &&
                            (_selectedClass == 'All' ||
                                classes.contains(_selectedClass)))
                        ? _selectedClass!
                        : 'All';

                    final students =
                        (selected == 'All'
                              ? controller.students.toList()
                              : controller.students
                                    .where((s) => s['className'] == selected)
                                    .toList())
                          ..sort((a, b) {
                            if (selected == 'All') {
                              final byClass = (a['className'] ?? '').compareTo(
                                b['className'] ?? '',
                              );
                              if (byClass != 0) return byClass;
                            }
                            final byRoll = _rollNum(a).compareTo(_rollNum(b));
                            return byRoll != 0
                                ? byRoll
                                : (a['name'] ?? '').compareTo(b['name'] ?? '');
                          });

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            compact ? 14 : 16,
                            compact ? 11 : 14,
                            compact ? 14 : 16,
                            4,
                          ),
                          child: GlassSummaryBand(
                            title: 'Students',
                            subtitle:
                                'Students of the class, in roll number order',
                            icon: Icons.groups_rounded,
                            gradientColors: const [
                              AppColors.calendar,
                              AppColors.primary,
                            ],
                            stats: [
                              GlassStat(
                                icon: Icons.groups_rounded,
                                label: 'Total Students',
                                value: controller.students.length,
                              ),
                              GlassStat(
                                icon: Icons.meeting_room_rounded,
                                label: 'Classes',
                                value: classes.length,
                              ),
                              GlassStat(
                                icon: Icons.filter_list_rounded,
                                label: selected == 'All'
                                    ? 'Showing All'
                                    : selected,
                                value: students.length,
                              ),
                            ],
                          ),
                        ),
                        // Class selector chips: gradient selected
                        // state with a live student count per class.
                        SizedBox(
                          height: compact ? 52 : 56,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.fromLTRB(
                              compact ? 14 : 16,
                              8,
                              compact ? 14 : 16,
                              8,
                            ),
                            itemCount: classes.length + 1,
                            itemBuilder: (context, index) {
                              final cls = index == 0
                                  ? 'All'
                                  : classes[index - 1];
                              final isSelected = cls == selected;
                              final count = cls == 'All'
                                  ? controller.students.length
                                  : controller.students
                                        .where((s) => s['className'] == cls)
                                        .length;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: _classChip(
                                  cls == 'All' ? 'All Classes' : cls,
                                  count,
                                  isSelected,
                                  () => setState(() => _selectedClass = cls),
                                ),
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            compact ? 14 : 16,
                            8,
                            compact ? 14 : 16,
                            0,
                          ),
                          child: _sectionHeader(
                            selected == 'All' ? 'All Classes' : selected,
                            students.length,
                            AppColors.calendar,
                            hint: 'In roll number order',
                          ),
                        ),
                        Expanded(
                          child: students.isEmpty
                              ? GlassEmptyState(
                                  icon: Icons.school_rounded,
                                  title: selected == 'All'
                                      ? 'No student has been admitted yet'
                                      : 'No student in this class yet',
                                  subtitle:
                                      'Admitted students will appear here in '
                                      'roll number order.',
                                  color: AppColors.calendar,
                                )
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    // Multi-column card grid on wide
                                    // screens, single column on
                                    // mobile (natural-height Wrap
                                    // cards, so nothing overflows).
                                    final width =
                                        constraints.maxWidth -
                                        (compact ? 28 : 32);
                                    final columns = width >= 1120
                                        ? 3
                                        : (width >= 760 ? 2 : 1);
                                    final gap = compact ? 10.0 : 16.0;
                                    final cardWidth =
                                        (width - (columns - 1) * gap) / columns;
                                    return RefreshIndicator(
                                      onRefresh: controller.refreshLists,
                                      color: AppColors.calendar,
                                      child: SingleChildScrollView(
                                        physics:
                                            const AlwaysScrollableScrollPhysics(),
                                        padding: EdgeInsets.fromLTRB(
                                          compact ? 14 : 16,
                                          2,
                                          compact ? 14 : 16,
                                          28,
                                        ),
                                        child: Wrap(
                                          spacing: gap,
                                          runSpacing: gap,
                                          children: [
                                            for (
                                              var i = 0;
                                              i < students.length;
                                              i++
                                            )
                                              SizedBox(
                                                width: cardWidth,
                                                child: StaggeredItem(
                                                  index: i,
                                                  child: _studentCard(
                                                    students[i],
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static void _goBack() => Get.back();

  Widget _classChip(
    String label,
    int count,
    bool selected,
    VoidCallback onTap,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return PressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 14,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.calendar, AppColors.primary],
                )
              : LinearGradient(
                  colors: [
                    AppColors.white,
                    AppColors.calendar.withValues(alpha: 0.05),
                  ],
                ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.calendar.withValues(alpha: 0.5)
                : AppColors.border,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.calendar.withValues(
                      alpha: compact ? 0.23 : 0.35,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.meeting_room_rounded,
              size: 14,
              color: selected ? Colors.white : AppColors.calendar,
            ),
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
                    ? Colors.white.withValues(alpha: 0.24)
                    : AppColors.calendar.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.calendar,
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

  Widget _studentCard(Map<String, String> student) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final name = student['name'] ?? '';
    final avatarUrl = student['avatarUrl'] ?? '';
    final fatherName = student['fatherName'] ?? '';
    final guardianPhone = student['guardianPhone'] ?? '';
    final roll = student['roll'] ?? '';
    final admissionNo = student['admissionNo'] ?? '';
    final className = student['className'] ?? '';
    final email = student['email'] ?? '';
    final showClass = _selectedClass == null || _selectedClass == 'All';

    return _PressLift(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.white,
              AppColors.calendar.withValues(alpha: 0.035),
            ],
          ),
          borderRadius: BorderRadius.circular(compact ? 20 : 26),
          border: Border.all(color: AppColors.calendar.withValues(alpha: 0.16)),
          boxShadow: [
            BoxShadow(
              color: AppColors.calendar.withValues(
                alpha: compact ? 0.08 : 0.12,
              ),
              blurRadius: compact ? 14 : 22,
              offset: Offset(0, compact ? 6 : 9),
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(compact ? 20 : 26),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _showStudentDetails(student),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gradient header band, photo overlaps it
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        height: compact ? 52 : 68,
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.homework, AppColors.calendar],
                          ),
                        ),
                        child: Stack(
                          children: [
                            ..._bandDecor(),
                            Positioned(
                              top: compact ? 11 : 16,
                              right: 58,
                              child: _bandPill(
                                Icons.tag_rounded,
                                roll.isNotEmpty ? 'Roll $roll' : 'Student',
                              ),
                            ),
                            Positioned(
                              top: compact ? 9 : 15,
                              right: 14,
                              child: Container(
                                height: 34,
                                width: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withValues(alpha: 0.22),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.30),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.chevron_right_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: compact ? 14 : 18,
                        bottom: compact ? -22 : -28,
                        child: _ringAvatar(name, avatarUrl, AppColors.calendar),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Name (and email) beside the photo, roll tile
                  // on the right.
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      compact ? 14 : 18,
                      0,
                      compact ? 14 : 16,
                      0,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: compact ? 56 : 70),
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
                                  letterSpacing: -0.2,
                                ),
                              ),
                              if (email.isNotEmpty)
                                _infoRow(
                                  Icons.mail_rounded,
                                  email,
                                  color: AppColors.calendar,
                                ),
                            ],
                          ),
                        ),
                        if (roll.isNotEmpty) ...[
                          SizedBox(width: compact ? 8 : 10),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 9 : 10,
                              vertical: compact ? 6 : 7,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.calendar.withValues(alpha: 0.14),
                                  AppColors.calendar.withValues(alpha: 0.06),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.calendar.withValues(
                                  alpha: 0.18,
                                ),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  roll,
                                  maxLines: 1,
                                  style: TextStyle(
                                    color: AppColors.calendar,
                                    fontSize: compact ? 15 : 16,
                                    fontWeight: FontWeight.w900,
                                    height: 1,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'roll no',
                                  style: TextStyle(
                                    color: AppColors.calendar.withValues(
                                      alpha: 0.85,
                                    ),
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
                        if (admissionNo.isNotEmpty ||
                            roll.isNotEmpty ||
                            (showClass && className.isNotEmpty))
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (showClass && className.isNotEmpty)
                                _miniChip(
                                  className,
                                  AppColors.homework,
                                  icon: Icons.meeting_room_rounded,
                                ),
                              if (roll.isNotEmpty)
                                _miniChip(
                                  'Roll $roll',
                                  AppColors.primary,
                                  icon: Icons.tag_rounded,
                                ),
                              if (admissionNo.isNotEmpty)
                                _miniChip(
                                  'Adm $admissionNo',
                                  AppColors.calendar,
                                  icon: Icons.badge_rounded,
                                ),
                            ],
                          ),
                        if (fatherName.isNotEmpty ||
                            guardianPhone.isNotEmpty) ...[
                          if (admissionNo.isNotEmpty ||
                              roll.isNotEmpty ||
                              (showClass && className.isNotEmpty))
                            SizedBox(height: compact ? 9 : 12),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 10 : 12,
                              vertical: compact ? 7 : 9,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.calendar.withValues(alpha: 0.06),
                                  AppColors.homework.withValues(alpha: 0.035),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.calendar.withValues(
                                  alpha: 0.10,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (fatherName.isNotEmpty)
                                  _infoRow(
                                    Icons.person_rounded,
                                    'Father: $fatherName',
                                    color: AppColors.homework,
                                  ),
                                if (guardianPhone.isNotEmpty)
                                  _infoRow(
                                    Icons.phone_rounded,
                                    guardianPhone,
                                    color: AppColors.fees,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  // Shared presentation helpers (this screen only)
  // ----------------------------------------------------------

  Widget _sectionHeader(String title, int count, Color color, {String? hint}) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 9 : 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 22,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color, color.withValues(alpha: 0.55)],
              ),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: compact ? 14.5 : 15.5,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 7 : 8,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.16),
                  color.withValues(alpha: 0.08),
                ],
              ),
              borderRadius: BorderRadius.circular(compact ? 16 : 20),
              border: Border.all(color: color.withValues(alpha: 0.22)),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          if (hint != null) ...[
            SizedBox(width: compact ? 8 : 10),
            Expanded(
              child: Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniChip(String label, Color color, {IconData? icon}) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 9,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.07),
          ],
        ),
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(color: color.withValues(alpha: 0.20)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: color),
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

  Widget _infoRow(
    IconData icon,
    String text, {
    Color color = AppColors.primary,
  }) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Container(
            height: 26,
            width: 26,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.16),
                  color.withValues(alpha: 0.07),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.16)),
            ),
            child: Icon(icon, size: 13, color: color),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: compact ? 12 : 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Frosted glass pill sitting on a card's gradient band.
  Widget _bandPill(IconData icon, String label) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 9 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Gradient-ringed avatar overlapping the card band.
  Widget _ringAvatar(String name, String avatarUrl, Color color) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, color.withValues(alpha: 0.55)],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: compact ? 0.23 : 0.35),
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
          backgroundColor: color.withValues(alpha: 0.12),
          backgroundImage: avatarUrl.isNotEmpty
              ? NetworkImage(avatarUrl)
              : null,
          child: avatarUrl.isNotEmpty
              ? null
              : Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: color,
                    fontSize: compact ? 17.5 : 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
        ),
      ),
    );
  }

  /// Decorative circles + sheen shared by the Style B bands.
  List<Widget> _bandDecor() {
    return [
      Positioned(
        top: -24,
        right: 58,
        child: Container(
          height: 78,
          width: 78,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
          ),
        ),
      ),
      Positioned(
        bottom: -34,
        right: -14,
        child: Container(
          height: 66,
          width: 66,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
      ),
      Positioned(
        top: -30,
        left: 92,
        child: Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.07),
          ),
        ),
      ),
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.18),
                Colors.white.withValues(alpha: 0.0),
              ],
              stops: const [0.0, 0.55],
            ),
          ),
        ),
      ),
    ];
  }

  void _showStudentDetails(Map<String, String> student) {
    String v(String key) {
      final value = student[key] ?? '';
      return value.isEmpty ? '—' : value;
    }

    final dobRaw = student['dob'] ?? '';
    final dob = dobRaw.isEmpty
        ? '—'
        : (DateTime.tryParse(dobRaw) != null
              ? DateFormat('dd MMM yyyy').format(DateTime.parse(dobRaw))
              : dobRaw);
    final avatarUrl = student['avatarUrl'] ?? '';
    final name = student['name'] ?? 'Student';

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: AppColors.border),
        ),
        titlePadding: const EdgeInsets.fromLTRB(22, 20, 22, 6),
        contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 6),
        actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        titleTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.homework.withValues(alpha: 0.12),
              backgroundImage: avatarUrl.isNotEmpty
                  ? NetworkImage(avatarUrl)
                  : null,
              child: avatarUrl.isNotEmpty
                  ? null
                  : Text(
                      name.isNotEmpty ? name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: AppColors.homework,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Class', v('className')),
              _detailRow('Roll No', v('roll')),
              _detailRow('Admission No', v('admissionNo')),
              _detailRow('Email', v('email')),
              _detailRow('Father / Guardian', v('fatherName')),
              _detailRow('Guardian Phone', v('guardianPhone')),
              _detailRow('Gender', v('gender')),
              _detailRow('Date of Birth', dob),
              _detailRow('Address', v('address')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () {
              Get.back();
              Get.to(
                () => StudentPerformanceScreen(
                  student: StudentInfo(
                    id: student['id'] ?? '',
                    name: name,
                    roll: student['roll'] ?? '',
                    className: student['className'] ?? '',
                    avatarUrl: avatarUrl,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.insights_rounded, size: 17),
            label: const Text('Performance'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.attendance,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.055),
            AppColors.calendar.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Presentation-only press/hover feedback: a gentle scale on
/// press and a soft lift on hover (web). Uses [Listener] and
/// [MouseRegion] so it never competes with the card's own tap
/// targets (InkWell, edit/delete buttons) in the gesture arena.
class _PressLift extends StatefulWidget {
  final Widget child;
  const _PressLift({required this.child});

  @override
  State<_PressLift> createState() => _PressLiftState();
}

class _PressLiftState extends State<_PressLift> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(
            0,
            _pressed ? 0 : (_hovered ? -3 : 0),
            0,
          ),
          child: AnimatedScale(
            scale: _pressed ? 0.985 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
