import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/people_list.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';

class ManageStudentsScreen extends StatefulWidget {
  const ManageStudentsScreen({super.key});

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  String _selectedClass = 'All Classes';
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
                // Web (>=1024): only the header stays fixed and
                // the summary band scrolls with the list.
                // Mobile/tablet (<1024): header + summary band
                // stay fixed; filter, search and list scroll.
                Expanded(
                  child: Obx(() {
                    final filtered = controller.students
                        .where(
                          (s) =>
                              (_selectedClass == 'All Classes' ||
                                  s['className'] == _selectedClass) &&
                              _matches(s),
                        )
                        .toList();
                    final inClass = _selectedClass == 'All Classes'
                        ? controller.students.length
                        : controller.students
                              .where((s) => s['className'] == _selectedClass)
                              .length;
                    final band = GlassSummaryBand(
                      title: 'Admissions',
                      subtitle: 'Every student record, all in one place',
                      icon: Icons.school_rounded,
                      gradientColors: [AppColors.homework, AppColors.calendar],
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
                          value: inClass,
                        ),
                      ],
                    );
                    final wide =
                        MediaQuery.sizeOf(context).width >= kWebBreakpoint;
                    final horizontal = compact ? 14.0 : 16.0;
                    final top = compact ? 11.0 : 14.0;
                    // Web top block: summary band beside the class
                    // filter card on wide content widths.
                    final topBlock = LayoutBuilder(
                      builder: (context, constraints) {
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
                    );
                    final restChildren = <Widget>[
                      PeopleSearchField(
                        controller: _searchController,
                        hintText: 'Search students...',
                        query: _query,
                        color: AppColors.homework,
                        onChanged: (v) => setState(() => _query = v),
                        resultText:
                            'Showing ${filtered.length} of $inClass students',
                      ),
                      SizedBox(height: compact ? 10 : 14),
                      if (filtered.isEmpty)
                        GlassEmptyState(
                          icon: _query.isEmpty
                              ? Icons.school_rounded
                              : Icons.search_off_rounded,
                          title: _query.isEmpty
                              ? 'No students found'
                              : 'No students match your search',
                          subtitle: _query.isEmpty
                              ? 'Admit a student with the button below, or pick '
                                    'another class.'
                              : 'Try a different name, roll or admission number.',
                          color: AppColors.homework,
                        )
                      else ...[
                        _sectionHeader(
                          _selectedClass == 'All Classes'
                              ? 'All Students'
                              : _selectedClass,
                          filtered.length,
                          AppColors.homework,
                          hint: 'Tap a student for the full record',
                        ),
                        ResponsivePeopleTiles(
                          children: [
                            for (var i = 0; i < filtered.length; i++)
                              StaggeredItem(
                                index: i,
                                child: _studentTile(controller, filtered[i]),
                              ),
                          ],
                        ),
                      ],
                    ];
                    if (wide) {
                      return RefreshIndicator(
                        onRefresh: controller.refreshLists,
                        color: AppColors.homework,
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
                              topBlock,
                              SizedBox(height: compact ? 10 : 14),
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
                          child: band,
                        ),
                        SizedBox(height: compact ? 9 : 12),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: controller.refreshLists,
                            color: AppColors.homework,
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
                                children: [
                                  _filterCard(controller),
                                  SizedBox(height: compact ? 10 : 14),
                                  ...restChildren,
                                ],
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
            colors: [AppColors.white, cardTint(AppColors.homework, 0.045)],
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
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: bandGradient([
                    AppColors.homework,
                    AppColors.calendar,
                  ]),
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
                  Text(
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
                      dropdownColor: AppColors.surfaceRaised,
                      value: _selectedClass,
                      isExpanded: true,
                      isDense: true,
                      icon: Icon(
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
                    style: TextStyle(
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

  Widget _studentTile(AdminController controller, Map<String, String> student) {
    final name = student['name'] ?? '';
    final avatarUrl = student['avatarUrl'] ?? '';
    final className = student['className'] ?? '';
    final roll = student['roll'] ?? '';
    final email = student['email'] ?? '';
    final admissionNo = student['admissionNo'] ?? '';
    final metaParts = [
      if (roll.isNotEmpty) 'Roll $roll',
      if (admissionNo.isNotEmpty) 'Adm $admissionNo',
      if (roll.isEmpty && admissionNo.isEmpty && email.isNotEmpty) email,
    ];

    return PersonTile(
      name: name,
      meta: metaParts.isEmpty ? 'Student' : metaParts.join(' • '),
      avatarUrl: avatarUrl,
      color: AppColors.homework,
      pillLabel: className.isNotEmpty ? className : 'Student',
      pillIcon: Icons.school_rounded,
      onTap: () => _showStudentDetails(student),
      actions: [
        PersonTileAction(
          icon: Icons.edit_rounded,
          tooltip: 'Edit student',
          color: AppColors.primary,
          onTap: () => _showStudentForm(controller, existing: student),
        ),
        PersonTileAction(
          icon: Icons.delete_rounded,
          tooltip: 'Delete student',
          color: AppColors.notification,
          onTap: () => _confirmDelete(controller, student),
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
                    isExpanded: true,
                    dropdownColor: AppColors.surfaceRaised,
                    value: className,
                    decoration: _fieldDecoration(
                      'Class',
                      Icons.meeting_room_rounded,
                    ),
                    items: controller.classes
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c,
                            child: Text(c, overflow: TextOverflow.ellipsis),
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
      title: 'Delete Student',
      middleText:
          'Are you sure you want to delete ${student['name'] ?? 'this student'}?',
      textCancel: 'Cancel',
      textConfirm: 'Delete',
      confirmTextColor: Colors.white,
      buttonColor: bandShade(AppColors.notification),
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
