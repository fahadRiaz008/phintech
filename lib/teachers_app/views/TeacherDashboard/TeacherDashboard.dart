import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/utils/CustomWidgets/custom_dashboard_card.dart';
import 'package:phintech/teachers_app/views/Calender/calendar_screen.dart';
import 'package:phintech/teachers_app/views/Classes/classes_screen.dart';
import 'package:phintech/teachers_app/views/Datesheet/datesheet_screen.dart';
import 'package:phintech/teachers_app/views/Homework/homework_classes.dart';
import 'package:phintech/teachers_app/views/Timetable/timetable_screen.dart';
import 'package:phintech/widgets/account_drawer.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/daily_hadith.dart';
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
                                animationDelay: Duration(milliseconds: 210),title: 'Classes',
                                subtitle: 'Manage classes',
                                icon: Icons.groups_rounded,
                                color: AppColors.classes,
                                onTap: () => Get.to(() => ClassesScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 300),title: 'Homework',
                                subtitle: 'Assignments',
                                icon: Icons.assignment_rounded,
                                color: AppColors.homework,
                                onTap: () => Get.to(() => HomeworkClasses()),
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
                                animationDelay: Duration(milliseconds: 390),title: 'Calendar',
                                subtitle: 'School events',
                                icon: Icons.calendar_month_rounded,
                                color: AppColors.calendar,
                                onTap: () => Get.to(() => CalendarScreen()),
                              ),
                            ),
                            SizedBox(width: gap),
                            Expanded(
                              child: CustomDashboardCard(
                                animationDelay: Duration(milliseconds: 480),title: 'Timetable',
                                subtitle: 'Daily schedule',
                                icon: Icons.schedule_rounded,
                                color: AppColors.timetable,
                                onTap: () => Get.to(() => TimetableScreen()),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: gap),

                      Expanded(
                        child: CustomDashboardCard(
                          animationDelay: Duration(milliseconds: 570),title: 'Date Sheet',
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
        Text(
          text,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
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
                        height: 232,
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
                                title: 'Calendar',
                                subtitle: 'School events',
                                icon: Icons.calendar_month_rounded,
                                color: AppColors.calendar,
                                onTap: () => Get.to(() => CalendarScreen()),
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
                                animationDelay: Duration(milliseconds: 570),
                                title: 'Date Sheet',
                                subtitle: 'Examination schedule',
                                icon: Icons.event_note_rounded,
                                color: AppColors.datesheet,
                                onTap: () => Get.to(() => DateSheetScreen()),
                              ),
                            ),
                            const Expanded(child: SizedBox()),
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
    return SizedBox(
      height: 52,
      child: Row(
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
            const SizedBox(width: 4),
          ],

          // Avatar with ring
          Container(
            height: 50,
            width: 50,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primary.withOpacity(0.35),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.28),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white,
              ),
              padding: const EdgeInsets.all(2),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/phintech_logo.jpeg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: AppColors.primary,
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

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
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Teacher',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
          ),

          // Change password button
          GestureDetector(
            onTap: () =>
                Get.find<AuthController>().showChangePasswordDialog(),
            child: Container(
              height: 46,
              width: 46,
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.lock_rounded,
                color: AppColors.textPrimary,
                size: 22,
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Notification button
          Stack(
            clipBehavior: Clip.none,
            children: [
              GestureDetector(
                onTap: auth.showNotifications,
                child: Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.textPrimary,
                    size: 24,
                  ),
                ),
              ),
              Positioned(
                top: 9,
                right: 10,
                child: Container(
                  height: 10,
                  width: 10,
                  decoration: BoxDecoration(
                    color: AppColors.notification,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.8),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.notification.withOpacity(0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight;
        final iconBox = (h * 0.42).clamp(48.0, 68.0);
        final titleSize = (h * 0.17).clamp(19.0, 24.0);
        final subSize = (h * 0.095).clamp(12.0, 14.0);
        final showChip = h >= 120;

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

                // Decorative glow
                Positioned(
                  bottom: -h * 0.45,
                  left: -30,
                  child: Container(
                    height: 130,
                    width: 130,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.07),
                    ),
                  ),
                ),

                // Concentric rings behind icon
                Positioned(
                  right: -h * 0.28,
                  top: -h * 0.22,
                  child: Container(
                    height: h * 1.25,
                    width: h * 1.25,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.10),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: -h * 0.10,
                  top: -h * 0.05,
                  child: Container(
                    height: h * 0.9,
                    width: h * 0.9,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.12),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showChip) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_rounded,
                                      color: Colors.white,
                                      size: 11,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _todayLabel(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],
                            Text(
                              'Welcome Back!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: titleSize,
                                height: 1.15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Ready for a productive day?',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.82),
                                fontSize: subSize,
                                height: 1.15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 10),

                      // Glass icon
                      Container(
                        height: iconBox,
                        width: iconBox,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withOpacity(0.30),
                              Colors.white.withOpacity(0.10),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.10),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.school_rounded,
                          color: Colors.white,
                          size: iconBox * 0.52,
                        ),
                      ),
                      ],
                      ),
                      const DailyHadithStrip(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
