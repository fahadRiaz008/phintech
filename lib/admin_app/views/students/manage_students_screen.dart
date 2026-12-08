import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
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
              'Students & Admissions',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 19,
              ),
            ),
            Text(
              'Every student record, all in one place ✦',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        onPressed: () => _showStudentForm(controller),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Admit Student'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width >= kWebBreakpoint
                ? double.infinity
                : 980,
          ),
          child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Obx(() {
              final items = <String>['All Classes', ...controller.classes];
              if (!items.contains(_selectedClass)) {
                _selectedClass = 'All Classes';
              }
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedClass,
                    isExpanded: true,
                    items: items
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c,
                            child: Text(c),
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
              );
            }),
          ),
          Expanded(
            child: Obx(() {
              final filtered = _selectedClass == 'All Classes'
                  ? controller.students.toList()
                  : controller.students
                      .where((s) => s['className'] == _selectedClass)
                      .toList();

              if (filtered.isEmpty) {
                return const Center(
                  child: Text(
                    'No students found',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: controller.refreshLists,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final student = filtered[index];
                    final name = student['name'] ?? '';
                    final avatarUrl = student['avatarUrl'] ?? '';
                    final fatherName = student['fatherName'] ?? '';
                    final guardianPhone = student['guardianPhone'] ?? '';
                    final className = student['className'] ?? '';
                    final roll = student['roll'] ?? '';
                    final email = student['email'] ?? '';
                    final admissionNo = student['admissionNo'] ?? '';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.white,
                            Color.alphaBlend(
                              AppColors.homework.withOpacity(0.06),
                              AppColors.white,
                            ),
                          ],
                        ),
                        border: Border.all(
                          color: AppColors.homework.withOpacity(0.15),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.homework.withOpacity(0.10),
                            blurRadius: 18,
                            offset: const Offset(0, 7),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _showStudentDetails(student),
                            child: Stack(
                              children: [
                                // Soft glow, top-right
                                Positioned(
                                  top: -34,
                                  right: -24,
                                  child: Container(
                                    height: 110,
                                    width: 110,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.homework
                                          .withOpacity(0.07),
                                    ),
                                  ),
                                ),
                                // Gradient accent bar on the left edge
                                const Positioned(
                                  left: 0,
                                  top: 0,
                                  bottom: 0,
                                  child: SizedBox(
                                    width: 4.5,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            AppColors.homework,
                                            AppColors.calendar,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      18, 16, 14, 16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding:
                                                const EdgeInsets.all(2.5),
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  AppColors.homework,
                                                  AppColors.calendar,
                                                ],
                                              ),
                                            ),
                                            child: CircleAvatar(
                                              radius: 29,
                                              backgroundColor:
                                                  AppColors.white,
                                              backgroundImage:
                                                  avatarUrl.isNotEmpty
                                                      ? NetworkImage(
                                                          avatarUrl)
                                                      : null,
                                              child: avatarUrl.isNotEmpty
                                                  ? null
                                                  : Text(
                                                      name.isNotEmpty
                                                          ? name[0]
                                                              .toUpperCase()
                                                          : '?',
                                                      style: const TextStyle(
                                                        color: AppColors
                                                            .homework,
                                                        fontSize: 20,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                    ),
                                            ),
                                          ),
                                          const SizedBox(width: 13),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color:
                                                        AppColors.textPrimary,
                                                    fontSize: 17,
                                                    fontWeight:
                                                        FontWeight.w800,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                if (email.isNotEmpty)
                                                  _infoRow(
                                                      Icons.mail_rounded,
                                                      email),
                                                const SizedBox(height: 8),
                                                Wrap(
                                                  spacing: 6,
                                                  runSpacing: 4,
                                                  children: [
                                                    if (className.isNotEmpty)
                                                      _miniChip(
                                                          className,
                                                          AppColors
                                                              .homework),
                                                    if (roll.isNotEmpty)
                                                      _miniChip('Roll $roll',
                                                          AppColors.primary),
                                                    if (admissionNo
                                                        .isNotEmpty)
                                                      _miniChip(
                                                          'Adm $admissionNo',
                                                          AppColors.calendar),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          _roundIconButton(
                                            Icons.edit_rounded,
                                            AppColors.primary,
                                            () => _showStudentForm(
                                                controller,
                                                existing: student),
                                          ),
                                          const SizedBox(width: 6),
                                          _roundIconButton(
                                            Icons.delete_rounded,
                                            AppColors.notification,
                                            () => _confirmDelete(
                                                controller, student),
                                          ),
                                        ],
                                      ),
                                      if (fatherName.isNotEmpty ||
                                          guardianPhone.isNotEmpty) ...[
                                        const SizedBox(height: 13),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 10),
                                          decoration: BoxDecoration(
                                            color: AppColors.homework
                                                .withOpacity(0.05),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (fatherName.isNotEmpty)
                                                _infoRow(
                                                    Icons.person_rounded,
                                                    'Father: $fatherName'),
                                              if (guardianPhone.isNotEmpty)
                                                _infoRow(Icons.phone_rounded,
                                                    guardianPhone),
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
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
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

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppColors.textSecondary),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _roundIconButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34,
        width: 34,
        decoration: BoxDecoration(
          color: color.withOpacity(0.10),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 17, color: color),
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

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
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
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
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
    final fatherCtrl =
        TextEditingController(text: existing?['fatherName'] ?? '');
    final phoneCtrl =
        TextEditingController(text: existing?['guardianPhone'] ?? '');
    final addressCtrl = TextEditingController(text: existing?['address'] ?? '');
    String gender = existing?['gender'] ?? '';
    if (!['', 'Male', 'Female', 'Other'].contains(gender)) gender = '';
    String dob = existing?['dob'] ?? '';
    String className = existing?['className'] ??
        (controller.classes.isNotEmpty ? controller.classes.first : 'Class 1');
    if (!controller.classes.contains(className) &&
        controller.classes.isNotEmpty) {
      className = controller.classes.first;
    }

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: Text(existing == null ? 'Admit Student' : 'Edit Student'),
        content: SingleChildScrollView(
          child: StatefulBuilder(
            builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                  ),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  if (existing == null)
                    TextField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password (the student will log in with this)',
                      ),
                    ),
                  TextField(
                    controller: rollCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Roll No'),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: className,
                    decoration: const InputDecoration(labelText: 'Class'),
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
                    decoration: const InputDecoration(labelText: 'Gender'),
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
                              ? DateFormat('dd MMM yyyy')
                                  .format(DateTime.parse(dob))
                              : dob),
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Date of Birth',
                      suffixIcon: Icon(Icons.calendar_month_rounded),
                    ),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.tryParse(dob) ??
                            DateTime(DateTime.now().year - 10),
                        firstDate: DateTime(1990),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setDialogState(
                            () => dob = DateFormat('yyyy-MM-dd').format(picked));
                      }
                    },
                  ),
                  TextField(
                    controller: fatherCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Father / Guardian Name',
                    ),
                  ),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration:
                        const InputDecoration(labelText: 'Guardian Phone'),
                  ),
                  TextField(
                    controller: addressCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Address'),
                  ),
                ],
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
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

  void _confirmDelete(
    AdminController controller,
    Map<String, String> student,
  ) {
    Get.defaultDialog(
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
