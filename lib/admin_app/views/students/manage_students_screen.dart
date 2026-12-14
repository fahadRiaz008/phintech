import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

class ManageStudentsScreen extends StatefulWidget {
  const ManageStudentsScreen({super.key});

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  String _selectedClass = 'All Classes';

  AdminController get _controller => Get.isRegistered<AdminController>()
      ? Get.find<AdminController>()
      : Get.put(AdminController());

  @override
  void initState() {
    super.initState();
    // Fresh data (incl. profile photos) every time this screen opens.
    Future.microtask(() => _controller.refreshLists());
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onPressed: () => _showStudentForm(controller),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text(
          'Admit Student',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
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
                    title: 'Students & Admissions',
                    subtitle: 'Every student record, all in one place ✦',
                    icon: Icons.school_rounded,
                    gradientColors: [AppColors.homework, AppColors.calendar],
                    onBack: _goBack,
                  ),
                ),
                // Summary band + class filter: side by side on
                // wide screens, stacked on mobile.
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 14 : 16,
                    compact ? 11 : 14,
                    compact ? 14 : 16,
                    4,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final band = Obx(
                        () => GlassSummaryBand(
                          title: 'Admissions',
                          subtitle: 'Every student record, all in one place',
                          icon: Icons.school_rounded,
                          gradientColors: const [
                            AppColors.homework,
                            AppColors.calendar,
                          ],
                          stats: [
                            GlassStat(
                              icon: Icons.groups_rounded,
                              label: 'Students',
                              value: controller.students.length,
                            ),
                            GlassStat(
                              icon: Icons.meeting_room_rounded,
                              label: 'Classes',
                              value: controller.classes.length,
                            ),
                            GlassStat(
                              icon: Icons.person_add_rounded,
                              label: 'In Selected Class',
                              value: _selectedClass == 'All Classes'
                                  ? controller.students.length
                                  : controller.students
                                        .where(
                                          (st) =>
                                              st['className'] == _selectedClass,
                                        )
                                        .length,
                            ),
                          ],
                        ),
                      );
                      if (constraints.maxWidth >= 900) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: band),
                            SizedBox(width: compact ? 12 : 16),
                            SizedBox(
                              width: 330,
                              child: _filterCard(controller),
                            ),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          band,
                          SizedBox(height: compact ? 9 : 12),
                          _filterCard(controller),
                        ],
                      );
                    },
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    final filtered = _selectedClass == 'All Classes'
                        ? controller.students.toList()
                        : controller.students
                              .where((s) => s['className'] == _selectedClass)
                              .toList();

                    if (filtered.isEmpty) {
                      return const GlassEmptyState(
                        icon: Icons.school_rounded,
                        title: 'No students found',
                        subtitle:
                            'Admit a student with the button below, or pick '
                            'another class.',
                        color: AppColors.homework,
                      );
                    }
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        // Multi-column card grid on wide screens,
                        // single column on mobile (natural-height
                        // Wrap cards, so nothing can overflow).
                        final width =
                            constraints.maxWidth - (compact ? 28 : 32);
                        final columns = width >= 1120
                            ? 3
                            : (width >= 760 ? 2 : 1);
                        final gap = compact ? 10.0 : 16.0;
                        final cardWidth =
                            (width - (columns - 1) * gap) / columns;
                        return RefreshIndicator(
                          onRefresh: controller.refreshLists,
                          color: AppColors.homework,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              compact ? 14 : 16,
                              compact ? 8 : 10,
                              compact ? 14 : 16,
                              96,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _sectionHeader(
                                  _selectedClass == 'All Classes'
                                      ? 'All Students'
                                      : _selectedClass,
                                  filtered.length,
                                  AppColors.homework,
                                  hint: 'Tap a card for the full record',
                                ),
                                Wrap(
                                  spacing: gap,
                                  runSpacing: gap,
                                  children: [
                                    for (var i = 0; i < filtered.length; i++)
                                      SizedBox(
                                        width: cardWidth,
                                        child: StaggeredItem(
                                          index: i,
                                          child: _studentCard(
                                            controller,
                                            filtered[i],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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

  /// Modern class filter card: gradient icon tile, labelled
  /// dropdown and a live count caption.
  Widget _filterCard(AdminController controller) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Obx(() {
      final items = <String>['All Classes', ...controller.classes];
      if (!items.contains(_selectedClass)) {
        _selectedClass = 'All Classes';
      }
      final shown = _selectedClass == 'All Classes'
          ? controller.students.length
          : controller.students
                .where((st) => st['className'] == _selectedClass)
                .length;
      return Container(
        padding: EdgeInsets.fromLTRB(
          compact ? 12 : 14,
          compact ? 10 : 12,
          compact ? 12 : 14,
          compact ? 10 : 12,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.white,
              AppColors.homework.withValues(alpha: 0.045),
            ],
          ),
          borderRadius: BorderRadius.circular(compact ? 18 : 22),
          border: Border.all(color: AppColors.homework.withValues(alpha: 0.16)),
          boxShadow: [
            BoxShadow(
              color: AppColors.homework.withValues(alpha: 0.10),
              blurRadius: compact ? 12 : 18,
              offset: Offset(0, compact ? 4 : 7),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              height: compact ? 40 : 46,
              width: compact ? 40 : 46,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.homework, AppColors.calendar],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.homework.withValues(
                      alpha: compact ? 0.23 : 0.35,
                    ),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(
                Icons.filter_list_rounded,
                color: Colors.white,
                size: compact ? 19 : 22,
              ),
            ),
            SizedBox(width: compact ? 10 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'FILTER BY CLASS',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedClass,
                      isExpanded: true,
                      isDense: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.homework,
                      ),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 14 : 15,
                        fontWeight: FontWeight.w800,
                      ),
                      items: items
                          .map(
                            (c) => DropdownMenuItem<String>(
                              value: c,
                              child: Text(
                                c,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedClass = value);
                        }
                      },
                    ),
                  ),
                  Text(
                    'Showing $shown student${shown == 1 ? '' : 's'}',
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
          ],
        ),
      );
    });
  }

  Widget _studentCard(AdminController controller, Map<String, String> student) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final name = student['name'] ?? '';
    final avatarUrl = student['avatarUrl'] ?? '';
    final fatherName = student['fatherName'] ?? '';
    final guardianPhone = student['guardianPhone'] ?? '';
    final className = student['className'] ?? '';
    final roll = student['roll'] ?? '';
    final email = student['email'] ?? '';
    final admissionNo = student['admissionNo'] ?? '';

    return _PressLift(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.white,
              AppColors.homework.withValues(alpha: 0.035),
            ],
          ),
          borderRadius: BorderRadius.circular(compact ? 20 : 26),
          border: Border.all(color: AppColors.homework.withValues(alpha: 0.16)),
          boxShadow: [
            BoxShadow(
              color: AppColors.homework.withValues(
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
                              right: 100,
                              child: _bandPill(
                                Icons.school_rounded,
                                className.isNotEmpty ? className : 'Student',
                              ),
                            ),
                            Positioned(
                              top: compact ? 9 : 15,
                              right: 14,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _glassAction(
                                    Icons.edit_rounded,
                                    () => _showStudentForm(
                                      controller,
                                      existing: student,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _glassAction(
                                    Icons.delete_rounded,
                                    () => _confirmDelete(controller, student),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: compact ? 14 : 18,
                        bottom: compact ? -22 : -28,
                        child: _ringAvatar(name, avatarUrl, AppColors.homework),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Name and email sit beside the photo, roll
                  // number tile on the right.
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
                                  AppColors.primary.withValues(alpha: 0.14),
                                  AppColors.primary.withValues(alpha: 0.06),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.primary.withValues(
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
                                    color: AppColors.primary,
                                    fontSize: compact ? 15 : 16,
                                    fontWeight: FontWeight.w900,
                                    height: 1,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'roll no',
                                  style: TextStyle(
                                    color: AppColors.primary.withValues(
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
                        if (className.isNotEmpty ||
                            roll.isNotEmpty ||
                            admissionNo.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (className.isNotEmpty)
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
                          if (className.isNotEmpty ||
                              roll.isNotEmpty ||
                              admissionNo.isNotEmpty)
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
                                  AppColors.homework.withValues(alpha: 0.06),
                                  AppColors.calendar.withValues(alpha: 0.035),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.homework.withValues(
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

  Widget _glassAction(IconData icon, VoidCallback onTap) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 34,
        width: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.22),
          border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: 17),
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

  InputDecoration _fieldDecoration(
    String label,
    IconData icon, {
    IconData? suffixIcon,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(icon, size: 19, color: AppColors.primary),
      suffixIcon: suffixIcon == null
          ? null
          : Icon(suffixIcon, size: 19, color: AppColors.calendar),
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 1.6),
    );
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
        title: Text(student['name'] ?? 'Student'),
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

  void _showStudentForm(
    AdminController controller, {
    Map<String, String>? existing,
  }) {
    final nameCtrl = TextEditingController(text: existing?['name'] ?? '');
    final emailCtrl = TextEditingController(text: existing?['email'] ?? '');
    final passwordCtrl = TextEditingController();
    final rollCtrl = TextEditingController(text: existing?['roll'] ?? '');
    final fatherCtrl = TextEditingController(
      text: existing?['fatherName'] ?? '',
    );
    final phoneCtrl = TextEditingController(
      text: existing?['guardianPhone'] ?? '',
    );
    final addressCtrl = TextEditingController(text: existing?['address'] ?? '');
    String gender = existing?['gender'] ?? '';
    if (!['', 'Male', 'Female', 'Other'].contains(gender)) gender = '';
    String dob = existing?['dob'] ?? '';
    String className =
        existing?['className'] ??
        (controller.classes.isNotEmpty ? controller.classes.first : 'Class 1');
    if (!controller.classes.contains(className) &&
        controller.classes.isNotEmpty) {
      className = controller.classes.first;
    }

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
        title: Text(existing == null ? 'Admit Student' : 'Edit Student'),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: _fieldDecoration(
                      'Full Name',
                      Icons.person_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _fieldDecoration('Email', Icons.mail_rounded),
                  ),
                  const SizedBox(height: 12),
                  if (existing == null)
                    TextField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: _fieldDecoration(
                        'Password (the student will log in with this)',
                        Icons.lock_rounded,
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: rollCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _fieldDecoration('Roll No', Icons.tag_rounded),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: className,
                    decoration: _fieldDecoration(
                      'Class',
                      Icons.meeting_room_rounded,
                    ),
                    items: controller.classes
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c,
                            child: Text(c),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => className = value);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: gender.isEmpty ? null : gender,
                    decoration: _fieldDecoration('Gender', Icons.wc_rounded),
                    items: const [
                      DropdownMenuItem(value: 'Male', child: Text('Male')),
                      DropdownMenuItem(value: 'Female', child: Text('Female')),
                      DropdownMenuItem(value: 'Other', child: Text('Other')),
                    ],
                    onChanged: (value) {
                      setDialogState(() => gender = value ?? '');
                    },
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    readOnly: true,
                    controller: TextEditingController(
                      text: dob.isEmpty
                          ? ''
                          : (DateTime.tryParse(dob) != null
                                ? DateFormat(
                                    'dd MMM yyyy',
                                  ).format(DateTime.parse(dob))
                                : dob),
                    ),
                    decoration: _fieldDecoration(
                      'Date of Birth',
                      Icons.cake_rounded,
                      suffixIcon: Icons.calendar_month_rounded,
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.tryParse(dob) ??
                            DateTime(DateTime.now().year - 10),
                        firstDate: DateTime(1990),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setDialogState(
                          () => dob = DateFormat('yyyy-MM-dd').format(picked),
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: fatherCtrl,
                    decoration: _fieldDecoration(
                      'Father / Guardian Name',
                      Icons.family_restroom_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Guardian Phone',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressCtrl,
                    maxLines: 2,
                    decoration: _fieldDecoration('Address', Icons.home_rounded),
                  ),
                ],
              );
            },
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
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 13),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w800),
            ),
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty ||
                  emailCtrl.text.trim().isEmpty) {
                Get.snackbar(
                  'Required',
                  'Please enter name and email',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              if (existing == null && passwordCtrl.text.length < 6) {
                Get.snackbar(
                  'Required',
                  'Password must be at least 6 characters',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              final data = <String, String>{
                'name': nameCtrl.text.trim(),
                'email': emailCtrl.text.trim(),
                'password': passwordCtrl.text,
                'roll': rollCtrl.text.trim(),
                'className': className,
                'fatherName': fatherCtrl.text.trim(),
                'guardianPhone': phoneCtrl.text.trim(),
                'address': addressCtrl.text.trim(),
                'dob': dob,
                'gender': gender,
                if (existing?['admissionNo'] != null)
                  'admissionNo': existing!['admissionNo']!,
              };
              if (existing == null) {
                controller.admitStudent(data);
              } else {
                controller.updateStudent(existing, data);
              }
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(AdminController controller, Map<String, String> student) {
    Get.defaultDialog(
      radius: 24,
      backgroundColor: AppColors.white,
      titleStyle: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
      middleTextStyle: const TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13.5,
        height: 1.45,
      ),
      cancelTextColor: AppColors.textSecondary,
      title: 'Delete Student',
      middleText:
          'Are you sure you want to delete ${student['name'] ?? 'this student'}?',
      textCancel: 'Cancel',
      textConfirm: 'Delete',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.notification,
      onConfirm: () {
        controller.deleteStudent(student);
        Get.back();
      },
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
