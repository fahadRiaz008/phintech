import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/students_app/widgets/custom_button.dart';
import 'package:phintech/students_app/widgets/custom_input_field.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/web_layout.dart';

class SignupView extends StatelessWidget {
  const SignupView({super.key});

  static const purple = AppColors.primary;
  static const violet = Color(0xFF777AF5); // welcomeGradient end
  static const dark = AppColors.textPrimary;
  static const muted = AppColors.textSecondary;
  static const bg = AppColors.background;

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final web = MediaQuery.of(context).size.width >= kWebBreakpoint;

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          // Decorative background (one bubble gently floats)
          Positioned(
            top: -100,
            right: -90,
            child: GentleFloat(child: _bubble(260, const Color(0xFFEDEFFF))),
          ),
          Positioned(
            bottom: -100,
            left: -80,
            child: _bubble(230, const Color(0xFFEDEFFF)),
          ),

          // Full-screen layout — everything fits without scrolling,
          // sections animate in one after another.
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: web
                          ? EdgeInsets.zero
                          : const EdgeInsets.fromLTRB(22, 12, 22, 16),
                    child: AuthWebShell(
                      child: Column(
                mainAxisSize: web ? MainAxisSize.min : MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button and branding (on web the shell's
                  // left panel carries the branding instead)
                  if (!web)
                    FadeSlideIn(
                    child: Row(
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
                        Container(
                          height: 38,
                          width: 38,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: violet.withAlpha(35),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/images/phintech_logo.jpeg',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(
                              Icons.school_rounded,
                              color: purple,
                              size: 20,
                            ),
                          ),
                        ),
                        const SizedBox(width: 9),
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
                  ),

                  if (!web) const SizedBox(height: 16),

                  // Heading (gradient card on mobile; clean heading
                  // on web, with a back button since the mobile
                  // header row is hidden there)
                  if (web)
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 200),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          IconButton(
                            onPressed: Get.back,
                            style: IconButton.styleFrom(
                              backgroundColor: bg,
                              foregroundColor: purple,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const SizedBox(height: 18),
                          Obx(
                            () => Text(
                              'Create ${auth.roleName} Account',
                              style: const TextStyle(
                                fontSize: 30,
                                height: 1.12,
                                fontWeight: FontWeight.w900,
                                color: dark,
                                letterSpacing: -.7,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Your journey towards success begins here.',
                            style: TextStyle(color: muted, fontSize: 13.5),
                          ),
                        ],
                      ),
                    )
                  else
                    FadeSlideIn(
                    delay: const Duration(milliseconds: 120),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: AppColors.welcomeGradient,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: purple.withAlpha(40),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(25),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Obx(
                                  () => Text(
                                    'Create ${auth.roleName} Account',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      height: 1.15,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Your journey towards success begins here.',
                                  style: TextStyle(
                                    color: Colors.white.withAlpha(220),
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: web ? 26 : 14),

                  // Form (card on mobile, plain on web)
                  FadeSlideIn(
                    delay: const Duration(milliseconds: 240),
                    child: Container(
                      padding: web ? EdgeInsets.zero : const EdgeInsets.all(16),
                      decoration: web
                          ? null
                          : BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: AppColors.border,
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
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: dark,
                            ),
                          ),

                          const SizedBox(height: 14),

                          CustomInputField(
                            label: 'Full Name',
                            hint: 'Enter your full name',
                            controller: auth.nameController,
                            icon: Icons.person_outline_rounded,
                          ),

                          Obx(() {
                            if (!auth.isStudent) {
                              return const SizedBox.shrink();
                            }

                            return Column(
                              children: [
                                const SizedBox(height: 10),
                                CustomInputField(
                                  label: 'Student ID',
                                  hint: 'Enter student ID',
                                  controller: auth.studentIdController,
                                  icon: Icons.badge_outlined,
                                ),
                                const SizedBox(height: 10),
                                CustomInputField(
                                  label: 'Class',
                                  hint: 'e.g. 10th',
                                  controller: auth.classController,
                                  icon: Icons.class_outlined,
                                ),
                              ],
                            );
                          }),

                          const SizedBox(height: 10),

                          CustomInputField(
                            label: 'Email Address',
                            hint: 'Enter your email',
                            controller: auth.emailController,
                            icon: Icons.alternate_email_rounded,
                            keyboardType: TextInputType.emailAddress,
                          ),

                          const SizedBox(height: 10),

                          CustomInputField(
                            label: 'Password',
                            hint: 'Create a password',
                            controller: auth.passwordController,
                            icon: Icons.lock_outline_rounded,
                            isPassword: true,
                          ),

                          const SizedBox(height: 16),

                          SizedBox(
                            width: double.infinity,
                            child: Obx(
                              () => CustomButton(
                                text: 'Create ${auth.roleName} Account',
                                icon: Icons.arrow_forward_rounded,
                                isLoading: auth.isLoading.value,
                                onPressed: auth.signup,
                              ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Already have an account? ',
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                ),
                              ),
                              GestureDetector(
                                onTap: Get.back,
                                child: const Text(
                                  'Login',
                                  style: TextStyle(
                                    color: purple,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (!web) const Spacer(),

                  if (!web)
                    const FadeSlideIn(
                    delay: Duration(milliseconds: 360),
                    child: Center(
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
                  ),
                ],
              )),
            ),
          ),
          ),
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
