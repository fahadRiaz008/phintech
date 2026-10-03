import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/students_app/widgets/custom_button.dart';
import 'package:phintech/students_app/widgets/custom_input_field.dart';


class SignupView extends StatelessWidget {
  const SignupView({super.key});

  static const purple = Color(0xFF4B20A8);
  static const violet = Color(0xFF7040E8);
  static const dark = Color(0xFF171329);
  static const muted = Color(0xFF817B91);
  static const bg = Color(0xFFF7F5FF);

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          // Decorative background
          Positioned(
            top: -100,
            right: -90,
            child: _bubble(260, const Color(0xFFDCD0FF)),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: _bubble(230, const Color(0xFFE4DAFF)),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button and branding
                  Row(
                    children: [
                      IconButton(
                        onPressed: Get.back,
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: purple,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      const SizedBox(width: 10),
                      const Icon(
                        Icons.school_rounded,
                        color: purple,
                        size: 29,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'PHINTECH SCHOOL',
                        style: TextStyle(
                          color: dark,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          letterSpacing: .5,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 27),

                  // Heading
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(23),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF321078), violet],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: purple.withAlpha(40),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.auto_awesome_rounded,
                          color: Color(0xFFE3D7FF),
                          size: 29,
                        ),
                        const SizedBox(height: 14),
                        Obx(
                          () => Text(
                            auth.isStudent.value
                                ? 'Create Student\nAccount'
                                : 'Create Teacher\nAccount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 29,
                              height: 1.2,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Your journey towards learning and success begins here.',
                          style: TextStyle(
                            color: Colors.white.withAlpha(220),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 23),

                  // Form
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: const Color(0xFFEAE4FA),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: purple.withAlpha(14),
                          blurRadius: 25,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Your Information',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: dark,
                          ),
                        ),
                        const SizedBox(height: 7),
                        const Text(
                          'Fill in the details below to get started.',
                          style: TextStyle(
                            fontSize: 12,
                            color: muted,
                          ),
                        ),

                        const SizedBox(height: 23),

                        CustomInputField(
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          controller: auth.nameController,
                          icon: Icons.person_outline_rounded,
                        ),

                        const SizedBox(height: 18),

                        Obx(() {
                          if (!auth.isStudent.value) {
                            return const SizedBox.shrink();
                          }

                          return Column(
                            children: [
                              CustomInputField(
                                label: 'Student ID',
                                hint: 'Enter student ID',
                                controller: auth.studentIdController,
                                icon: Icons.badge_outlined,
                              ),
                              const SizedBox(height: 18),
                              CustomInputField(
                                label: 'Class',
                                hint: 'e.g. 10th',
                                controller: auth.classController,
                                icon: Icons.class_outlined,
                              ),
                              const SizedBox(height: 18),
                            ],
                          );
                        }),

                        CustomInputField(
                          label: 'Email Address',
                          hint: 'Enter your email',
                          controller: auth.emailController,
                          icon: Icons.alternate_email_rounded,
                          keyboardType: TextInputType.emailAddress,
                        ),

                        const SizedBox(height: 18),

                        CustomInputField(
                          label: 'Password',
                          hint: 'Create a password',
                          controller: auth.passwordController,
                          icon: Icons.lock_outline_rounded,
                          isPassword: true,
                        ),

                        const SizedBox(height: 25),

                        SizedBox(
                          width: double.infinity,
                          child: Obx(
                            () => CustomButton(
                              text: auth.isStudent.value
                                  ? 'Create Student Account'
                                  : 'Create Teacher Account',
                              icon: Icons.arrow_forward_rounded,
                              isLoading: auth.isLoading.value,
                              onPressed: auth.signup,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 23),

                  Center(
                    child: GestureDetector(
                      onTap: Get.back,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: const Color(0xFFEAE4FA),
                          ),
                        ),
                        child: const Text.rich(
                          TextSpan(
                            text: 'Already have an account? ',
                            style: TextStyle(
                              fontSize: 12,
                              color: muted,
                            ),
                            children: [
                              TextSpan(
                                text: 'Login',
                                style: TextStyle(
                                  color: purple,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      'LEARN. GROW. SUCCEED.',
                      style: TextStyle(
                        color: muted,
                        fontSize: 10,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _bubble(double size, Color color) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: color.withAlpha(110),
        shape: BoxShape.circle,
      ),
    );
  }
}