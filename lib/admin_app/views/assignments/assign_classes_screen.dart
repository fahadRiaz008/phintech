import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

/// Assign Classes palette: violet into the datesheet pink —
/// replaces the old orange, which clashed with the rest of
/// the admin panel.
const Color _assignViolet = Color(0xFF7C5CFC);

class AssignClassesScreen extends StatefulWidget {
  const AssignClassesScreen({super.key});

  @override
  State<AssignClassesScreen> createState() => _AssignClassesScreenState();
}

class _AssignClassesScreenState extends State<AssignClassesScreen> {
  Map<String, dynamic>? _selectedTeacher;

  AdminController get _controller => Get.isRegistered<AdminController>()
      ? Get.find<AdminController>()
      : Get.put(AdminController());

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
                    title: 'Assign Classes',
                    subtitle: 'Each teacher, their own classes ✦',
                    icon: Icons.assignment_ind_rounded,
                    gradientColors: [_assignViolet, AppColors.datesheet],
                    onBack: _goBack,
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    if (controller.teachers.isEmpty) {
                      return const GlassEmptyState(
                        icon: Icons.assignment_ind_rounded,
                        title: 'No teachers yet',
                        subtitle:
                            'Add a teacher first, then assign classes to '
                            'them here.',
                        color: _assignViolet,
                      );
                    }

                    // Keep the selection valid if the teacher list
                    // changes.
                    if (_selectedTeacher == null ||
                        !controller.teachers.contains(_selectedTeacher)) {
                      _selectedTeacher = controller.teachers.first;
                    }
                    final teacher = _selectedTeacher!;
                    final assigned =
                        (teacher['assignedClasses'] as List?)?.cast<String>() ??
                        <String>[];

                    return _buildAssignBody(controller, teacher, assigned);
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

