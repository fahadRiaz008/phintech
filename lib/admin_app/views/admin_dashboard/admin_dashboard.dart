import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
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
        backgroundColor: wide ? AppColors.background : cleanSheetBg,
        drawer: wide
            ? null
            : AccountDrawer(roleLabel: 'Admin', navItems: navItems),
        bottomNavigationBar: wide
            ? null
            : CleanBottomNav(
                items: [
                  const CleanNavItem(
                    icon: HugeIcons.strokeRoundedHome01,
                    label: 'Home',
                  ),
                  CleanNavItem(
                    icon: HugeIcons.strokeRoundedTeacher,
                    label: 'Teachers',
                    onTap: () => Get.to(() => const ManageTeachersScreen()),
                  ),
                  CleanNavItem(
                    icon: HugeIcons.strokeRoundedStudents,
                    label: 'Students',
                    onTap: () => Get.to(() => const ClassStudentsScreen()),
                  ),
                  CleanNavItem(
                    icon: HugeIcons.strokeRoundedDollarCircle,
                    label: 'Fees',
                    onTap: () => Get.to(() => const ManageFeesScreen()),
                  ),
                ],
              ),
        body: wide
            ? _buildWebBody(controller, navItems, gap)
            : Builder(
                builder: (context) => _buildMobileBody(context, controller),
              ),
      ),
    );
  }



  // Mobile layout — clean EduGlass-inspired design: indigo header
  // block with greeting + live stat pills, lavender sheet with
  // search, pastel Services grid, fees progress and upcoming
  // events. All numbers are live from Supabase. Web keeps its
  // sidebar + card grid.
  Widget _buildMobileBody(BuildContext context, AdminController controller) {
    final auth = Get.find<AuthController>();
    final firstName = auth.userName.trim().isEmpty
        ? 'Admin'
        : auth.userName.trim().split(' ').first;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            var collected = 0;
            var outstanding = 0;
            for (final v in controller.feeVouchers) {
              final total = (v['total'] as num?)?.round() ?? 0;
              if (v['status'] == 'paid') {
                collected += total;
              } else {
                outstanding += total;
              }
            }
            final totalFees = collected + outstanding;
            final pct = totalFees == 0
                ? '0%'
                : '${(collected * 100 / totalFees).round()}%';
            return DashboardHeader(
              title: 'Phintech',
              subtitle: 'Admin console',
              greeting: '${greetingLabel()}, $firstName',
              stats: [
                HeaderStat('Students', money(controller.students.length)),
                HeaderStat('Teachers', money(controller.teachers.length)),
                HeaderStat('Fees', pct),
              ],
              onMenu: () => Scaffold.of(context).openDrawer(),
              onBell: auth.showNotifications,
              bellCount: controller.events.length + controller.exams.length,
              onLock: auth.showChangePasswordDialog,
            );
          }),
          Transform.translate(
            offset: const Offset(0, -32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  enter(
                    SearchPill(
                      hint: 'Search students, teachers, fees',
                      onTap: () => showSearch(
                        context: context,
                        delegate: _AdminSearchDelegate(controller),
                      ),
                    ),
                    120,
                  ),
                  const SizedBox(height: 18),
                  enter(
                    ServicesCard(
                      items: [
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedTeacher,
                          label: 'Teachers',
                          pastel: Pastel.lavender,
                          onTap: () =>
                              Get.to(() => const ManageTeachersScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedStudents,
                          label: 'Students',
                          pastel: Pastel.mint,
                          onTap: () =>
                              Get.to(() => const ClassStudentsScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedAddTeam,
                          label: 'Admissions',
                          pastel: Pastel.sky,
                          onTap: () =>
                              Get.to(() => const ManageStudentsScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedPresentation01,
                          label: 'Assign classes',
                          pastel: Pastel.cream,
                          onTap: () =>
                              Get.to(() => const AssignClassesScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedCalendar03,
                          label: 'Events',
                          pastel: Pastel.pink,
                          onTap: () =>
                              Get.to(() => const SchoolOverviewScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedAssignments,
                          label: 'Exams',
                          pastel: Pastel.peach,
                          onTap: () =>
                              Get.to(() => const SchoolOverviewScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedDollarCircle,
                          label: 'Fees',
                          pastel: Pastel.green,
                          onTap: () =>
                              Get.to(() => const ManageFeesScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedNotification01,
                          label: 'Notices',
                          pastel: Pastel.rose,
                          onTap: auth.showNotifications,
                        ),
                      ],
                    ),
                    220,
                  ),
                  const SizedBox(height: 18),
                  enter(
                    Obx(() {
                      var collected = 0;
                      var outstanding = 0;
                      for (final v in controller.feeVouchers) {
                        final total = (v['total'] as num?)?.round() ?? 0;
                        if (v['status'] == 'paid') {
                          collected += total;
                        } else {
                          outstanding += total;
                        }
                      }
                      return FeesProgressCard(
                        title: 'Fees collected this term',
                        collected: collected,
                        outstanding: outstanding,
                        onTap: () => Get.to(() => const ManageFeesScreen()),
                      );
                    }),
                    340,
                  ),
                  const SizedBox(height: 18),
                  enter(_upcomingSection(controller), 440),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _upcomingSection(AdminController controller) {
    return Obx(() {
      final items = _upcomingItems(controller);
      return SectionCard(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(
              title: 'Upcoming Events & Exams',
              actionLabel: 'See all',
              onAction: () => Get.to(() => const SchoolOverviewScreen()),
            ),
            const SizedBox(height: 6),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'Nothing coming up yet. Add an event or exam and it '
                  'will appear here.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                _upcomingRow(items[i]),
              ],
            const SizedBox(height: 8),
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
    return UpcomingRow(
      day: date == null ? '--' : '${date.day}',
      month: date == null ? '' : months[date.month - 1],
      title: item['title'] ?? '',
      subtitle: item['sub'] ?? '',
      tag: isExam ? 'Exam' : 'Event',
      pastel: isExam ? Pastel.pink : Pastel.sky,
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


// Live search over teachers and students from the dashboard.
class _AdminSearchDelegate extends SearchDelegate<void> {
  final AdminController controller;

  _AdminSearchDelegate(this.controller)
      : super(searchFieldLabel: 'Search students, teachers');

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear_rounded),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return const Center(
        child: Text(
          'Type a name to search teachers and students.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    final teachers = controller.teachers
        .where((t) => '${t['name'] ?? ''}'.toLowerCase().contains(q))
        .toList();
    final students = controller.students
        .where((s) => (s['name'] ?? '').toLowerCase().contains(q))
        .toList();
    if (teachers.isEmpty && students.isEmpty) {
      return Center(
        child: Text(
          'No matches for "$query".',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (teachers.isNotEmpty) ...[
          const SectionTitle(title: 'Teachers'),
          const SizedBox(height: 8),
          for (final t in teachers)
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFECEBFF),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedTeacher,
                  color: Color(0xFF4F52D6),
                  size: 20,
                ),
              ),
              title: Text('${t['name'] ?? ''}'),
              subtitle: Text('${t['subject'] ?? t['email'] ?? ''}'),
              onTap: () {
                close(context, null);
                Get.to(() => const ManageTeachersScreen());
              },
            ),
          const SizedBox(height: 16),
        ],
        if (students.isNotEmpty) ...[
          const SectionTitle(title: 'Students'),
          const SizedBox(height: 8),
          for (final s in students)
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFDFF5E9),
                child: HugeIcon(
                  icon: HugeIcons.strokeRoundedStudent,
                  color: Color(0xFF12805C),
                  size: 20,
                ),
              ),
              title: Text(s['name'] ?? ''),
              subtitle: Text(
                '${s['className'] ?? ''} • Roll ${s['roll'] ?? ''}',
              ),
              onTap: () {
                close(context, null);
                Get.to(() => const ClassStudentsScreen());
              },
            ),
        ],
      ],
    );
  }
}
