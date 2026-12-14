import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/utils/CustomWidgets/custom_dashboard_card.dart';

import 'package:phintech/widgets/account_drawer.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/daily_hadith.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

import '../../controllers/admin_controller.dart';
import '../assignments/assign_classes_screen.dart';
import '../attendance/admin_attendance_screen.dart';
import '../fees/manage_fees_screen.dart';
import '../overview/admin_overview_screen.dart';
import '../overview/school_overview_screen.dart';
import '../reports/reports_screen.dart';
import '../students/manage_students_screen.dart';
import '../students/class_students_screen.dart';
import '../timetable/admin_timetable_screen.dart';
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
        icon: Icons.dashboard_rounded,
        label: 'Overview',
        color: AppColors.primary,
        onTap: () => Get.to(() => const AdminOverviewScreen()),
      ),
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
        color: AppColors.primary,
        onTap: () => Get.to(() => AssignClassesScreen()),
      ),
      AccountDrawerItem(
        icon: Icons.fact_check_rounded,
        label: 'Attendance',
        color: AppColors.attendance,
        onTap: () => Get.to(() => const AdminAttendanceScreen()),
      ),
      AccountDrawerItem(
        icon: Icons.payments_rounded,
        label: 'Fees',
        color: AppColors.fees,
        onTap: () => Get.to(() => ManageFeesScreen()),
      ),
      AccountDrawerItem(
        icon: Icons.assessment_rounded,
        label: 'Reports',
        color: AppColors.reports,
        onTap: () => Get.to(() => const ReportsScreen()),
      ),
      AccountDrawerItem(
        icon: Icons.schedule_rounded,
        label: 'Timetable',
        color: AppColors.timetable,
        onTap: () => Get.to(() => const AdminTimetableScreen()),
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
                        child: FadeSlideIn(
                          child: _buildWelcomeBanner(controller),
                        ),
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
                            final rowH = ((gridC.maxHeight - gap * 3 - 30) / 4)
                                .clamp(84.0, 124.0);
                            return SingleChildScrollView(
                              child: Column(
                                children: [
                                  // Prominent full-width Overview entry:
                                  // the whole school on one screen.
                                  SizedBox(
                                    height: rowH,
                                    child: CustomDashboardCard(
                                      animationDelay: const Duration(
                                        milliseconds: 120,
                                      ),
                                      title: 'Overview',
                                      subtitle:
                                          'Whole school at a glance — '
                                          'attendance, fees & more',
                                      icon: Icons.dashboard_rounded,
                                      color: AppColors.primary,
                                      onTap: () => Get.to(
                                        () => const AdminOverviewScreen(),
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: gap),
                                  SizedBox(
                                    height: rowH,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: CustomDashboardCard(
                                            animationDelay: Duration(
                                              milliseconds: 210,
                                            ),
                                            title: 'Teachers',
                                            subtitle: 'Manage teachers',
                                            icon: Icons.person_rounded,
                                            color: AppColors.classes,
                                            onTap: () => Get.to(
                                              () =>
                                                  const ManageTeachersScreen(),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: gap),
                                        Expanded(
                                          child: CustomDashboardCard(
                                            animationDelay: Duration(
                                              milliseconds: 300,
                                            ),
                                            title: 'Students',
                                            subtitle: 'View class students',
                                            icon: Icons.school_rounded,
                                            color: AppColors.homework,
                                            onTap: () => Get.to(
                                              () => const ClassStudentsScreen(),
                                            ),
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
                                            animationDelay: Duration(
                                              milliseconds: 390,
                                            ),
                                            title: 'Admissions',
                                            subtitle: 'Admit & manage students',
                                            icon: Icons.person_add_rounded,
                                            color: AppColors.datesheet,
                                            onTap: () => Get.to(
                                              () =>
                                                  const ManageStudentsScreen(),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: gap),
                                        Expanded(
                                          child: CustomDashboardCard(
                                            animationDelay: Duration(
                                              milliseconds: 480,
                                            ),
                                            title: 'Assign Classes',
                                            subtitle: 'Assign to teachers',
                                            icon: Icons.assignment_ind_rounded,
                                            color: AppColors.primary,
                                            onTap: () => Get.to(
                                              () => const AssignClassesScreen(),
                                            ),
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
                                            animationDelay: const Duration(
                                              milliseconds: 570,
                                            ),
                                            title: 'Attendance',
                                            subtitle: 'Daily school report',
                                            icon: Icons.fact_check_rounded,
                                            color: AppColors.attendance,
                                            onTap: () => Get.to(
                                              () =>
                                                  const AdminAttendanceScreen(),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: gap),
                                        Expanded(
                                          child: CustomDashboardCard(
                                            animationDelay: const Duration(
                                              milliseconds: 660,
                                            ),
                                            title: 'Events & Exams',
                                            subtitle: 'Schedule events & exams',
                                            icon: Icons.calendar_month_rounded,
                                            color: AppColors.calendar,
                                            onTap: () => Get.to(
                                              () =>
                                                  const SchoolOverviewScreen(),
                                            ),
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
                                            animationDelay: const Duration(
                                              milliseconds: 750,
                                            ),
                                            title: 'Fees',
                                            subtitle:
                                                'Generate bills & payments',
                                            icon: Icons.payments_rounded,
                                            color: AppColors.fees,
                                            onTap: () => Get.to(
                                              () => const ManageFeesScreen(),
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: gap),
                                        Expanded(
                                          child: CustomDashboardCard(
                                            animationDelay: const Duration(
                                              milliseconds: 840,
                                            ),
                                            title: 'Reports',
                                            subtitle:
                                                'Attendance, fees & results',
                                            icon: Icons.assessment_rounded,
                                            color: AppColors.reports,
                                            onTap: () => Get.to(
                                              () => const ReportsScreen(),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(height: gap),
                                  SizedBox(
                                    height: rowH,
                                    child: CustomDashboardCard(
                                      animationDelay: const Duration(
                                        milliseconds: 930,
                                      ),
                                      title: 'Timetable',
                                      subtitle: 'Manage every class schedule',
                                      icon: Icons.schedule_rounded,
                                      color: AppColors.timetable,
                                      onTap: () => Get.to(
                                        () => const AdminTimetableScreen(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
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
                                      Text(
                                        'Phintech • School LMS',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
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
                        height: 268,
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
                                animationDelay: Duration(milliseconds: 120),
                                title: 'Overview',
                                subtitle: 'Whole school at a glance',
                                icon: Icons.dashboard_rounded,
                                color: AppColors.primary,
                                onTap: () =>
                                    Get.to(() => const AdminOverviewScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 210),
                                title: 'Teachers',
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
                                animationDelay: Duration(milliseconds: 300),
                                title: 'Students',
                                subtitle: 'View class students',
                                icon: Icons.school_rounded,
                                color: AppColors.homework,
                                onTap: () =>
                                    Get.to(() => const ClassStudentsScreen()),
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
                                onTap: () =>
                                    Get.to(() => const ManageStudentsScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 570),
                                title: 'Attendance',
                                subtitle: 'Daily school report',
                                icon: Icons.fact_check_rounded,
                                color: AppColors.attendance,
                                onTap: () =>
                                    Get.to(() => const AdminAttendanceScreen()),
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
                                onTap: () =>
                                    Get.to(() => const AssignClassesScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 660),
                                title: 'Events & Exams',
                                subtitle: 'Schedule events & exams',
                                icon: Icons.calendar_month_rounded,
                                color: AppColors.calendar,
                                onTap: () =>
                                    Get.to(() => const SchoolOverviewScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 750),
                                title: 'Fees',
                                subtitle: 'Generate bills & payments',
                                icon: Icons.payments_rounded,
                                color: AppColors.fees,
                                onTap: () =>
                                    Get.to(() => const ManageFeesScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 840),
                                title: 'Reports',
                                subtitle: 'Attendance, fees & results',
                                icon: Icons.assessment_rounded,
                                color: AppColors.reports,
                                onTap: () =>
                                    Get.to(() => const ReportsScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 930),
                                title: 'Timetable',
                                subtitle: 'Manage every class schedule',
                                icon: Icons.schedule_rounded,
                                color: AppColors.timetable,
                                onTap: () =>
                                    Get.to(() => const AdminTimetableScreen()),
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
                          Text(
                            'Phintech • School LMS',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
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
    return ModernDashboardHeader(
      greeting: _greeting(),
      name: Text(
        'Admin',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      roleLabel: 'ADMIN',
      roleIcon: Icons.admin_panel_settings_rounded,
      showMenu: showMenu,
      avatarUrl: auth.avatarUrl,
      onNotifications: auth.showNotifications,
    );
  }

  // The banner is the daily hadith card: logo in one corner,
  // live school counts in the other, hadith centred.
  Widget _buildWelcomeBanner(AdminController controller) {
    return Obx(
      () => HadithBannerCard(
        stats: [
          BannerStat(
            Icons.people_rounded,
            '${controller.totalTeachers} Teachers',
          ),
          BannerStat(
            Icons.school_rounded,
            '${controller.totalStudents} Students',
          ),
          BannerStat(Icons.calendar_month_rounded, todayDateLabel()),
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
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