  // Pretty assignment layout: summary band, a teacher selector
  // card, a gradient-band card for the selected teacher with
  // tappable class chips, and an assignment progress card. On
  // wide screens the selector + progress sit in a left column
  // beside the assignment card; on mobile everything stacks.
  Widget _buildAssignBody(
    AdminController controller,
    Map<String, dynamic> teacher,
    List<String> assigned,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final totalAssignments = controller.teachers.fold<int>(
      0,
      (sum, t) => sum + (((t['assignedClasses'] as List?)?.length) ?? 0),
    );
    final unassignedTeachers = controller.teachers
        .where((t) => ((t['assignedClasses'] as List?)?.isEmpty ?? true))
        .length;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 16,
        compact ? 11 : 14,
        compact ? 14 : 16,
        28,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassSummaryBand(
            title: 'Assign Classes',
            subtitle: 'Each teacher, their own classes',
            icon: Icons.assignment_ind_rounded,
            gradientColors: const [_assignViolet, AppColors.datesheet],
            stats: [
              GlassStat(
                icon: Icons.people_rounded,
                label: 'Teachers',
                value: controller.teachers.length,
              ),
              GlassStat(
                icon: Icons.assignment_turned_in_rounded,
                label: 'Assignments',
                value: totalAssignments,
              ),
              GlassStat(
                icon: Icons.meeting_room_rounded,
                label: 'Classes',
                value: controller.classes.length,
              ),
            ],
          ),
          SizedBox(height: compact ? 12 : 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final selector = StaggeredItem(
                index: 1,
                child: _selectorCard(controller, teacher),
              );
              final assignment = StaggeredItem(
                index: 2,
                child: _assignmentCard(controller, teacher, assigned),
              );
              final progress = StaggeredItem(
                index: 3,
                child: _progressCard(
                  controller,
                  teacher,
                  assigned,
                  unassignedTeachers,
                ),
              );
              if (constraints.maxWidth >= 900) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          selector,
                          SizedBox(height: compact ? 12 : 16),
                          progress,
                        ],
                      ),
                    ),
                    SizedBox(width: compact ? 12 : 16),
                    Expanded(flex: 6, child: assignment),
                  ],
                );
              }
              return Column(
                children: [
                  selector,
                  SizedBox(height: compact ? 12 : 16),
                  assignment,
                  SizedBox(height: compact ? 12 : 16),
                  progress,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Teacher selector card with the selected teacher's photo.
  Widget _selectorCard(
    AdminController controller,
    Map<String, dynamic> teacher,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final name = teacher['name']?.toString() ?? '';
    final avatarUrl = teacher['avatarUrl']?.toString() ?? '';
    final subject = teacher['subject']?.toString() ?? '';
    final color = SubjectColors.of(subject);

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
          colors: [AppColors.white, color.withValues(alpha: 0.045)],
        ),
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        border: Border.all(color: color.withValues(alpha: 0.16)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.10),
            blurRadius: compact ? 12 : 18,
            offset: Offset(0, compact ? 4 : 7),
          ),
        ],
      ),
      child: Row(
        children: [
          _ringAvatar(name, avatarUrl, color),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'SELECT TEACHER',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                DropdownButtonHideUnderline(
                  child: DropdownButton<Map<String, dynamic>>(
                    value: teacher,
                    isExpanded: true,
                    isDense: true,
                    icon: Icon(Icons.keyboard_arrow_down_rounded, color: color),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: compact ? 14 : 15,
                      fontWeight: FontWeight.w800,
                    ),
                    items: controller.teachers
                        .map(
                          (t) => DropdownMenuItem<Map<String, dynamic>>(
                            value: t,
                            child: Text(
                              '${t['name']?.toString() ?? ''} — ${t['subject']?.toString() ?? ''}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedTeacher = value);
                      }
                    },
                  ),
                ),
                if (subject.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: SubjectPill(subject: subject),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Assignment card: subject-coloured gradient band with the
  /// teacher's photo, then gradient class chips to tap.
  Widget _assignmentCard(
    AdminController controller,
    Map<String, dynamic> teacher,
    List<String> assigned,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final name = teacher['name']?.toString() ?? '';
    final subject = teacher['subject']?.toString() ?? '';
    final avatarUrl = teacher['avatarUrl']?.toString() ?? '';
    final color = SubjectColors.of(subject);

    return Container(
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
            color: color.withValues(alpha: compact ? 0.08 : 0.12),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        right: 16,
                        child: _bandPill(
                          Icons.check_circle_rounded,
                          '${assigned.length} of ${controller.classes.length} assigned',
                        ),
                      ),
                    ],
                  ),
                ),
                // Overlapping photo
                Positioned(
                  left: compact ? 14 : 18,
                  bottom: compact ? -22 : -28,
                  child: _ringAvatar(name, avatarUrl, color),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Name and subject sit beside the photo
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
                        if (subject.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: SubjectPill(subject: subject),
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
                compact ? 12 : 16,
                compact ? 14 : 16,
                compact ? 13 : 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 20,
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
                      Expanded(
                        child: Text(
                          'Tap a class to assign or remove it',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: compact ? 13.5 : 14.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? 10 : 13),
                  Wrap(
                    spacing: compact ? 8 : 10,
                    runSpacing: compact ? 8 : 10,
                    children: controller.classes.map((className) {
                      final isAssigned = assigned.contains(className);
                      return _classChip(className, isAssigned, color, () {
                        if (!isAssigned) {
                          controller.assignClassToTeacher(teacher, className);
                        } else {
                          controller.removeClassFromTeacher(teacher, className);
                        }
                        setState(() {});
                      });
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _classChip(
    String label,
    bool selected,
    Color color,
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
          vertical: 10,
        ),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [color, color.withValues(alpha: 0.72)],
                )
              : LinearGradient(
                  colors: [AppColors.white, color.withValues(alpha: 0.05)],
                ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? color.withValues(alpha: 0.5) : AppColors.border,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: compact ? 0.23 : 0.35),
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
              size: 15,
              color: selected ? Colors.white : color,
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
          ],
        ),
      ),
    );
  }

  /// Assignment progress: how much of the school this teacher
  /// covers, their assigned classes, and a school-wide note.
  Widget _progressCard(
    AdminController controller,
    Map<String, dynamic> teacher,
    List<String> assigned,
    int unassignedTeachers,
  ) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final total = controller.classes.length;
    final fraction = total == 0 ? 0.0 : assigned.length / total;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        compact ? 14 : 16,
        compact ? 12 : 15,
        compact ? 14 : 16,
        compact ? 12 : 15,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.white, _assignViolet.withValues(alpha: 0.05)],
        ),
        borderRadius: BorderRadius.circular(compact ? 18 : 22),
        border: Border.all(color: _assignViolet.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: _assignViolet.withValues(alpha: 0.10),
            blurRadius: compact ? 12 : 18,
            offset: Offset(0, compact ? 4 : 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_assignViolet, AppColors.datesheet],
                  ),
                  borderRadius: BorderRadius.circular(13),
                  boxShadow: [
                    BoxShadow(
                      color: _assignViolet.withValues(
                        alpha: compact ? 0.23 : 0.35,
                      ),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.assignment_turned_in_rounded,
                  color: Colors.white,
                  size: compact ? 18 : 20,
                ),
              ),
              SizedBox(width: compact ? 9 : 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assignment Progress',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: compact ? 13.5 : 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${assigned.length} of $total classes assigned',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${(fraction * 100).round()}%',
                style: TextStyle(
                  color: _assignViolet,
                  fontSize: compact ? 15.5 : 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 10 : 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 10,
              backgroundColor: _assignViolet.withValues(alpha: 0.14),
              valueColor: const AlwaysStoppedAnimation<Color>(_assignViolet),
            ),
          ),
          SizedBox(height: compact ? 10 : 13),
          if (assigned.isEmpty)
            _infoRow(
              Icons.info_rounded,
              'No classes assigned to this teacher yet.',
              color: _assignViolet,
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: assigned
                  .map(
                    (c) => _miniChip(
                      c,
                      AppColors.primary,
                      icon: Icons.meeting_room_rounded,
                    ),
                  )
                  .toList(),
            ),
          SizedBox(height: compact ? 8 : 10),
          _infoRow(
            unassignedTeachers == 0
                ? Icons.verified_rounded
                : Icons.people_rounded,
            unassignedTeachers == 0
                ? 'Every teacher has at least one class.'
                : '$unassignedTeachers teacher${unassignedTeachers == 1 ? '' : 's'} still without a class.',
            color: unassignedTeachers == 0
                ? AppColors.fees
                : AppColors.datesheet,
          ),
        ],
      ),
    );
  }

  // ----------------------------------------------------------
  // Shared presentation helpers (this screen only)
  // ----------------------------------------------------------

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
