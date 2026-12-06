import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/utils/CustomWidgets/custom_dashboard_card.dart';

import 'package:phintech/widgets/account_drawer.dart';
import 'package:phintech/widgets/animated_widgets.dart';

import '../../controllers/admin_controller.dart';
import '../assignments/assign_classes_screen.dart';
import '../overview/school_overview_screen.dart';
import '../students/manage_students_screen.dart';
import '../teachers/manage_teachers_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning 👋';
    if (hour < 17) return 'Good Afternoon ☀️';
    return 'Good Evening 🌙';
  }

  String _todayLabel() {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final now = DateTime.now();
    return '${days[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminController());

    final mq = MediaQuery.of(context);
    final clampedScale = mq.textScaler.scale(1.0).clamp(0.9, 1.1);
    final hPad = (mq.size.width * 0.05).clamp(16.0, 24.0);
    final gap = (mq.size.height * 0.013).clamp(8.0, 14.0);

    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(clampedScale)),
      child: Scaffold(
        backgroundColor: AppColors.background,
        drawer: const AccountDrawer(roleLabel: 'Admin'),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, gap, hPad, gap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                SizedBox(height: gap * 1.2),
                Expanded(
                  flex: 3,
                  child: FadeSlideIn(child: _buildWelcomeBanner(controller)),
                ),
                SizedBox(height: gap * 1.2),
                _sectionLabel('Quick Access'),
                SizedBox(height: gap * 0.9),
                Expanded(
                  flex: 7,
                  child: Column(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 210),title: 'Teachers',
                                subtitle: 'Manage teachers',
                                icon: Icons.person_rounded,
                                color: AppColors.classes,
                                onTap: () =>
                                    Get.to(() => const ManageTeachersScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 300),title: 'Students',
                                subtitle: 'Manage students',
                                icon: Icons.school_rounded,
                                color: AppColors.homework,
                                onTap: () =>
                                    Get.to(() => const ManageStudentsScreen()),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: gap),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 390),title: 'Assign Classes',
                                subtitle: 'Assign to teachers',
                                icon: Icons.assignment_ind_rounded,
                                color: AppColors.primary,
                                onTap: () =>
                                    Get.to(() => const AssignClassesScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 480),title: 'Admissions',
                                subtitle: 'Admit new student',
                                icon: Icons.person_add_rounded,
                                color: AppColors.datesheet,
                                onTap: () =>
                                    Get.to(() => const ManageStudentsScreen()),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: gap),
                      Expanded(
                        child: CustomDashboardCard(
                          animationDelay: Duration(milliseconds: 570),title: 'Events & Exams',
                          subtitle: 'Schedule events & exams',
                          icon: Icons.calendar_month_rounded,
                          color: AppColors.calendar,
                          onTap: () =>
                              Get.to(() => const SchoolOverviewScreen()),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        // Menu button (opens the account drawer)
        Builder(
          builder: (headerContext) => IconButton(
            onPressed: () => Scaffold.of(headerContext).openDrawer(),
            icon: const Icon(
              Icons.menu_rounded,
              color: AppColors.textPrimary,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          padding: const EdgeInsets.all(2.5),
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.welcomeGradient,
          ),
          child: CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.white,
            child: ClipOval(
              child: Image.asset(
                'assets/images/phintech_logo.jpeg',
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.admin_panel_settings_rounded,
                  color: AppColors.primary,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Admin',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        Text(
          _todayLabel(),
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 10),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            onPressed: () =>
                Get.find<AuthController>().showChangePasswordDialog(),
            icon: const Icon(
              Icons.lock_rounded,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Positioned(
              right: 10,
              top: 10,
              child: CircleAvatar(
                radius: 4.5,
                backgroundColor: AppColors.notification,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWelcomeBanner(AdminController controller) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.welcomeGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.32),
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            // Soft sheen overlay
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withOpacity(0.14),
                      Colors.white.withOpacity(0.0),
                    ],
                    stops: const [0.0, 0.6],
                  ),
                ),
              ),
            ),

            // Decorative circles
            Positioned(
              top: -45,
              right: -15,
              child: Container(
                height: 130,
                width: 130,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              bottom: -55,
              left: -25,
              child: Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.06),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Obx(
                () => Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Manage your school,\nall in one place',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _statChip(
                                Icons.people_rounded,
                                '${controller.totalTeachers} Teachers',
                              ),
                              _statChip(
                                Icons.school_rounded,
                                '${controller.totalStudents} Students',
                              ),
                              _statChip(
                                Icons.meeting_room_rounded,
                                '${controller.totalClasses} Classes',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Floating school logo tile
                    GentleFloat(
                      child: Container(
                        width: 82,
                        height: 82,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.18),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/phintech_logo.jpeg',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                            Icons.school_rounded,
                            color: AppColors.primary,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Small glass pill used for the live counts on the welcome banner.
  Widget _statChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 14),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            gradient: AppColors.welcomeGradient,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
