import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/utils/CustomWidgets/custom_dashboard_card.dart';
import 'package:phintech/teachers_app/views/Attendance/teacher_attendance_screen.dart';
import 'package:phintech/teachers_app/views/Calender/calendar_screen.dart';
import 'package:phintech/teachers_app/views/Results/teacher_results_screen.dart';
import 'package:phintech/teachers_app/views/Classes/classes_screen.dart';
import 'package:phintech/teachers_app/views/Datesheet/datesheet_screen.dart';
import 'package:phintech/teachers_app/views/Homework/homework_classes.dart';
import 'package:phintech/teachers_app/views/Timetable/timetable_screen.dart';
import 'package:phintech/widgets/account_drawer.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/teachers_app/controllers/classes_controller/classes_controller.dart';
import 'package:phintech/widgets/daily_hadith.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/web_layout.dart';

class TeacherDashboard extends StatelessWidget {
  const TeacherDashboard({super.key});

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
        icon: Icons.groups_rounded,
        label: 'My Classes',
        color: AppColors.classes,
        onTap: () => Get.to(() => ClassesScreen()),
      ),
      AccountDrawerItem(
        icon: Icons.assignment_rounded,
        label: 'Homework',
        color: AppColors.homework,
        onTap: () => Get.to(() => HomeworkClasses()),
      ),
      AccountDrawerItem(
        icon: Icons.fact_check_rounded,
        label: 'Attendance',
        color: AppColors.attendance,
        onTap: () => Get.to(() => const TeacherAttendanceScreen()),
      ),
      AccountDrawerItem(
        icon: Icons.assignment_turned_in_rounded,
        label: 'Results',
        color: AppColors.results,
        onTap: () => Get.to(() => const TeacherResultsScreen()),
      ),
      AccountDrawerItem(
        icon: Icons.calendar_month_rounded,
        label: 'Calendar',
        color: AppColors.calendar,
        onTap: () => Get.to(() => CalendarScreen()),
      ),
      AccountDrawerItem(
        icon: Icons.schedule_rounded,
        label: 'Timetable',
        color: AppColors.timetable,
        onTap: () => Get.to(() => TimetableScreen()),
      ),
      AccountDrawerItem(
        icon: Icons.event_note_rounded,
        label: 'DateSheet',
        color: AppColors.datesheet,
        onTap: () => Get.to(() => DateSheetScreen()),
      ),
    ];

    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(clampedScale)),
      child: Scaffold(
        backgroundColor: AppColors.background,
        drawer: wide
            ? null
            : AccountDrawer(roleLabel: 'Teacher', navItems: navItems),
        body: wide
            ? _buildWebBody(navItems, gap)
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
                        child: FadeSlideIn(child: _buildWelcomeBanner()),
                      ),

                      SizedBox(height: gap * 1.2),

                      _sectionLabel('Quick Access'),

                      SizedBox(height: gap * 0.9),

                      Expanded(
                        flex: 6,
                        child: Column(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: CustomDashboardCard(
                                      animationDelay: Duration(
                                        milliseconds: 210,
                                      ),
                                      title: 'Classes',
                                      subtitle: 'Manage classes',
                                      icon: Icons.groups_rounded,
                                      color: AppColors.classes,
                                      onTap: () =>
                                          Get.to(() => ClassesScreen()),
                                    ),
                                  ),
                                  SizedBox(width: gap),
                                  Expanded(
                                    child: CustomDashboardCard(
                                      animationDelay: Duration(
                                        milliseconds: 300,
                                      ),
                                      title: 'Homework',
                                      subtitle: 'Assignments',
                                      icon: Icons.assignment_rounded,
                                      color: AppColors.homework,
                                      onTap: () =>
                                          Get.to(() => HomeworkClasses()),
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
                                      animationDelay: Duration(
                                        milliseconds: 390,
                                      ),
                                      title: 'Attendance',
                                      subtitle: 'Mark daily attendance',
                                      icon: Icons.fact_check_rounded,
                                      color: AppColors.attendance,
                                      onTap: () => Get.to(
                                        () => const TeacherAttendanceScreen(),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: gap),
                                  Expanded(
                                    child: CustomDashboardCard(
                                      animationDelay: Duration(
                                        milliseconds: 480,
                                      ),
                                      title: 'Results',
                                      subtitle: 'Publish test results',
                                      icon: Icons.assignment_turned_in_rounded,
                                      color: AppColors.results,
                                      onTap: () => Get.to(
                                        () => const TeacherResultsScreen(),
                                      ),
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
                                      animationDelay: Duration(
                                        milliseconds: 570,
                                      ),
                                      title: 'Calendar',
                                      subtitle: 'School events',
                                      icon: Icons.calendar_month_rounded,
                                      color: AppColors.calendar,
                                      onTap: () =>
                                          Get.to(() => CalendarScreen()),
                                    ),
                                  ),
                                  SizedBox(width: gap),
                                  Expanded(
                                    child: CustomDashboardCard(
                                      animationDelay: Duration(
                                        milliseconds: 660,
                                      ),
                                      title: 'Timetable',
                                      subtitle: 'Daily schedule',
                                      icon: Icons.schedule_rounded,
                                      color: AppColors.timetable,
                                      onTap: () =>
                                          Get.to(() => TimetableScreen()),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: gap),

                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 750),
                                title: 'Date Sheet',
                                subtitle: 'Examination schedule',
                                icon: Icons.event_note_rounded,
                                color: AppColors.datesheet,
                                wide: true,
                                onTap: () => Get.to(() => DateSheetScreen()),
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

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          height: 18,
          width: 4,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.primary, AppColors.primary.withOpacity(0.5)],
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.border, AppColors.border.withOpacity(0)],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Web layout (wide screens): fixed sidebar + wide content —
  // banner on top, cards three in a row, then two. Scrolls if
  // the window is short, so nothing overflows.
  Widget _buildWebBody(List<AccountDrawerItem> navItems, double gap) {
    return Row(
      children: [
        WebSidebar(roleLabel: 'Teacher', navItems: navItems),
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
                        child: FadeSlideIn(child: _buildWelcomeBanner()),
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
                                title: 'Classes',
                                subtitle: 'Manage classes',
                                icon: Icons.groups_rounded,
                                color: AppColors.classes,
                                onTap: () => Get.to(() => ClassesScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 300),
                                title: 'Homework',
                                subtitle: 'Assignments',
                                icon: Icons.assignment_rounded,
                                color: AppColors.homework,
                                onTap: () => Get.to(() => HomeworkClasses()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 390),
                                title: 'Attendance',
                                subtitle: 'Mark daily attendance',
                                icon: Icons.fact_check_rounded,
                                color: AppColors.attendance,
                                onTap: () => Get.to(
                                  () => const TeacherAttendanceScreen(),
                                ),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 480),
                                title: 'Results',
                                subtitle: 'Publish test results',
                                icon: Icons.assignment_turned_in_rounded,
                                color: AppColors.results,
                                onTap: () =>
                                    Get.to(() => const TeacherResultsScreen()),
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
                                animationDelay: Duration(milliseconds: 570),
                                title: 'Calendar',
                                subtitle: 'School events',
                                icon: Icons.calendar_month_rounded,
                                color: AppColors.calendar,
                                onTap: () => Get.to(() => CalendarScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 660),
                                title: 'Timetable',
                                subtitle: 'Daily schedule',
                                icon: Icons.schedule_rounded,
                                color: AppColors.timetable,
                                onTap: () => Get.to(() => TimetableScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 750),
                                title: 'Date Sheet',
                                subtitle: 'Examination schedule',
                                icon: Icons.event_note_rounded,
                                color: AppColors.datesheet,
                                onTap: () => Get.to(() => DateSheetScreen()),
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
        'Teacher',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      roleLabel: 'TEACHER',
      roleIcon: Icons.co_present_rounded,
      showMenu: showMenu,
      avatarUrl: auth.avatarUrl,
      onNotifications: auth.showNotifications,
    );
  }

  // The banner is the daily hadith card: logo in one corner,
  // date and assigned-class count in the other, hadith centred.
  Widget _buildWelcomeBanner() {
    final classesController = Get.isRegistered<ClassesController>()
        ? Get.find<ClassesController>()
        : Get.put(ClassesController());
    return Obx(
      () => HadithBannerCard(
        stats: [
          BannerStat(Icons.calendar_today_rounded, _todayLabel()),
          BannerStat(
            Icons.meeting_room_rounded,
            '${classesController.classes.length} Classes',
          ),
        ],
      ),
    );
  }
}
