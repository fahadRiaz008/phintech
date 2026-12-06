import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';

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
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: const Text(
          'Students & Admissions',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        onPressed: () => _showStudentForm(controller),
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Admit Student'),
      ),
      body: Column(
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
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final student = filtered[index];
                  final name = student['name'] ?? '';
                  final avatarUrl = student['avatarUrl'] ?? '';
                  final fatherName = student['fatherName'] ?? '';
                  final guardianPhone = student['guardianPhone'] ?? '';

                  return GestureDetector(
                    onTap: () => _showStudentDetails(student),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor:
                                AppColors.homework.withOpacity(0.12),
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
                                      color: AppColors.homework,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${student['className'] ?? ''}  •  Roll ${student['roll'] ?? ''}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                  ),
                                ),
                                if (fatherName.isNotEmpty)
                                  Text(
                                    'Father: $fatherName',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                if (guardianPhone.isNotEmpty)
                                  Text(
                                    guardianPhone,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                Text(
                                  student['email'] ?? '',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_rounded,
                                color: AppColors.primary),
                            onPressed: () =>
                                _showStudentForm(controller, existing: student),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_rounded,
                                color: AppColors.notification),
                            onPressed: () => _confirmDelete(controller, student),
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
                        labelText: 'Password (student isi se login kare ga)',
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
                  'Password kam az kam 6 characters ka rakhen',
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
