import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/people_list.dart';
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
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(Map<String, String> st) => peopleSearchMatches(_query, [
    st['name'],
    st['email'],
    st['className'],
    st['roll'],
    st['admissionNo'],
    st['fatherName'],
    st['guardianPhone'],
  ]);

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
                      return GlassEmptyState(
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

                    final visible = students.where(_matches).toList();

                    final summary = Padding(
                      padding: EdgeInsets.fromLTRB(
                        compact ? 14 : 16,
                        compact ? 11 : 14,
                        compact ? 14 : 16,
                        4,
                      ),
                      child: GlassSummaryBand(
                        title: 'Students',
                        subtitle: 'Students of the class, in roll number order',
                        icon: Icons.groups_rounded,
                        gradientColors: [AppColors.calendar, AppColors.primary],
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
                            label: selected == 'All' ? 'Showing All' : selected,
                            value: students.length,
                          ),
                        ],
                      ),
                    );
                    final rest = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                            4,
                            compact ? 14 : 16,
                            0,
                          ),
                          child: PeopleSearchField(
                            controller: _searchController,
                            hintText: 'Search students...',
                            query: _query,
                            color: AppColors.calendar,
                            onChanged: (v) => setState(() => _query = v),
                            resultText:
                                'Showing ${visible.length} of '
                                '${students.length} students',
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
                            visible.length,
                            AppColors.calendar,
                            hint: 'In roll number order',
                          ),
                        ),
                        if (visible.isEmpty)
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              compact ? 14 : 16,
                              10,
                              compact ? 14 : 16,
                              28,
                            ),
                            child: GlassEmptyState(
                              icon: _query.isEmpty
                                  ? Icons.school_rounded
                                  : Icons.search_off_rounded,
                              title: _query.isNotEmpty
                                  ? 'No students match your search'
                                  : (selected == 'All'
                                        ? 'No student has been admitted yet'
                                        : 'No student in this class yet'),
                              subtitle: _query.isNotEmpty
                                  ? 'Try a different name, roll or '
                                        'admission number.'
                                  : 'Admitted students will appear here in '
                                        'roll number order.',
                              color: AppColors.calendar,
                            ),
                          )
                        else
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              compact ? 14 : 16,
                              2,
                              compact ? 14 : 16,
                              28,
                            ),
                            child: ResponsivePeopleTiles(
                              children: [
                                for (var i = 0; i < visible.length; i++)
                                  StaggeredItem(
                                    index: i,
                                    child: _studentTile(visible[i]),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    );
                    // Web (>=1024): summary scrolls with the list
                    // below the fixed header. Mobile/tablet
                    // (<1024): header + summary stay fixed and
                    // only the chips/search/list below scroll.
                    final wide =
                        MediaQuery.sizeOf(context).width >= kWebBreakpoint;
                    if (wide) {
                      return RefreshIndicator(
                        onRefresh: controller.refreshLists,
                        color: AppColors.calendar,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 420),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [summary, rest],
                          ),
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        summary,
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: controller.refreshLists,
                            color: AppColors.calendar,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 32),
                              child: rest,
                            ),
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
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: bandGradient([AppColors.calendar, AppColors.primary]),
                )
              : LinearGradient(
                  colors: [AppColors.white, cardTint(AppColors.calendar, 0.05)],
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
                    color: AppColors.shadow.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 230),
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
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary,
                    fontSize: compact ? 12 : 13,
                    fontWeight: FontWeight.w800,
                  ),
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
      ),
    );
  }

  Widget _studentTile(Map<String, String> student) {
    final name = student['name'] ?? '';
    final avatarUrl = student['avatarUrl'] ?? '';
    final roll = student['roll'] ?? '';
    final admissionNo = student['admissionNo'] ?? '';
    final className = student['className'] ?? '';
    final email = student['email'] ?? '';
    final metaParts = [
      if (className.isNotEmpty) className,
      if (admissionNo.isNotEmpty) 'Adm $admissionNo',
      if (className.isEmpty && admissionNo.isEmpty && email.isNotEmpty) email,
    ];

    return PersonTile(
      name: name,
      meta: metaParts.isEmpty ? 'Student' : metaParts.join(' • '),
      avatarUrl: avatarUrl,
      color: AppColors.calendar,
      pillLabel: roll.isNotEmpty ? 'Roll $roll' : 'Student',
      pillIcon: Icons.tag_rounded,
      onTap: () => _showStudentDetails(student),
      actions: [
        PersonTileAction(
          icon: Icons.insights_rounded,
          tooltip: 'Performance',
          color: AppColors.attendance,
          onTap: () => Get.to(
            () => StudentPerformanceScreen(
              student: StudentInfo(
                id: student['id'] ?? '',
                name: name,
                roll: roll,
                className: className,
                avatarUrl: avatarUrl,
              ),
            ),
          ),
        ),
      ],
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
          Expanded(
            flex: 3,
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
              flex: 2,
              child: Text(
                hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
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
        backgroundColor: AppColors.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: BorderSide(color: AppColors.border),
        ),
        titlePadding: const EdgeInsets.fromLTRB(22, 20, 22, 6),
        contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 6),
        actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        titleTextStyle: TextStyle(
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
                  : Icon(
                      Icons.school_rounded,
                      color: AppColors.homework,
                      size: 21,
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
              backgroundColor: bandShade(AppColors.attendance),
              foregroundColor: Colors.white,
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
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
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
