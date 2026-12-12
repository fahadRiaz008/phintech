import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:phintech/teachers_app/controllers/classes_controller/classes_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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

class TeacherDashboard extends StatefulWidget {
  const TeacherDashboard({super.key});

  @override
  State<TeacherDashboard> createState() => _TeacherDashboardState();
}

class _TeacherHomeData {
  final int studentCount;
  final int upcomingCount;
  final List<Map<String, String>> upcoming;

  const _TeacherHomeData(this.studentCount, this.upcomingCount, this.upcoming);
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  late final ClassesController _classesController;
  late final Future<_TeacherHomeData> _homeFuture;

  @override
  void initState() {
    super.initState();
    _classesController = Get.isRegistered<ClassesController>()
        ? Get.find<ClassesController>()
        : Get.put(ClassesController());
    _homeFuture = _loadHomeData();
  }

  // Live numbers: students in my assigned classes + upcoming
  // events/exams (row-level security scopes both to this teacher).
  Future<_TeacherHomeData> _loadHomeData() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    var studentCount = 0;
    final upcoming = <Map<String, String>>[];

    try {
      if (user != null) {
        final rows = await client
            .from('teacher_classes')
            .select('class_id')
            .eq('teacher_id', user.id);
        final classIds = [for (final r in rows) r['class_id']];
        if (classIds.isNotEmpty) {
          final students = await client
              .from('students')
              .select('profile_id')
              .inFilter('class_id', classIds);
          studentCount = students.length;
        }
      }
    } catch (_) {
      // Tables not live yet — counts stay at zero.
    }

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
    return _TeacherHomeData(
      studentCount,
      upcoming.length,
      upcoming.take(3).toList(),
    );
  }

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
        backgroundColor: wide ? AppColors.background : cleanSheetBg,
        drawer: wide
            ? null
            : AccountDrawer(roleLabel: 'Teacher', navItems: navItems),
        bottomNavigationBar: wide
            ? null
            : CleanBottomNav(
                items: [
                  const CleanNavItem(
                    icon: HugeIcons.strokeRoundedHome01,
                    label: 'Home',
                  ),
                  CleanNavItem(
                    icon: HugeIcons.strokeRoundedUserGroup,
                    label: 'Classes',
                    onTap: () => Get.to(() => ClassesScreen()),
                  ),
                  CleanNavItem(
                    icon: HugeIcons.strokeRoundedBookOpen01,
                    label: 'Homework',
                    onTap: () => Get.to(() => HomeworkClasses()),
                  ),
                  CleanNavItem(
                    icon: HugeIcons.strokeRoundedCalendar03,
                    label: 'Calendar',
                    onTap: () => Get.to(() => CalendarScreen()),
                  ),
                ],
              ),
        body: wide
            ? _buildWebBody(navItems, gap)
            : Builder(
                builder: (context) => _buildMobileBody(context),
              ),
      ),
    );
  }

  // Mobile layout — clean EduGlass-inspired design: indigo header
  // block with greeting + live stat pills, lavender sheet with
  // pastel Services grid, my-classes chips and upcoming events.
  // All numbers are live from Supabase. Web keeps its sidebar.
  Widget _buildMobileBody(BuildContext context) {
    final auth = Get.find<AuthController>();
    final firstName = auth.userName.trim().isEmpty
        ? 'Teacher'
        : auth.userName.trim().split(' ').first;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<_TeacherHomeData>(
            future: _homeFuture,
            builder: (context, snapshot) {
              final data = snapshot.data;
              return Obx(
                () => DashboardHeader(
                  title: 'Phintech',
                  subtitle: 'Teacher console',
                  greeting: '${greetingLabel()}, $firstName',
                  stats: [
                    HeaderStat(
                      'My Classes',
                      money(_classesController.classes.length),
                    ),
                    HeaderStat(
                      'Students',
                      data == null ? '…' : money(data.studentCount),
                    ),
                    HeaderStat(
                      'Upcoming',
                      data == null ? '…' : money(data.upcomingCount),
                    ),
                  ],
                  onMenu: () => Scaffold.of(context).openDrawer(),
                  onBell: auth.showNotifications,
                  bellCount: data?.upcomingCount ?? 0,
                  onLock: auth.showChangePasswordDialog,
                ),
              );
            },
          ),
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
                          icon: HugeIcons.strokeRoundedUserGroup,
                          label: 'Classes',
                          pastel: Pastel.lavender,
                          onTap: () => Get.to(() => ClassesScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedBookOpen01,
                          label: 'Homework',
                          pastel: Pastel.mint,
                          onTap: () => Get.to(() => HomeworkClasses()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedCalendar03,
                          label: 'Calendar',
                          pastel: Pastel.pink,
                          onTap: () => Get.to(() => CalendarScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedClock01,
                          label: 'Timetable',
                          pastel: Pastel.sky,
                          onTap: () => Get.to(() => TimetableScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedNote01,
                          label: 'Date Sheet',
                          pastel: Pastel.peach,
                          onTap: () => Get.to(() => DateSheetScreen()),
                        ),
                        ServiceItem(
                          icon: HugeIcons.strokeRoundedStudents,
                          label: 'Students',
                          pastel: Pastel.green,
                          onTap: () => Get.to(() => ClassesScreen()),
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
                      ],
                    ),
                    160,
                  ),
                  const SizedBox(height: 18),
                  enter(_myClassesCard(), 300),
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

  Widget _myClassesCard() {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            title: 'My Classes',
            actionLabel: 'Open',
            onAction: () => Get.to(() => ClassesScreen()),
          ),
          const SizedBox(height: 14),
          Obx(() {
            final classes = _classesController.classes;
            if (classes.isEmpty) {
              return const Text(
                'No classes assigned yet. Ask the Admin to assign '
                'your classes.',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              );
            }
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final name in classes)
                  PressScale(
                    onTap: () => Get.to(() => ClassesScreen()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Pastel.lavender.bg,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        name,
                        style: TextStyle(
                          color: Pastel.lavender.fg,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _upcomingSection() {
    return FutureBuilder<_TeacherHomeData>(
      future: _homeFuture,
      builder: (context, snapshot) {
        final items = snapshot.data?.upcoming ?? const <Map<String, String>>[];
        return SectionCard(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(
                title: 'Upcoming Events & Exams',
                actionLabel: 'See all',
                onAction: () => Get.to(() => CalendarScreen()),
              ),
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

  Widget _sectionLabel(String text) => SectionTitle(title: text);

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
