import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/utils/CustomWidgets/custom_dashboard_card.dart';

import 'package:phintech/widgets/account_drawer.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/daily_hadith.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';
import '../assignments/assign_classes_screen.dart';
import '../fees/manage_fees_screen.dart';
import '../overview/school_overview_screen.dart';
import '../students/manage_students_screen.dart';
import '../students/class_students_screen.dart';
import '../teachers/manage_teachers_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning 👋';
    if (hour < 17) return 'Good Afternoon ☀️';
    return 'Good Evening 🌙';
  }


  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminController());

    final mq = MediaQuery.of(context);
    final clampedScale = mq.textScaler.scale(1.0).clamp(0.9, 1.1);
    // Responsive: side padding grows on wide screens (web/desktop)
    // so the content stays centred in a max-width column instead
    // of stretching edge to edge.
    final hPad = mq.size.width > 1128
        ? (mq.size.width - 1080) / 2
        : (mq.size.width * 0.05).clamp(16.0, 24.0);
    final gap = (mq.size.height * 0.013).clamp(8.0, 14.0);
    final wide = mq.size.width >= kWebBreakpoint;

    final navItems = <AccountDrawerItem>[
            AccountDrawerItem(
              icon: Icons.people_rounded,
              label: 'Manage Teachers',
              color: AppColors.classes,
              onTap: () => Get.to(() => ManageTeachersScreen()),
            ),
            AccountDrawerItem(
              icon: Icons.school_rounded,
              label: 'Admissions',
              color: AppColors.homework,
              onTap: () => Get.to(() => ManageStudentsScreen()),
            ),
            AccountDrawerItem(
              icon: Icons.groups_rounded,
              label: 'Students',
              color: AppColors.calendar,
              onTap: () => Get.to(() => ClassStudentsScreen()),
            ),
            AccountDrawerItem(
              icon: Icons.assignment_rounded,
              label: 'Assign Classes',
              color: AppColors.timetable,
              onTap: () => Get.to(() => AssignClassesScreen()),
            ),
            AccountDrawerItem(
              icon: Icons.payments_rounded,
              label: 'Fees',
              color: AppColors.fees,
              onTap: () => Get.to(() => ManageFeesScreen()),
            ),
            AccountDrawerItem(
              icon: Icons.event_note_rounded,
              label: 'Events & Exams',
              color: AppColors.datesheet,
              onTap: () => Get.to(() => SchoolOverviewScreen()),
            ),
          ];

    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(clampedScale)),
      child: Scaffold(
        backgroundColor: AppColors.background,
        drawer: wide
            ? null
            : AccountDrawer(roleLabel: 'Admin', navItems: navItems),
        body: wide
            ? _buildWebBody(controller, navItems, gap)
            : SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(hPad, gap, hPad, gap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                SizedBox(height: gap * 1.2),
                Expanded(
                  flex: 4,
                  child: FadeSlideIn(child: _buildWelcomeBanner(controller)),
                ),
                SizedBox(height: gap * 1.2),
                _sectionLabel('Quick Access'),
                SizedBox(height: gap * 0.9),
                Expanded(
                  flex: 6,
                  child: LayoutBuilder(
                    builder: (context, gridC) {
                      // Compact, near-square cards: the row height is
                      // capped so the blocks never stretch into long
                      // shapes on tall screens.
                      final rowH = ((gridC.maxHeight - gap * 2 - 30) / 3)
                          .clamp(92.0, 132.0);
                      return Column(
                        children: [
                          SizedBox(
                            height: rowH,
                            child: Row(
                              children: [
                                Expanded(
                                  child: CustomDashboardCard(
                                    animationDelay: Duration(milliseconds: 210),
                                    title: 'Teachers',
                                    subtitle: 'Manage teachers',
                                    icon: Icons.person_rounded,
                                    color: AppColors.classes,
                                    onTap: () => Get.to(() => const ManageTeachersScreen()),
                                  ),
                                ),
                                SizedBox(width: gap),
                                Expanded(
                                  child: CustomDashboardCard(
                                    animationDelay: Duration(milliseconds: 300),
                                    title: 'Students',
                                    subtitle: 'View class students',
                                    icon: Icons.school_rounded,
                                    color: AppColors.homework,
                                    onTap: () => Get.to(() => const ClassStudentsScreen()),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: gap),
                          SizedBox(
                            height: rowH,
                            child: Row(
                              children: [
                                Expanded(
                                  child: CustomDashboardCard(
                                    animationDelay: Duration(milliseconds: 390),
                                    title: 'Admissions',
                                    subtitle: 'Admit & manage students',
                                    icon: Icons.person_add_rounded,
                                    color: AppColors.datesheet,
                                    onTap: () => Get.to(() => const ManageStudentsScreen()),
                                  ),
                                ),
                                SizedBox(width: gap),
                                Expanded(
                                  child: CustomDashboardCard(
                                    animationDelay: Duration(milliseconds: 480),
                                    title: 'Assign Classes',
                                    subtitle: 'Assign to teachers',
                                    icon: Icons.assignment_ind_rounded,
                                    color: AppColors.primary,
                                    onTap: () => Get.to(() => const AssignClassesScreen()),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: gap),
                          SizedBox(
                            height: rowH,
                            child: Row(
                              children: [
                                Expanded(
                                  child: CustomDashboardCard(
                                    animationDelay:
                                        const Duration(milliseconds: 570),
                                    title: 'Events & Exams',
                                    subtitle: 'Schedule events & exams',
                                    icon: Icons.calendar_month_rounded,
                                    color: AppColors.calendar,
                                    onTap: () => Get.to(
                                        () => const SchoolOverviewScreen()),
                                  ),
                                ),
                                SizedBox(width: gap),
                                Expanded(
                                  child: CustomDashboardCard(
                                    animationDelay:
                                        const Duration(milliseconds: 660),
                                    title: 'Fees',
                                    subtitle: 'Generate bills & payments',
                                    icon: Icons.payments_rounded,
                                    color: AppColors.fees,
                                    onTap: () => Get.to(
                                        () => const ManageFeesScreen()),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          // Small footer so the capped grid still
                          // feels finished on tall screens.
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ClipOval(
                                child: Image.asset(
                                  'assets/images/phintech_logo.jpeg',
                                  height: 16,
                                  width: 16,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) =>
                                          const SizedBox.shrink(),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'Phintech • School LMS',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  // Web layout (wide screens): fixed sidebar on the left and a
  // wide content column — banner on top, the four blocks in one
  // row, Events & Exams as a wide card below. Scrolls if the
  // window is short, so nothing overflows.
  Widget _buildWebBody(
    AdminController controller,
    List<AccountDrawerItem> navItems,
    double gap,
  ) {
    return Row(
      children: [
        WebSidebar(roleLabel: 'Admin', navItems: navItems),
        Expanded(
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(30, 22, 30, 22),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1160),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(showMenu: false),
                      const SizedBox(height: 22),
                      SizedBox(
                        height: 232,
                        child: FadeSlideIn(
                          child: _buildWelcomeBanner(controller),
                        ),
                      ),
                      const SizedBox(height: 22),
                      _sectionLabel('Quick Access'),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 158,
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 210),
                                title: 'Teachers',
                                subtitle: 'Manage teachers',
                                icon: Icons.person_rounded,
                                color: AppColors.classes,
                                onTap: () => Get.to(() => const ManageTeachersScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 300),
                                title: 'Students',
                                subtitle: 'View class students',
                                icon: Icons.school_rounded,
                                color: AppColors.homework,
                                onTap: () => Get.to(() => const ClassStudentsScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 390),
                                title: 'Admissions',
                                subtitle: 'Admit & manage students',
                                icon: Icons.person_add_rounded,
                                color: AppColors.datesheet,
                                onTap: () => Get.to(() => const ManageStudentsScreen()),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: gap),
                      SizedBox(
                        height: 158,
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 480),
                                title: 'Assign Classes',
                                subtitle: 'Assign to teachers',
                                icon: Icons.assignment_ind_rounded,
                                color: AppColors.primary,
                                onTap: () => Get.to(() => const AssignClassesScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 570),
                                title: 'Events & Exams',
                                subtitle: 'Schedule events & exams',
                                icon: Icons.calendar_month_rounded,
                                color: AppColors.calendar,
                                onTap: () => Get.to(() => const SchoolOverviewScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 660),
                                title: 'Fees',
                                subtitle: 'Generate bills & payments',
                                icon: Icons.payments_rounded,
                                color: AppColors.fees,
                                onTap: () => Get.to(() => const ManageFeesScreen()),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipOval(
                            child: Image.asset(
                              'assets/images/phintech_logo.jpeg',
                              height: 16,
                              width: 16,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Phintech • School LMS',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeader({bool showMenu = true}) {
    final auth = Get.find<AuthController>();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showMenu) ...[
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
          const SizedBox(width: 8),
        ],

        // School logo (the profile photo lives in the drawer only)
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(
              'assets/images/phintech_logo.jpeg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.admin_panel_settings_rounded,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Greeting + name
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Admin',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        // Change password button
        Container(
          height: 42,
          width: 42,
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
              size: 20,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ),
        const SizedBox(width: 8),

        // Notification button
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: IconButton(
                onPressed: auth.showNotifications,
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textPrimary,
                  size: 20,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),
            const Positioned(
              right: 9,
              top: 9,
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
              padding: const EdgeInsets.all(16),
              child: Obx(
                () => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(
                          child: Text(
                            'Manage your school,\nall in one place',
                            style: TextStyle(
                              color: AppColors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Floating school logo tile
                        GentleFloat(
                          child: Container(
                            width: 68,
                            height: 68,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(19),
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
                                size: 34,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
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
                    const DailyHadithStrip(),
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 12),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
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
