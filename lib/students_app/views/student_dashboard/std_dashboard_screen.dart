import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:phintech/students_app/Controllers/std_fee_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/students_app/Controllers/std_dashboard_controller.dart.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/account_drawer.dart';
import 'package:phintech/widgets/app_design.dart';
import 'package:phintech/widgets/animated_widgets.dart';
import 'package:phintech/widgets/web_layout.dart';

class StdDashboardScreen extends StatelessWidget {
  const StdDashboardScreen({Key? key}) : super(key: key);

  // Shared app theme (same AppColors as the Teacher / Admin dashboards)
  static const Color darkCanvas = AppColors.primaryDark;
  static const Color bgSurface = AppColors.background;
  static const Color cardColor = AppColors.white;
  static const Color primaryPurple = AppColors.primary;
  static const Color accentCyan = AppColors.calendar;
  static const Color textDark = AppColors.textPrimary;
  static const Color textSubtle = AppColors.textSecondary;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StdDashboardController());
    final wide = MediaQuery.of(context).size.width >= kWebBreakpoint;

    final navItems = <AccountDrawerItem>[
          AccountDrawerItem(
            icon: Icons.assignment_rounded,
            label: 'Homework',
            color: AppColors.homework,
            onTap: controller.openHomework,
          ),
          AccountDrawerItem(
            icon: Icons.schedule_rounded,
            label: 'Timetable',
            color: AppColors.timetable,
            onTap: controller.openTimetable,
          ),
          AccountDrawerItem(
            icon: Icons.event_note_rounded,
            label: 'DateSheet',
            color: AppColors.datesheet,
            onTap: controller.openDateSheet,
          ),
          AccountDrawerItem(
            icon: Icons.account_balance_wallet_rounded,
            label: 'Fee',
            color: AppColors.calendar,
            onTap: controller.openFeeScreen,
          ),
        ];

    return Scaffold(
      backgroundColor: wide ? bgSurface : cleanSheetBg,
      drawer: wide ? null : AccountDrawer(roleLabel: 'Student', navItems: navItems),
      bottomNavigationBar: wide
          ? null
          : CleanBottomNav(
              items: [
                const CleanNavItem(
                  icon: HugeIcons.strokeRoundedHome01,
                  label: 'Home',
                ),
                CleanNavItem(
                  icon: HugeIcons.strokeRoundedBookOpen01,
                  label: 'Homework',
                  onTap: () {
                    controller.openHomework();
                    return null;
                  },
                ),
                CleanNavItem(
                  icon: HugeIcons.strokeRoundedClock01,
                  label: 'Timetable',
                  onTap: () {
                    controller.openTimetable();
                    return null;
                  },
                ),
                CleanNavItem(
                  icon: HugeIcons.strokeRoundedDollarCircle,
                  label: 'Fees',
                  onTap: () {
                    controller.openFeeScreen();
                    return null;
                  },
                ),
              ],
            ),
      body: Row(
        children: [
          if (wide) WebSidebar(roleLabel: 'Student', navItems: navItems),
          Expanded(
            child: wide
                ? Stack(
        children: [
          // Ambient Radial Glow Background
          Positioned(
            top: -120,
            left: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    primaryPurple.withOpacity(0.22),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            right: -100,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accentCyan.withOpacity(0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          _buildScrollContent(controller, wide),
        ],
      )
                : Builder(
                    builder: (context) =>
                        _buildMobileBody(context, controller),
                  )),
        ],
      ),
    );
  }

  // Mobile layout — clean EduGlass-inspired design: indigo header
  // block with greeting + live stat pills, lavender sheet with
  // pastel Services grid, my-fees progress and upcoming events.
  // All numbers are live from Supabase. Web keeps its sidebar.
  static String? _upcomingForUser;
  static Future<List<Map<String, String>>>? _upcomingFuture;

  Future<List<Map<String, String>>> _loadUpcoming() {
    final userId = Supabase.instance.client.auth.currentUser?.id;
    if (_upcomingFuture == null || _upcomingForUser != userId) {
      _upcomingForUser = userId;
      _upcomingFuture = _fetchUpcoming();
    }
    return _upcomingFuture!;
  }

  Future<List<Map<String, String>>> _fetchUpcoming() async {
    final client = Supabase.instance.client;
    final upcoming = <Map<String, String>>[];
    String timeLabel(dynamic value) {
      final text = value?.toString() ?? '';
      return text.length >= 5 ? text.substring(0, 5) : text;
    }

    try {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final events = await client
          .from('events')
          .select('title, event_date, start_time, event_type')
          .gte('event_date', today)
          .order('event_date')
          .limit(5);
      for (final e in events) {
        upcoming.add({
          'title': '${e['title'] ?? ''}',
          'dateRaw': '${e['event_date'] ?? ''}',
          'sub': [
            '${e['event_type'] ?? ''}',
            timeLabel(e['start_time']),
          ].where((s) => s.trim().isNotEmpty).join(' • '),
          'kind': 'event',
        });
      }
      final exams = await client
          .from('exams')
          .select('subject, exam_date, start_time, classes(name)')
          .gte('exam_date', today)
          .order('exam_date')
          .limit(5);
      for (final e in exams) {
        final cls = e['classes'];
        upcoming.add({
          'title': '${e['subject'] ?? ''} Exam',
          'dateRaw': '${e['exam_date'] ?? ''}',
          'sub': [
            cls is Map ? '${cls['name'] ?? ''}' : '',
            timeLabel(e['start_time']),
          ].where((s) => s.trim().isNotEmpty).join(' • '),
          'kind': 'exam',
        });
      }
    } catch (_) {
      // Phase 2 tables not live yet — upcoming stays empty.
    }
    upcoming.sort((a, b) => (a['dateRaw'] ?? '').compareTo(b['dateRaw'] ?? ''));
    return upcoming.take(3).toList();
  }

  Widget _buildMobileBody(
    BuildContext context,
    StdDashboardController controller,
  ) {
    final auth = Get.find<AuthController>();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Obx(() {
            final name = controller.studentName.value.trim().isNotEmpty
                ? controller.studentName.value.trim()
                : auth.userName.trim();
            final firstName = name.isEmpty ? 'Student' : name.split(' ').first;
            return DashboardHeader(
              title: 'Phintech',
              subtitle: 'Student console',
              greeting: '${greetingLabel()}, $firstName',
              stats: [
                HeaderStat(
                  'Class',
                  controller.studentClass.value.isEmpty
                      ? '—'
                      : controller.studentClass.value,
                ),
                HeaderStat(
                  'Roll No',
                  controller.rollNumber.value.isEmpty
                      ? '—'
                      : controller.rollNumber.value,
                ),
                HeaderStat(
                  'Attendance',
                  '${controller.attendancePercentage.value.round()}%',
                ),
              ],
              onMenu: () => Scaffold.of(context).openDrawer(),
              onBell: auth.showNotifications,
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
                    ServicesCard(
                      items: [
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedBookOpen01,
                          label: 'Homework',
                          pastel: Pastel.mint,
                          onTap: controller.openHomework,
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedClock01,
                          label: 'Timetable',
                          pastel: Pastel.sky,
                          onTap: controller.openTimetable,
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedNote01,
                          label: 'Date Sheet',
                          pastel: Pastel.peach,
                          onTap: controller.openDateSheet,
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedDollarCircle,
                          label: 'Fees',
                          pastel: Pastel.green,
                          onTap: controller.openFeeScreen,
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedNotification01,
                          label: 'Notices',
                          pastel: Pastel.rose,
                          onTap: auth.showNotifications,
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedUserCircle,
                          label: 'My Profile',
                          pastel: Pastel.grey,
                          onTap: auth.showProfileDialog,
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedLockPassword,
                          label: 'Password',
                          pastel: Pastel.lavender,
                          onTap: auth.showChangePasswordDialog,
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedSchool,
                          label: 'About',
                          pastel: Pastel.cream,
                          onTap: auth.showAboutDialog,
                        ),
                      ],
                    ),
                    160,
                  ),
                  const SizedBox(height: 18),
                  enter(_feeProgress(controller), 300),
                  const SizedBox(height: 18),
                  enter(_upcomingSection(), 420),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _feeProgress(StdDashboardController controller) {
    return Obx(() {
      final fee = controller.feeController;
      if (!fee.hasRealVoucher) {
        return const SectionCard(
          child: Row(
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedDollarCircle,
                color: Color(0xFF2E7D32),
                size: 26,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No fee voucher issued yet. Your bill will appear '
                  'here when the Admin generates it.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        );
      }
      final v = fee.currentVoucher;
      final total = ((v['tuitionFee'] as num?) ?? 0) +
          ((v['examFee'] as num?) ?? 0) +
          ((v['labCharges'] as num?) ?? 0) -
          ((v['discount'] as num?) ?? 0);
      final paid = v['status'] == StdFeeStatus.paid;
      return FeesProgressCard(
        title: 'My Fees — ${v['month'] ?? ''}',
        collected: paid ? total.round() : 0,
        outstanding: paid ? 0 : total.round(),
        onTap: controller.openFeeScreen,
      );
    });
  }

  Widget _upcomingSection() {
    return FutureBuilder<List<Map<String, String>>>(
      future: _loadUpcoming(),
      builder: (context, snapshot) {
        final items = snapshot.data ?? const <Map<String, String>>[];
        return SectionCard(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(title: 'Upcoming Events & Exams'),
              const SizedBox(height: 6),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Nothing coming up yet.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: AppColors.border),
                  _upcomingRow(items[i]),
                ],
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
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

  // Scrollable dashboard content, shared by web (inside the old
  // glow stack) and mobile (on the Liquid Glass backdrop).
  // Mobile-only extras are gated on !wide inside the slivers.
  Widget _buildScrollContent(StdDashboardController controller, bool wide) {
    return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 1120 : 860),
                child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: _dashboardSlivers(controller, wide),
            ),
            ),
          ),
          );
  }

  List<Widget> _dashboardSlivers(
      StdDashboardController controller, bool wide) {
    return [
                // Top Custom Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                    child: _buildLuxuryHeader(controller, showMenu: !wide),
                  ),
                ),

                // Hero Identity Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 100),
                      child: _buildStudentHeroCard(controller),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Liquid Glass (mobile only): one big Quick
                // Access glass icon card, mirroring Admin/Teacher.
                if (!wide) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: FadeSlideIn(
                        delay: const Duration(milliseconds: 180),
                        child: _quickAccessCard(controller),
                      ),
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 20)),
                ],

                // Bento Matrix 2x2: Core Stats & Fee Snapshot
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 220),
                      child: _buildBentoStatsGrid(controller, mobile: !wide),
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 22)),

                // Live Schedule Header & Carousel
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: _buildSectionBar(
                      title: "Today's Schedule",
                      actionLabel: "Full Week",
                      onTap: controller.openTimetable,
                      mobile: !wide,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverToBoxAdapter(
                  child: _buildScheduleSlider(controller),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),

                // Pending Deliverables & Tasks
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: _buildSectionBar(
                      title: "Tasks & Homework",
                      actionLabel: "View All",
                      onTap: controller.openHomework,
                      mobile: !wide,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: _buildTaskDeliverablesList(controller),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 20)),

                // Upcoming Exam Highlight Card
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: _buildExamNoticeCard(controller),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 35)),
    ];
  }

  // Liquid Glass Quick Access (mobile only): all four student
  // tools in one glass card, headings underneath, staggered in.
  Widget _quickAccessCard(StdDashboardController controller) {
    return SectionCard(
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
                  icon: Icons.assignment_rounded,
                  label: 'Homework',
                  color: AppColors.homework,
                  delayMs: 210,
                  onTap: controller.openHomework,
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.schedule_rounded,
                  label: 'Timetable',
                  color: AppColors.timetable,
                  delayMs: 300,
                  onTap: controller.openTimetable,
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.event_note_rounded,
                  label: 'Date Sheet',
                  color: AppColors.datesheet,
                  delayMs: 390,
                  onTap: controller.openDateSheet,
                ),
              ),
              Expanded(
                child: _quickAccessItem(
                  icon: Icons.account_balance_wallet_rounded,
                  label: 'Fees',
                  color: AppColors.fees,
                  delayMs: 480,
                  onTap: controller.openFeeScreen,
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
              Container(
                height: 58,
                width: 58,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Icon(icon, color: color, size: 27),
              ),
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

  // Top Minimal Navigation Bar
  Widget _buildLuxuryHeader(StdDashboardController controller,
      {bool showMenu = true}) {
    final auth = Get.find<AuthController>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            if (showMenu) ...[
              // Menu button (opens the account drawer)
              Builder(
                builder: (headerContext) => IconButton(
                  onPressed: () => Scaffold.of(headerContext).openDrawer(),
                  icon: const Icon(Icons.menu_rounded, color: textDark),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
              const SizedBox(width: 4),
            ],
            Container(
              height: 46,
              width: 46,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: primaryPurple.withOpacity(0.4), width: 1.5),
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/phintech_logo.jpeg',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: darkCanvas,
                    alignment: Alignment.center,
                    child: const Icon(Icons.school_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'PORTAL 2.0',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: primaryPurple.withOpacity(0.9),
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                Obx(() => Text(
                  'Hey, ${controller.studentName.value.split(" ").first}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: textDark,
                    letterSpacing: -0.4,
                  ),
                )),
              ],
            ),
          ],
        ),

        // Action Buttons: Fee & Notification Pill
        Row(
          children: [
            InkWell(
              onTap: () =>
                  Get.find<AuthController>().showChangePasswordDialog(),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.lock_rounded, size: 16, color: primaryPurple),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: controller.openFeeScreen,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: const [
                    Icon(Icons.account_balance_wallet_outlined, size: 16, color: primaryPurple),
                    SizedBox(width: 6),
                    Text(
                      'Fee',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: textDark),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: auth.showNotifications,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.notifications_none_rounded,
                    size: 16, color: primaryPurple),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Hero Card: Dark Obsidian Velvet Card with Gold accents
  Widget _buildStudentHeroCard(StdDashboardController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: darkCanvas,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: darkCanvas.withOpacity(0.35),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
        gradient: AppColors.welcomeGradient,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.15)),
                    ),
                    child: Obx(() => Text(
                      '${controller.studentClass.value} • Section A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.3,
                      ),
                    )),
                  ),
                  const SizedBox(height: 12),
                  Obx(() => Text(
                    controller.studentName.value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  )),
                  const SizedBox(height: 3),
                  Obx(() => Text(
                    'Campus Roll: 0${controller.rollNumber.value}',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  )),
                ],
              ),

              // Attendance Ring Meter
              Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 52,
                        height: 52,
                        child: Obx(() => CircularProgressIndicator(
                          value: controller.attendancePercentage.value / 100,
                          backgroundColor: Colors.white.withOpacity(0.08),
                          color: const Color(0xFF10B981),
                          strokeWidth: 5,
                        )),
                      ),
                      Obx(() => Text(
                        '${controller.attendancePercentage.value.toInt()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 13,
                        ),
                      )),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Presence',
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 20),
          Container(
            height: 1,
            color: Colors.white.withOpacity(0.08),
          ),
          const SizedBox(height: 14),

          // Card Footer Quick Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.verified_rounded, color: accentCyan, size: 16),
                  SizedBox(width: 6),
                  Text(
                    'Academic Term 2026-27',
                    style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
              InkWell(
                onTap: controller.openDateSheet,
                child: Row(
                  children: const [
                    Text(
                      'Exam Card',
                      style: TextStyle(color: Color(0xFFFBBF24), fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(width: 2),
                    Icon(Icons.arrow_right_alt_rounded, color: Color(0xFFFBBF24), size: 18),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Bento Box Matrix (Fee status banner & Metrics in modern asymmetric layout)
  Widget _buildBentoStatsGrid(StdDashboardController controller,
      {bool mobile = false}) {
    return Column(
      children: [
        // 1. Fee Dynamic FinTech Bar
        Obx(() {
          final isPending = controller.feeController.hasPendingDues;
          final hasVoucher =
              controller.feeController.currentVoucher['voucherId'] !=
                  null;
          return InkWell(
            onTap: controller.openFeeScreen,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isPending ? const Color(0xFFFECACA) : const Color(0xFFA7F3D0),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isPending ? Colors.red : Colors.green).withOpacity(0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: isPending ? const Color(0xFFFEF2F2) : const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isPending ? Icons.account_balance_rounded : Icons.check_circle_rounded,
                      color: isPending ? const Color(0xFFDC2626) : const Color(0xFF059669),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          !hasVoucher
                              ? 'No Fee Voucher Yet'
                              : isPending
                                  ? '${controller.feeController.currentVoucher['month']} Voucher Unpaid'
                                  : 'Tuition Dues Cleared',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: isPending ? const Color(0xFF991B1B) : const Color(0xFF065F46),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          !hasVoucher
                              ? 'Your voucher will appear here once issued'
                              : isPending
                                  ? 'Pay Rs. ${controller.feeController.totalPayable} before ${controller.feeController.currentVoucher['dueDate']}'
                                  : 'All accounts up-to-date',
                          style: TextStyle(fontSize: 11, color: textSubtle),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isPending ? const Color(0xFFEF4444) : const Color(0xFF10B981),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      !hasVoucher
                          ? 'View'
                          : isPending
                              ? 'Pay Now'
                              : 'Receipt',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: 12),

        // 2. Metrics Dual Bento Row
        Row(
          children: [
            Expanded(
              child: _bentoTile(
                title: "Today's Lectures",
                count: controller.todayPeriodsCount,
                mobile: mobile,
                caption: "Periods on roster",
                icon: Icons.access_time_filled_rounded,
                accentColor: primaryPurple,
                softColor: const Color(0xFFEDEFFF),
                onTap: controller.openTimetable,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _bentoTile(
                title: "Homework Due",
                count: controller.pendingHomeworkCount,
                mobile: mobile,
                caption: "Tasks pending",
                icon: Icons.drive_file_rename_outline_rounded,
                accentColor: const Color(0xFFF97316),
                softColor: const Color(0xFFFFF7ED),
                onTap: controller.openHomework,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _bentoTile({
    required String title,
    required int count,
    bool mobile = false,
    required String caption,
    required IconData icon,
    required Color accentColor,
    required Color softColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: softColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accentColor, size: 20),
                ),
                // Mobile counts up (Liquid Glass); web unchanged.
                if (mobile)
                  AnimatedCounter(
                    value: count,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: textDark,
                    ),
                  )
                else
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: textDark,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: textDark),
            ),
            const SizedBox(height: 2),
            Text(
              caption,
              style: const TextStyle(fontSize: 11, color: textSubtle),
            ),
          ],
        ),
      ),
    );
  }

  // Section Bar with Pill Trigger
  Widget _buildSectionBar({
    required String title,
    required String actionLabel,
    required VoidCallback onTap,
    bool mobile = false,
  }) {
    // Mobile uses the shared Liquid Glass SectionTitle.
    if (mobile) {
      return SectionTitle(
        title: title,
        actionLabel: actionLabel,
        onAction: onTap,
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: textDark),
        ),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              children: [
                Text(
                  actionLabel,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: primaryPurple),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.arrow_forward_ios_rounded, size: 10, color: primaryPurple),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // Class Schedule Horizon Slider
  Widget _buildScheduleSlider(StdDashboardController controller) {
    final classes = controller.todayClasses;

    if (classes.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: _emptyContainer("No lectures lined up for today"),
      );
    }

    return SizedBox(
      height: 132,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: classes.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = classes[index];
          final bool isFirst = index == 0;

          return Container(
            width: 205,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isFirst ? darkCanvas : cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isFirst ? Colors.transparent : Colors.grey.shade100,
              ),
              boxShadow: [
                BoxShadow(
                  color: isFirst
                      ? darkCanvas.withOpacity(0.2)
                      : Colors.black.withOpacity(0.02),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isFirst
                            ? Colors.white.withOpacity(0.15)
                            : const Color(0xFFEDEFFF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Slot ${item['period']}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isFirst ? Colors.white : primaryPurple,
                        ),
                      ),
                    ),
                    Text(
                      item['room'] ?? '',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isFirst ? Colors.white60 : textSubtle,
                      ),
                    ),
                  ],
                ),
                Text(
                  item['subject'] ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: isFirst ? Colors.white : textDark,
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 13,
                      color: isFirst ? Colors.white60 : textSubtle,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item['time'] ?? '',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isFirst ? Colors.white70 : textSubtle,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Homework Task Stack
  Widget _buildTaskDeliverablesList(StdDashboardController controller) {
    final hw = controller.myHomework;

    if (hw.isEmpty) {
      return _emptyContainer("All clear! No pending deliverables.");
    }

    return Column(
      children: hw.take(2).map((item) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade100),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.015),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.description_outlined, color: primaryPurple, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item['subject'] ?? '',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: primaryPurple,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Due ${item['dueDate']}',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item['title'] ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item['description'] ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: textSubtle),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // Exam Highlight Alert
  Widget _buildExamNoticeCard(StdDashboardController controller) {
    final exam = controller.nextExam;
    if (exam == null) return const SizedBox.shrink();

    return InkWell(
      onTap: controller.openDateSheet,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Color(0xFFFEF3C7),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.military_tech_rounded, color: Color(0xFFD97706), size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${exam['subject']} Examination',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF92400E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Scheduled on ${exam['date']} (${exam['time']})',
                    style: const TextStyle(fontSize: 12, color: Color(0xFFB45309)),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Color(0xFFB45309)),
          ],
        ),
      ),
    );
  }

  Widget _emptyContainer(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Center(
        child: Text(
          message,
          style: const TextStyle(color: textSubtle, fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}