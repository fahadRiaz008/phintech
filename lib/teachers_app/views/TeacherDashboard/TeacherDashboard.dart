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
import 'package:phintech/widgets/app_design.dart';
import 'package:phintech/widgets/animated_widgets.dart';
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
            : _buildMobileBody(gap, hPad, mq),
      ),
    );
  }

  // Mobile layout — "Liquid Glass" (Wave 2, mirrors Admin):
  // liquid backdrop, header, welcome banner, one big Quick
  // Access glass icon card, then a Teaching Toolkit card with
  // every tool described, so the screen feels rich, never
  // empty. Scrolls on short screens, so nothing overflows.
  // Web keeps its sidebar + card grid unchanged.
  Widget _buildMobileBody(double gap, double hPad, MediaQueryData mq) {
    final bannerH = (mq.size.height * 0.24).clamp(160.0, 210.0);
    return LiquidBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(hPad, gap, hPad, gap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: gap * 1.2),
              SizedBox(
                height: bannerH,
                child: FadeSlideIn(child: _buildWelcomeBanner()),
              ),
              SizedBox(height: gap * 1.4),
              FadeSlideIn(
                delay: const Duration(milliseconds: 140),
                child: _quickAccessCard(),
              ),
              SizedBox(height: gap * 1.6),
              FadeSlideIn(
                delay: const Duration(milliseconds: 320),
                child: const SectionTitle(title: 'Teaching Toolkit'),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 400),
                child: _toolkitCard(),
              ),
              const SizedBox(height: 22),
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
                    'Phintech \u2022 School LMS',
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
    );
  }

  // The one big Quick Access card: all five teacher tools
  // inside, each with its heading underneath (3 + 2).
  Widget _quickAccessCard() {
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: 'Quick Access'),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.groups_rounded,
                  label: 'Classes',
                  color: AppColors.classes,
                  delayMs: 210,
                  onTap: () => Get.to(() => ClassesScreen()),
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.assignment_rounded,
                  label: 'Homework',
                  color: AppColors.homework,
                  delayMs: 300,
                  onTap: () => Get.to(() => HomeworkClasses()),
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.calendar_month_rounded,
                  label: 'Calendar',
                  color: AppColors.calendar,
                  delayMs: 390,
                  onTap: () => Get.to(() => CalendarScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.schedule_rounded,
                  label: 'Timetable',
                  color: AppColors.timetable,
                  delayMs: 480,
                  onTap: () => Get.to(() => TimetableScreen()),
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.event_note_rounded,
                  label: 'Date Sheet',
                  color: AppColors.datesheet,
                  delayMs: 570,
                  onTap: () => Get.to(() => DateSheetScreen()),
                ),
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quickAccessItem({
    required IconData icon,
    required String label,
    required Color color,
    required int delayMs,
    required VoidCallback onTap,
  }) {
    return FadeSlideIn(
      delay: Duration(milliseconds: delayMs),
      child: PressScale(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GradientIconTile(icon: icon, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Every teacher tool described in one glass card, so the
  // old card subtitles live on as helpful rows.
  Widget _toolkitCard() {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Column(
        children: [
          _toolkitRow(
            icon: Icons.groups_rounded,
            title: 'Classes',
            subtitle: 'Manage classes',
            color: AppColors.classes,
            onTap: () => Get.to(() => ClassesScreen()),
          ),
          _toolkitDivider(),
          _toolkitRow(
            icon: Icons.assignment_rounded,
            title: 'Homework',
            subtitle: 'Assignments',
            color: AppColors.homework,
            onTap: () => Get.to(() => HomeworkClasses()),
          ),
          _toolkitDivider(),
          _toolkitRow(
            icon: Icons.calendar_month_rounded,
            title: 'Calendar',
            subtitle: 'School events',
            color: AppColors.calendar,
            onTap: () => Get.to(() => CalendarScreen()),
          ),
          _toolkitDivider(),
          _toolkitRow(
            icon: Icons.schedule_rounded,
            title: 'Timetable',
            subtitle: 'Daily schedule',
            color: AppColors.timetable,
            onTap: () => Get.to(() => TimetableScreen()),
          ),
          _toolkitDivider(),
          _toolkitRow(
            icon: Icons.event_note_rounded,
            title: 'Date Sheet',
            subtitle: 'Examination schedule',
            color: AppColors.datesheet,
            onTap: () => Get.to(() => DateSheetScreen()),
          ),
        ],
      ),
    );
  }

  Widget _toolkitDivider() {
    return const Divider(height: 1, color: AppColors.border);
  }

  Widget _toolkitRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return PressScale(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            GradientIconTile(icon: icon, color: color, size: 44),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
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
                        height: 170,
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
                  child: Row(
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
