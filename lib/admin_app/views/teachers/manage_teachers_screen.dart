import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

class ManageTeachersScreen extends StatelessWidget {
  const ManageTeachersScreen({super.key});

  AdminController get _controller => Get.isRegistered<AdminController>()
      ? Get.find<AdminController>()
      : Get.put(AdminController());

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final controller = _controller;
    // Fresh data (incl. profile photos) every time this screen opens.
    Future.microtask(() => controller.refreshLists());

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onPressed: () => _showTeacherForm(context, controller),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text(
          'Add Teacher',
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
                    title: 'Teachers',
                    subtitle: 'Our teachers — the pride of our school ✦',
                    icon: Icons.person_rounded,
                    gradientColors: [AppColors.primary, Color(0xFF12808C)],
                    onBack: _goBack,
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    if (controller.teachers.isEmpty) {
                      return const GlassEmptyState(
                        icon: Icons.person_rounded,
                        title: 'No teachers yet',
                        subtitle: 'Tap the + button to add your first teacher.',
                      );
                    }
                    final assignedCount = controller.teachers.fold<int>(
                      0,
                      (sum, t) =>
                          sum +
                          (((t['assignedClasses'] as List?)?.length) ?? 0),
                    );
                    final unassigned = controller.teachers
                        .where(
                          (t) =>
                              ((t['assignedClasses'] as List?)?.isEmpty ??
                              true),
                        )
                        .length;
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        // Multi-column card grid on wide screens,
                        // single column on mobile. A Wrap of
                        // natural-height cards: no fixed extents,
                        // so cards can never overflow their cell.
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
                          color: AppColors.primary,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              compact ? 14 : 16,
                              compact ? 11 : 14,
                              compact ? 14 : 16,
                              96,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GlassSummaryBand(
                                  title: 'Teaching Staff',
                                  subtitle:
                                      'Our teachers — the pride of our school',
                                  icon: Icons.person_rounded,
                                  gradientColors: const [
                                    AppColors.primary,
                                    Color(0xFF12808C),
                                  ],
                                  stats: [
                                    GlassStat(
                                      icon: Icons.people_rounded,
                                      label: 'Teachers',
                                      value: controller.teachers.length,
                                    ),
                                    GlassStat(
                                      icon: Icons.meeting_room_rounded,
                                      label: 'Class Assignments',
                                      value: assignedCount,
                                    ),
                                    GlassStat(
                                      icon: Icons.school_rounded,
                                      label: 'Classes',
                                      value: controller.classes.length,
                                    ),
                                  ],
                                ),
                                SizedBox(height: compact ? 12 : 18),
                                _sectionHeader(
                                  compact,
                                  'All Teachers',
                                  controller.teachers.length,
                                  AppColors.primary,
                                  hint: unassigned > 0
                                      ? '$unassigned without a class yet'
                                      : 'Every teacher has a class',
                                ),
                                Wrap(
                                  spacing: gap,
                                  runSpacing: gap,
                                  children: [
                                    for (
                                      var i = 0;
                                      i < controller.teachers.length;
                                      i++
                                    )
                                      SizedBox(
                                        width: cardWidth,
                                        child: StaggeredItem(
                                          index: i,
                                          child: _teacherCard(
                                            context,
                                            controller,
                                            controller.teachers[i],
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

  Widget _teacherCard(
    BuildContext context,
    AdminController controller,
    Map<String, dynamic> teacher,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final assigned =
        (teacher['assignedClasses'] as List?)?.cast<String>() ?? <String>[];
    final name = teacher['name']?.toString() ?? '';
    final avatarUrl = teacher['avatarUrl']?.toString() ?? '';
    final phone = teacher['phone']?.toString() ?? '';
    final qualification = teacher['qualification']?.toString() ?? '';
    final subject = teacher['subject']?.toString() ?? '';
    final experience = teacher['experience']?.toString() ?? '';
    final email = teacher['email']?.toString() ?? '';
    // Each teacher's band carries their subject colour, so the
    // staff list colour-codes itself at a glance.
    final color = SubjectColors.of(subject);

    return _PressLift(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.white, color.withValues(alpha: 0.035)],
          ),
          borderRadius: BorderRadius.circular(compact ? 20 : 26),
          border: Border.all(color: color.withValues(alpha: 0.16)),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: compact ? 0.08 : 0.13),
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
              onTap: () => _showTeacherDetails(teacher),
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
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color.lerp(color, Colors.black, 0.10)!,
                              color.withValues(alpha: 0.78),
                            ],
                          ),
                        ),
                        child: Stack(
                          children: [
                            ..._bandDecor(),
                            Positioned(
                              top: compact ? 11 : 16,
                              right: 100,
                              child: _bandPill(
                                compact,
                                SubjectColors.iconOf(subject),
                                subject.isNotEmpty ? subject : 'Teacher',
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
                                    () => _showTeacherForm(
                                      context,
                                      controller,
                                      existing: teacher,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _glassAction(
                                    Icons.delete_rounded,
                                    () => _confirmDelete(controller, teacher),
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
                        child: _ringAvatar(compact, name, avatarUrl, color),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Name and email sit beside the photo, with an
                  // assigned-classes count tile on the right.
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
                                  compact,
                                  Icons.mail_rounded,
                                  email,
                                  color: color,
                                ),
                            ],
                          ),
                        ),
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
                                color.withValues(alpha: 0.14),
                                color.withValues(alpha: 0.06),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: color.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${assigned.length}',
                                style: TextStyle(
                                  color: color,
                                  fontSize: compact ? 15 : 16,
                                  fontWeight: FontWeight.w900,
                                  height: 1,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                assigned.length == 1 ? 'class' : 'classes',
                                style: TextStyle(
                                  color: color.withValues(alpha: 0.85),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                ),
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
                        if (subject.isNotEmpty ||
                            qualification.isNotEmpty ||
                            experience.isNotEmpty)
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              if (subject.isNotEmpty)
                                SubjectPill(subject: subject),
                              if (qualification.isNotEmpty)
                                _miniChip(
                                  compact,
                                  qualification,
                                  AppColors.calendar,
                                  icon: Icons.workspace_premium_rounded,
                                ),
                              if (experience.isNotEmpty)
                                _miniChip(
                                  compact,
                                  '$experience yrs experience',
                                  AppColors.timetable,
                                  icon: Icons.timeline_rounded,
                                ),
                            ],
                          ),
                        if (phone.isNotEmpty || assigned.isNotEmpty) ...[
                          if (subject.isNotEmpty ||
                              qualification.isNotEmpty ||
                              experience.isNotEmpty)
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
                                  color.withValues(alpha: 0.06),
                                  color.withValues(alpha: 0.025),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: color.withValues(alpha: 0.10),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (phone.isNotEmpty)
                                  _infoRow(
                                    compact,
                                    Icons.phone_rounded,
                                    phone,
                                    color: AppColors.fees,
                                  ),
                                if (assigned.isNotEmpty) ...[
                                  if (phone.isNotEmpty)
                                    const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: assigned
                                        .map(
                                          (c) => _miniChip(
                                            compact,
                                            c,
                                            AppColors.primary,
                                            icon: Icons.meeting_room_rounded,
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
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

  Widget _sectionHeader(
    bool compact,
    String title,
    int count,
    Color color, {
    String? hint,
  }) {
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

  Widget _miniChip(bool compact, String label, Color color, {IconData? icon}) {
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
    bool compact,
    IconData icon,
    String text, {
    Color color = AppColors.primary,
  }) {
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
  Widget _bandPill(bool compact, IconData icon, String label) {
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
  Widget _ringAvatar(bool compact, String name, String avatarUrl, Color color) {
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

  void _showTeacherDetails(Map<String, dynamic> teacher) {
    String v(String key) {
      final value = teacher[key]?.toString() ?? '';
      return value.isEmpty ? '—' : value;
    }

    final experience = v('experience');
    final joiningRaw = teacher['joiningDate']?.toString() ?? '';
    final joining = joiningRaw.isEmpty
        ? '—'
        : (DateTime.tryParse(joiningRaw) != null
              ? DateFormat('dd MMM yyyy').format(DateTime.parse(joiningRaw))
              : joiningRaw);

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
        title: Text(teacher['name']?.toString() ?? 'Teacher'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _detailRow('Email', v('email')),
              _detailRow('Subject', v('subject')),
              _detailRow('Phone', v('phone')),
              _detailRow('Qualification', v('qualification')),
              _detailRow(
                'Experience',
                experience == '—' ? '—' : '$experience years',
              ),
              _detailRow('Gender', v('gender')),
              _detailRow('Joining Date', joining),
              _detailRow('Address', v('address')),
              _detailRow(
                'Assigned Classes',
                ((teacher['assignedClasses'] as List?)?.join(', ') ?? '')
                        .toString()
                        .isEmpty
                    ? '—'
                    : (teacher['assignedClasses'] as List).join(', '),
              ),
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

  void _showTeacherForm(
    BuildContext context,
    AdminController controller, {
    Map<String, dynamic>? existing,
  }) {
    String val(String key) => existing?[key]?.toString() ?? '';

    final nameCtrl = TextEditingController(text: val('name'));
    final emailCtrl = TextEditingController(text: val('email'));
    final passwordCtrl = TextEditingController();
    final subjectCtrl = TextEditingController(text: val('subject'));
    final phoneCtrl = TextEditingController(text: val('phone'));
    final qualificationCtrl = TextEditingController(text: val('qualification'));
    final experienceCtrl = TextEditingController(text: val('experience'));
    final addressCtrl = TextEditingController(text: val('address'));
    String gender = val('gender');
    if (!['', 'Male', 'Female', 'Other'].contains(gender)) gender = '';
    String joiningDate = val('joiningDate');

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
        title: Text(existing == null ? 'Add Teacher' : 'Edit Teacher'),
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
                        'Password (the teacher will log in with this)',
                        Icons.lock_rounded,
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: subjectCtrl,
                    decoration: _fieldDecoration(
                      'Subject',
                      Icons.menu_book_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: _fieldDecoration('Phone', Icons.phone_rounded),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: qualificationCtrl,
                    decoration: _fieldDecoration(
                      'Qualification (e.g. M.Sc, B.Ed)',
                      Icons.workspace_premium_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: experienceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _fieldDecoration(
                      'Experience (years)',
                      Icons.timeline_rounded,
                    ),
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
                      text: joiningDate.isEmpty
                          ? ''
                          : (DateTime.tryParse(joiningDate) != null
                                ? DateFormat(
                                    'dd MMM yyyy',
                                  ).format(DateTime.parse(joiningDate))
                                : joiningDate),
                    ),
                    decoration: _fieldDecoration(
                      'Joining Date',
                      Icons.calendar_month_rounded,
                      suffixIcon: Icons.calendar_month_rounded,
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate:
                            DateTime.tryParse(joiningDate) ?? DateTime.now(),
                        firstDate: DateTime(1990),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setDialogState(
                          () => joiningDate = DateFormat(
                            'yyyy-MM-dd',
                          ).format(picked),
                        );
                      }
                    },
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
              final data = <String, dynamic>{
                'name': nameCtrl.text.trim(),
                'email': emailCtrl.text.trim(),
                'password': passwordCtrl.text,
                'subject': subjectCtrl.text.trim(),
                'phone': phoneCtrl.text.trim(),
                'qualification': qualificationCtrl.text.trim(),
                'experience': experienceCtrl.text.trim(),
                'gender': gender,
                'address': addressCtrl.text.trim(),
                'joiningDate': joiningDate,
                'assignedClasses': existing != null
                    ? (existing['assignedClasses'] as List?)?.cast<String>() ??
                          <String>[]
                    : <String>[],
              };
              if (existing == null) {
                controller.addTeacher(data);
              } else {
                controller.updateTeacher(existing, data);
              }
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(
    AdminController controller,
    Map<String, dynamic> teacher,
  ) {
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
      title: 'Delete Teacher',
      middleText:
          'Are you sure you want to delete ${teacher['name']?.toString() ?? 'this teacher'}?',
      textCancel: 'Cancel',
      textConfirm: 'Delete',
      confirmTextColor: AppColors.white,
      buttonColor: AppColors.notification,
      onConfirm: () {
        controller.deleteTeacher(teacher);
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
