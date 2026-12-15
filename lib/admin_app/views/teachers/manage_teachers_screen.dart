import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/people_list.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

class ManageTeachersScreen extends StatefulWidget {
  const ManageTeachersScreen({super.key});

  @override
  State<ManageTeachersScreen> createState() => _ManageTeachersScreenState();
}

class _ManageTeachersScreenState extends State<ManageTeachersScreen> {
  final _searchController = TextEditingController();
  String _query = '';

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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(Map<String, dynamic> t) => peopleSearchMatches(_query, [
    t['name'],
    t['email'],
    t['subject'],
    t['phone'],
    t['qualification'],
    ...((t['assignedClasses'] as List?) ?? const []),
  ]);

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: bandShade(AppColors.primary),
        foregroundColor: Colors.white,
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
                    gradientColors: [AppColors.primary, Color(0xFF0B6E7A)],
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
                    final filtered = controller.teachers
                        .where(_matches)
                        .toList();
                    final wide =
                        MediaQuery.sizeOf(context).width >= kWebBreakpoint;
                    final horizontal = compact ? 14.0 : 16.0;
                    final top = compact ? 11.0 : 14.0;
                    final summary = GlassSummaryBand(
                      title: 'Teaching Staff',
                      subtitle: 'Our teachers — the pride of our school',
                      icon: Icons.person_rounded,
                      gradientColors: [AppColors.primary, Color(0xFF0B6E7A)],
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
                    );
                    // Compact tiles: one column on mobile,
                    // multi-column grid on wide screens.
                    final restChildren = <Widget>[
                      PeopleSearchField(
                        controller: _searchController,
                        hintText: 'Search teachers...',
                        query: _query,
                        onChanged: (v) => setState(() => _query = v),
                        resultText:
                            'Showing ${filtered.length} of '
                            '${controller.teachers.length} teachers',
                      ),
                      SizedBox(height: compact ? 12 : 16),
                      _sectionHeader(
                        compact,
                        'All Teachers',
                        filtered.length,
                        AppColors.primary,
                        hint: unassigned > 0
                            ? '$unassigned without a class yet'
                            : 'Every teacher has a class',
                      ),
                      if (filtered.isEmpty)
                        GlassEmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No teachers match your search',
                          subtitle: 'Try a different name, subject or class.',
                        )
                      else
                        ResponsivePeopleTiles(
                          children: [
                            for (var i = 0; i < filtered.length; i++)
                              StaggeredItem(
                                index: i,
                                child: _teacherTile(
                                  context,
                                  controller,
                                  filtered[i],
                                ),
                              ),
                          ],
                        ),
                    ];
                    // Web (>=1024): summary scrolls with the list
                    // below the fixed header. Mobile/tablet
                    // (<1024): header + summary stay fixed and
                    // only search/list below scroll.
                    if (wide) {
                      return RefreshIndicator(
                        onRefresh: controller.refreshLists,
                        color: AppColors.primary,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            horizontal,
                            top,
                            horizontal,
                            420,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              summary,
                              SizedBox(height: compact ? 12 : 18),
                              ...restChildren,
                            ],
                          ),
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontal,
                            top,
                            horizontal,
                            0,
                          ),
                          child: summary,
                        ),
                        SizedBox(height: compact ? 12 : 18),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: controller.refreshLists,
                            color: AppColors.primary,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.fromLTRB(
                                horizontal,
                                0,
                                horizontal,
                                96,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: restChildren,
                              ),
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

  Widget _teacherTile(
    BuildContext context,
    AdminController controller,
    Map<String, dynamic> teacher,
  ) {
    final assigned =
        (teacher['assignedClasses'] as List?)?.cast<String>() ?? <String>[];
    final name = teacher['name']?.toString() ?? '';
    final avatarUrl = teacher['avatarUrl']?.toString() ?? '';
    final subject = teacher['subject']?.toString() ?? '';
    final email = teacher['email']?.toString() ?? '';
    final color = SubjectColors.of(subject);
    final meta = assigned.isNotEmpty
        ? assigned.join(', ')
        : (email.isNotEmpty ? email : 'No class assigned yet');

    return PersonTile(
      name: name,
      meta: meta,
      avatarUrl: avatarUrl,
      color: color,
      pillLabel: subject.isNotEmpty ? subject : 'Teacher',
      pillIcon: SubjectColors.iconOf(subject),
      onTap: () => _showTeacherDetails(teacher),
      actions: [
        PersonTileAction(
          icon: Icons.edit_rounded,
          tooltip: 'Edit teacher',
          color: AppColors.primary,
          onTap: () => _showTeacherForm(context, controller, existing: teacher),
        ),
        PersonTileAction(
          icon: Icons.delete_rounded,
          tooltip: 'Delete teacher',
          color: AppColors.notification,
          onTap: () => _confirmDelete(controller, teacher),
        ),
      ],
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
      labelStyle: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      prefixIcon: Icon(icon, size: 19, color: AppColors.primary),
      suffixIcon: suffixIcon == null
          ? null
          : Icon(suffixIcon, size: 19, color: AppColors.calendar),
      filled: true,
      fillColor: AppColors.dark ? AppColors.inputFill : AppColors.background,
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
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceRaised,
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
              backgroundColor: bandShade(AppColors.primary),
              foregroundColor: Colors.white,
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
      backgroundColor: AppColors.surfaceRaised,
      titleStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
      middleTextStyle: TextStyle(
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
      confirmTextColor: Colors.white,
      buttonColor: bandShade(AppColors.notification),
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
