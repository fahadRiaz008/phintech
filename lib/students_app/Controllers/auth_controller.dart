import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/views/admin_dashboard/admin_dashboard.dart';
import 'package:phintech/login/login_view.dart';
import 'package:phintech/students_app/views/student_dashboard/std_dashboard_screen.dart';
import 'package:phintech/teachers_app/views/TeacherDashboard/TeacherDashboard.dart';

enum UserRole { student, teacher, admin }

class AuthController extends GetxController {
  // Login
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Signup
  final nameController = TextEditingController();
  final studentIdController = TextEditingController();
  final classController = TextEditingController();

  // Selected role on the login / signup screens.
  final selectedRole = UserRole.student.obs;

  bool get isStudent => selectedRole.value == UserRole.student;
  bool get isTeacher => selectedRole.value == UserRole.teacher;
  bool get isAdmin => selectedRole.value == UserRole.admin;

  String get roleName {
    switch (selectedRole.value) {
      case UserRole.student:
        return 'Student';
      case UserRole.teacher:
        return 'Teacher';
      case UserRole.admin:
        return 'Admin';
    }
  }

  // Password
  final hidePassword = true.obs;

  // Loading
  final isLoading = false.obs;

  void changeRole(UserRole role) {
    selectedRole.value = role;
  }

  void changePasswordVisibility() {
    hidePassword.value = !hidePassword.value;
  }

  // Navigates to the correct dashboard based on the selected role.
  void _goToDashboard() {
    switch (selectedRole.value) {
      case UserRole.student:
        Get.offAll(() => StdDashboardScreen());
        break;
      case UserRole.teacher:
        Get.offAll(() => const TeacherDashboard());
        break;
      case UserRole.admin:
        Get.offAll(() => const AdminDashboard());
        break;
    }
  }

  Future<void> login() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      Get.snackbar(
        'Required',
        'Please enter email and password',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;

    await Future.delayed(
      const Duration(seconds: 1),
    );

    isLoading.value = false;

    _goToDashboard();
  }

  Future<void> signup() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      Get.snackbar(
        'Required',
        'Please fill all required fields',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;

    await Future.delayed(
      const Duration(seconds: 1),
    );

    isLoading.value = false;

    Get.snackbar(
      'Success',
      'Account created successfully',
      snackPosition: SnackPosition.BOTTOM,
    );

    _goToDashboard();
  }

  void logout() {
    emailController.clear();
    passwordController.clear();

    Get.offAll(
      () => const LoginView(),
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    studentIdController.dispose();
    classController.dispose();

    super.onClose();
  }
}