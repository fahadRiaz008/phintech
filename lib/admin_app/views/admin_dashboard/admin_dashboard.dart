import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/utils/CustomWidgets/custom_dashboard_card.dart';

import 'package:phintech/widgets/account_drawer.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/app_design.dart';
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
            : _buildMobileBody(controller, gap, hPad, mq),
      ),
    );
  }



  // Mobile layout — "Aurora Premium": aurora backdrop, header,
  // welcome banner, one big Quick Access icon card, then live
  // sections (school stats, fees overview, upcoming events &
  // exams) so the screen feels rich, never empty. Web keeps its
  // sidebar + card grid.
  Widget _buildMobileBody(
    AdminController controller,
    double gap,
    double hPad,
    MediaQueryData mq,
  ) {
    final bannerH = (mq.size.height * 0.24).clamp(160.0, 210.0);
    return AuroraBackground(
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
                child: FadeSlideIn(child: _buildWelcomeBanner(controller)),
              ),
              SizedBox(height: gap * 1.4),
              FadeSlideIn(
                delay: const Duration(milliseconds: 140),
                child: _quickAccessCard(),
              ),
              SizedBox(height: gap * 1.6),
              FadeSlideIn(
                delay: const Duration(milliseconds: 240),
                child: const SectionTitle(title: 'School at a Glance'),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 320),
                child: _glanceStats(controller),
              ),
              SizedBox(height: gap * 1.6),
              FadeSlideIn(
                delay: const Duration(milliseconds: 420),
                child: _feesStrip(controller),
              ),
              SizedBox(height: gap * 1.6),
              FadeSlideIn(
                delay: const Duration(milliseconds: 520),
                child: SectionTitle(
                  title: 'Upcoming Events & Exams',
                  actionLabel: 'See all',
                  onAction: () =>
                      Get.to(() => const SchoolOverviewScreen()),
                ),
              ),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 600),
                child: _upcomingCard(controller),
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
    );
  }

  // The one big Quick Access card: all six manage icons inside,
  // each with its heading underneath.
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
                  icon: Icons.person_rounded,
                  label: 'Teachers',
                  color: AppColors.classes,
                  delayMs: 210,
                  onTap: () => Get.to(() => const ManageTeachersScreen()),
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.school_rounded,
                  label: 'Students',
                  color: AppColors.homework,
                  delayMs: 300,
                  onTap: () => Get.to(() => const ClassStudentsScreen()),
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.person_add_rounded,
                  label: 'Admissions',
                  color: AppColors.datesheet,
                  delayMs: 390,
                  onTap: () => Get.to(() => const ManageStudentsScreen()),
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
                  icon: Icons.assignment_ind_rounded,
                  label: 'Assign Classes',
                  color: AppColors.primary,
                  delayMs: 480,
                  onTap: () => Get.to(() => const AssignClassesScreen()),
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.calendar_month_rounded,
                  label: 'Events & Exams',
                  color: AppColors.calendar,
                  delayMs: 570,
                  onTap: () => Get.to(() => const SchoolOverviewScreen()),
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.payments_rounded,
                  label: 'Fees',
                  color: AppColors.fees,
                  delayMs: 660,
                  onTap: () => Get.to(() => const ManageFeesScreen()),
                ),
              ),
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

  // Live school numbers with count-up animation.
  Widget _glanceStats(AdminController controller) {
    return Obx(
      () => Row(
        children: [
          Expanded(
            child: _statMini(
              icon: Icons.person_rounded,
              color: AppColors.classes,
              value: controller.teachers.length,
              label: 'Teachers',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _statMini(
              icon: Icons.school_rounded,
              color: AppColors.homework,
              value: controller.students.length,
              label: 'Students',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _statMini(
              icon: Icons.grid_view_rounded,
              color: AppColors.calendar,
              value: controller.classes.isEmpty
                  ? 12
                  : controller.classes.length,
              label: 'Classes',
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _statMini(
              icon: Icons.event_rounded,
              color: AppColors.datesheet,
              value: controller.events.length + controller.exams.length,
              label: 'Events',
            ),
          ),
        ],
      ),
    );
  }

  Widget _statMini({
    required IconData icon,
    required Color color,
    required int value,
    required String label,
  }) {
    return GlassCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 38,
            width: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 19),
          ),
          const SizedBox(height: 8),
          AnimatedCounter(
            value: value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // Fees overview strip: outstanding vs collected, tap to manage.
  Widget _feesStrip(AdminController controller) {
    return Obx(() {
      var outstanding = 0;
      var collected = 0;
      for (final v in controller.feeVouchers) {
        final total = (v['total'] as num?)?.round() ?? 0;
        if (v['status'] == 'paid') {
          collected += total;
        } else {
          outstanding += total;
        }
      }
      return PressScale(
        onTap: () => Get.to(() => const ManageFeesScreen()),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.fees, AppColors.homework],
            ),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.fees.withOpacity(0.30),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.20),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.payments_rounded,
                  color: Colors.white,
                  size: 23,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Fees Overview',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Outstanding Rs ${_money(outstanding)}  •  '
                      'Collected Rs ${_money(collected)}',
                      maxLines: 2,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.88),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 22,
              ),
            ],
          ),
        ),
      );
    });
  }

  String _money(int amount) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  // Next three events/exams, soonest first.
  Widget _upcomingCard(AdminController controller) {
    return Obx(() {
      final items = _upcomingItems(controller);
      return GlassCard(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: items.isEmpty
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Column(
                  children: [
                    Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        color: AppColors.calendar.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.event_available_rounded,
                        color: AppColors.calendar,
                        size: 25,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Nothing coming up yet',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Add an event or exam and it will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, color: AppColors.border),
                    _upcomingRow(items[i]),
                  ],
                ],
              ),
      );
    });
  }

  List<Map<String, String>> _upcomingItems(AdminController controller) {
    final now = DateTime.now();
    final today = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    String joinParts(List<String> parts) =>
        parts.where((s) => s.trim().isNotEmpty).join(' • ');
    final items = <Map<String, String>>[
      for (final e in controller.events)
        if ((e['dateRaw'] ?? '').compareTo(today) >= 0)
          {
            'title': e['title'] ?? '',
            'dateRaw': e['dateRaw'] ?? '',
            'sub': joinParts([e['type'] ?? '', e['time'] ?? '']),
            'kind': 'event',
          },
      for (final e in controller.exams)
        if ((e['dateRaw'] ?? '').compareTo(today) >= 0)
          {
            'title': '${e['subject'] ?? ''} Exam',
            'dateRaw': e['dateRaw'] ?? '',
            'sub': joinParts([e['className'] ?? '', e['time'] ?? '']),
            'kind': 'exam',
          },
    ];
    items.sort(
      (a, b) => (a['dateRaw'] ?? '').compareTo(b['dateRaw'] ?? ''),
    );
    return items.take(3).toList();
  }

  Widget _upcomingRow(Map<String, String> item) {
    final date = DateTime.tryParse(item['dateRaw'] ?? '');
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final isExam = item['kind'] == 'exam';
    final color = isExam ? AppColors.datesheet : AppColors.calendar;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [color, color.withOpacity(0.72)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.28),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  date == null ? '--' : '${date.day}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  date == null ? '' : months[date.month - 1],
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['title'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if ((item['sub'] ?? '').isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    item['sub']!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isExam ? 'Exam' : 'Event',
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Web layout (wide screens): fixed sidebar on the left and a
  // wide content column — banner on top, the six blocks in two
  // rows of three. Scrolls if the window is short, so nothing
  // overflows. (Mobile uses one big Quick Access icon card.)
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
                        height: 170,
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
