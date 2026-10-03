import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';


class HomeView extends StatelessWidget {
  final String role;

  const HomeView({
    super.key,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: const Color(0xffF5F6FF),

      appBar: AppBar(
        title: Text(
          '$role Dashboard',
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,

        actions: [
          IconButton(
            onPressed: authController.logout,
            icon: const Icon(
              Icons.logout_rounded,
            ),
          ),
        ],
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              role == 'Student'
                  ? Icons.school_rounded
                  : Icons.person_rounded,
              size: 80,
              color: const Color(0xff667EEA),
            ),

            const SizedBox(height: 20),

            Text(
              'Welcome $role!',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xff20243A),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Dashboard will be created later.',
              style: TextStyle(
                color: Color(0xff777B91),
              ),
            ),
          ],
        ),
      ),
    );
  }
}