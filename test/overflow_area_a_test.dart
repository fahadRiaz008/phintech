// Overflow audit, Area A: dashboards / header / hadith / login /
// drawer / sidebar / shared widgets.
//
// Renders every Area A surface with worst-case content (very long
// names, emails, subjects and class names, big numbers) at phone
// widths (320/360/390), short heights and web widths (1024/1200),
// in BOTH themes, and fails on any RenderFlex overflow surfaced
// through tester.takeException().

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/controllers/admin_controller.dart';
import 'package:phintech/admin_app/views/admin_dashboard/admin_dashboard.dart';
import 'package:phintech/login/login_view.dart';
import 'package:phintech/login/splash_view.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/students_app/Controllers/std_dashboard_controller.dart.dart';
import 'package:phintech/students_app/views/student_dashboard/std_dashboard_screen.dart';
import 'package:phintech/teachers_app/controllers/classes_controller/classes_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/views/TeacherDashboard/TeacherDashboard.dart';
import 'package:phintech/widgets/account_drawer.dart';
import 'package:phintech/widgets/attendance_data.dart';
import 'package:phintech/widgets/attendance_widgets.dart';
import 'package:phintech/widgets/daily_hadith.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:phintech/widgets/people_list.dart';
import 'package:phintech/widgets/teaching_data.dart';
import 'package:phintech/widgets/teaching_forms.dart';
import 'package:phintech/widgets/web_layout.dart';

const _longName = 'Muhammad Abdullah Bin Abdul Rahman Al Hashmi';
const _longEmail = 'muhammad.abdullah.bin.abdul.rahman@phintech-school.edu.pk';
const _longClass = 'Grade 10 - Science Section A (Morning Shift)';
const _longSubject = 'Advanced Mathematics and Computer Science';

class _FakeAuth extends AuthController {
  @override
  String get userName => _longName;
  @override
  String get userEmail => _longEmail;
  @override
  Future<bool> restoreSession() async => true;
}

class _FakeAdmin extends AdminController {
  // ignore: must_call_super
  // ignore: must_call_super
  @override
  void onInit() {}
  // Read the observable lists so the dashboard's Obx tracks them,
  // exactly like the real getters.
  @override
  int get totalTeachers => teachers.length + 1234;
  @override
  int get totalStudents => students.length + 123456;
}

class _FakeStd extends StdDashboardController {
  // ignore: must_call_super
  @override
  void onInit() {
    studentName.value = _longName;
    studentClass.value = _longClass;
    rollNumber.value = '123456';
    attendancePercentage.value = 100;
  }
}

class _FakeClasses extends ClassesController {
  // ignore: must_call_super
  @override
  void onInit() {
    classes.assignAll(List.generate(12, (i) => 'Grade ${i + 1} - Section A'));
  }
}

void _registerFakes() {
  Get.put<AuthController>(_FakeAuth());
  Get.put<AdminController>(_FakeAdmin());
  Get.put<StdDashboardController>(_FakeStd());
  Get.put<ClassesController>(_FakeClasses());
}

Future<void> _pump(
  WidgetTester tester,
  Size size,
  Widget home, {
  bool dark = false,
  double textScale = 1.0,
  String reason = '',
}) async {
  AppColors.dark = dark;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GetMaterialApp(
      theme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: home,
    ),
  );
  await tester.pump(const Duration(milliseconds: 1000));
  final exception = tester.takeException();
  expect(
    exception,
    isNull,
    reason:
        'overflow at $size dark=$dark scale=$textScale $reason\n'
        '${exception is FlutterError ? exception.diagnostics.map((d) => d.toStringDeep()).join('\n') : exception}',
  );
}

Widget _scrollPage(List<Widget> children) {
  return Scaffold(
    backgroundColor: AppColors.background,
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            children[i],
          ],
        ],
      ),
    ),
  );
}

Hadith get _longestHadith => kDailyAhadith.reduce(
  (a, b) =>
      (a.arabic.length + a.urdu.length) >= (b.arabic.length + b.urdu.length)
      ? a
      : b,
);

List<AccountDrawerItem> get _longNavItems => [
  AccountDrawerItem(
    icon: Icons.people_rounded,
    label: 'Manage Teachers and Teaching Staff Members',
    color: AppColors.classes,
    onTap: () {},
  ),
  AccountDrawerItem(
    icon: Icons.assignment_rounded,
    label: 'Assign Classes to Teachers for the Whole School Year',
    color: AppColors.primary,
    onTap: () {},
  ),
  AccountDrawerItem(
    icon: Icons.event_note_rounded,
    label: 'Events, Examinations and Announcements',
    color: AppColors.datesheet,
    onTap: () {},
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(_registerFakes);
  tearDown(() {
    AppColors.dark = false;
    Get.reset();
  });

  // ---------------------------------------------------------------
  // Header + hadith banner
  // ---------------------------------------------------------------
  for (final dark in [false, true]) {
    for (final width in [320.0, 360.0, 390.0, 1200.0]) {
      testWidgets('header + longest hadith at $width dark=$dark', (
        tester,
      ) async {
        await _pump(
          tester,
          Size(width, 900),
          _scrollPage([
            ModernDashboardHeader(
              greeting: 'Good Morning, Welcome Back To School',
              // No maxLines/ellipsis of its own: the header's
              // DefaultTextStyle must keep it on one line.
              name: const Text(_longName),
              roleLabel: 'SCHOOL ADMINISTRATOR',
              roleIcon: Icons.admin_panel_settings_rounded,
              showMenu: true,
              onNotifications: () {},
            ),
            SizedBox(
              height: width >= 1024 ? 268 : 300,
              child: HadithBannerCard(
                hadith: _longestHadith,
                stats: const [
                  BannerStat(
                    Icons.people_rounded,
                    '1,234 Teachers and Staff Members',
                  ),
                  BannerStat(Icons.school_rounded, _longClass),
                  BannerStat(
                    Icons.calendar_month_rounded,
                    'Wednesday, 31 December 2026',
                  ),
                ],
              ),
            ),
          ]),
          dark: dark,
        );
        expect(find.text('Lesson of the Day'), findsOneWidget);
      });
    }

    // Short banner (short phone / landscape-ish heights): the
    // hadith must scale down, never overflow the card.
    for (final height in [170.0, 210.0]) {
      testWidgets('hadith banner short height $height dark=$dark', (
        tester,
      ) async {
        await _pump(
          tester,
          const Size(320, 640),
          _scrollPage([
            SizedBox(
              height: height,
              child: HadithBannerCard(
                hadith: _longestHadith,
                stats: const [BannerStat(Icons.school_rounded, _longClass)],
              ),
            ),
          ]),
          dark: dark,
        );
      });
    }

    testWidgets('header at 320 with 1.3 text scale dark=$dark', (tester) async {
      await _pump(
        tester,
        const Size(320, 700),
        _scrollPage([
          ModernDashboardHeader(
            greeting: 'Good Afternoon',
            name: const Text(_longName),
            roleLabel: 'TEACHER',
            roleIcon: Icons.co_present_rounded,
            showMenu: true,
            onNotifications: () {},
          ),
        ]),
        dark: dark,
        textScale: 1.3,
      );
    });
  }

  // ---------------------------------------------------------------
  // Shared widgets (glass_polish / people_list / attendance)
  // ---------------------------------------------------------------
  for (final dark in [false, true]) {
    for (final width in [320.0, 360.0, 390.0, 1200.0]) {
      testWidgets('shared widgets long content at $width dark=$dark', (
        tester,
      ) async {
        await _pump(
          tester,
          Size(width, 1000),
          _scrollPage([
            GlassSummaryBand(
              title: 'Teaching Staff and School Administration Overview',
              subtitle:
                  'Our teachers and staff members — the pride of our school',
              icon: Icons.person_rounded,
              gradientColors: [AppColors.primary, const Color(0xFF0B6E7A)],
              stats: const [
                GlassStat(
                  icon: Icons.people_rounded,
                  label: 'Teachers and Staff Members',
                  value: 1234567,
                ),
                GlassStat(
                  icon: Icons.meeting_room_rounded,
                  label: 'Class Assignments This Year',
                  value: 987654,
                ),
                GlassStat(
                  icon: Icons.school_rounded,
                  label: 'Students Enrolled',
                  value: 123456,
                ),
                GlassStat(
                  icon: Icons.payments_rounded,
                  label: 'Fees Collected (PKR)',
                  value: 98765432,
                ),
              ],
            ),
            ModernInnerHeader(
              title: 'Class Timetable and Weekly Period Schedule',
              subtitle: 'Weekly periods for $_longClass',
              icon: Icons.schedule_rounded,
              onBack: () {},
            ),
            Row(
              children: [
                SubjectPill(subject: _longSubject),
                const SizedBox(width: 8),
                const Expanded(child: Text('Period 1')),
              ],
            ),
            Row(
              children: [
                for (final day in [
                  'Monday',
                  'Tuesday',
                  'Wednesday',
                  'Thursday',
                  'Friday',
                ])
                  Expanded(
                    child: DayChip(
                      label: day,
                      selected: day == 'Wednesday',
                      isToday: true,
                      color: AppColors.primary,
                      onTap: () {},
                    ),
                  ),
              ],
            ),
            const TimelineTile(
              time: '08:00 AM - 08:45 AM',
              periodLabel: 'Period 12 of 12',
              subject: _longSubject,
              meta: '$_longClass • Room 204 • $_longName',
              highlighted: true,
            ),
            TimelineTile(
              time: '09:00 AM',
              periodLabel: 'P2',
              subject: _longSubject,
              meta: _longClass,
              isLast: true,
              trailing: TeachingCardMenu(onEdit: () {}, onDelete: () {}),
            ),
            const SoftCard(
              child: Text(
                'A very long piece of card content that must wrap '
                'inside the soft card instead of pushing past its '
                'edges on a narrow phone screen.',
              ),
            ),
            PeopleSearchField(
              controller: TextEditingController(),
              hintText: 'Search teachers by name, email, subject or class...',
              query: 'muhammad abdullah',
              onChanged: (_) {},
              resultText: 'Showing 1,234 of 123,456 teachers and staff',
            ),
            PersonTile(
              name: _longName,
              meta: '$_longSubject • $_longClass',
              pillLabel: _longSubject,
              pillIcon: Icons.calculate_rounded,
              onTap: () {},
              actions: [
                PersonTileAction(
                  icon: Icons.insights_rounded,
                  tooltip: 'Performance',
                  color: AppColors.primary,
                  onTap: () {},
                ),
                PersonTileAction(
                  icon: Icons.edit_rounded,
                  tooltip: 'Edit teacher',
                  color: Colors.teal,
                  onTap: () {},
                ),
                PersonTileAction(
                  icon: Icons.delete_rounded,
                  tooltip: 'Delete teacher',
                  color: Colors.red,
                  onTap: () {},
                ),
              ],
            ),
            ResponsivePeopleTiles(
              children: [
                PersonTile(
                  name: _longName,
                  meta: _longClass,
                  pillLabel: 'Roll 123456',
                  actions: [
                    PersonTileAction(
                      icon: Icons.edit_rounded,
                      tooltip: 'Edit',
                      color: Colors.teal,
                      onTap: () {},
                    ),
                    PersonTileAction(
                      icon: Icons.delete_rounded,
                      tooltip: 'Delete',
                      color: Colors.red,
                      onTap: () {},
                    ),
                  ],
                ),
                const PersonTile(name: _longName, meta: _longEmail),
              ],
            ),
            Row(
              children: [
                const PercentRing(
                  percent: 100,
                  size: 84,
                  caption: 'Attendance this term',
                ),
                const SizedBox(width: 12),
                const PercentRing(percent: 99.9, size: 64, caption: 'Present'),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const StatusPill(
                        status: 'Leave (Approved by Administration)',
                      ),
                      const SizedBox(height: 8),
                      const AnimatedPercentBar(percent: 87.5),
                      const SizedBox(height: 8),
                      SectionTitle(text: 'Attendance Summary for $_longClass'),
                    ],
                  ),
                ),
              ],
            ),
            ClassChipsRow(
              classes: const [
                ClassInfo(id: '1', name: _longClass),
                ClassInfo(id: '2', name: 'Grade 9 - Computer Science B'),
                ClassInfo(id: '3', name: 'Grade 8 - Section C'),
              ],
              selectedId: '1',
              onSelected: (_) {},
            ),
            Row(
              children: [
                Expanded(
                  child: DateSelectorButton(
                    date: DateTime(2026, 12, 31),
                    onChanged: (_) {},
                  ),
                ),
              ],
            ),
            const SectionCard(
              child: Text(
                'Section card content with a long unbroken reference '
                'muhammad.abdullah.bin.abdul.rahman@phintech-school.edu.pk '
                'inside it.',
              ),
            ),
            // Empty state squeezed into a short area.
            const SizedBox(
              height: 210,
              child: GlassEmptyState(
                icon: Icons.school_rounded,
                title: 'No students found in this class section yet',
                subtitle:
                    'Admit a student to this class to get started with '
                    'attendance, homework, timetable and results.',
              ),
            ),
          ]),
          dark: dark,
        );
      });
    }

    testWidgets('shared widgets at 320 with 1.3 text scale dark=$dark', (
      tester,
    ) async {
      await _pump(
        tester,
        const Size(320, 900),
        _scrollPage([
          GlassSummaryBand(
            title: 'Teaching Staff',
            subtitle: 'Our teachers — the pride of our school',
            icon: Icons.person_rounded,
            gradientColors: [AppColors.primary, const Color(0xFF0B6E7A)],
            stats: const [
              GlassStat(
                icon: Icons.people_rounded,
                label: 'Teachers',
                value: 12345,
              ),
              GlassStat(
                icon: Icons.school_rounded,
                label: 'Students',
                value: 123456,
              ),
              GlassStat(
                icon: Icons.meeting_room_rounded,
                label: 'Classes',
                value: 1234,
              ),
            ],
          ),
          const PersonTile(
            name: _longName,
            meta: _longClass,
            pillLabel: 'Mathematics',
          ),
          const TimelineTile(
            time: '08:00 AM',
            periodLabel: 'P1',
            subject: 'Mathematics',
            meta: _longClass,
            highlighted: true,
          ),
        ]),
        dark: dark,
        textScale: 1.3,
      );
    });

    // Attendance scaffold: long AppBar title/subtitle + actions.
    testWidgets('attendance scaffold long title dark=$dark', (tester) async {
      await _pump(
        tester,
        const Size(320, 640),
        AttendanceScaffold(
          title: 'Attendance Report for $_longClass',
          subtitle: 'Daily attendance summary and class report history',
          actions: [
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.calendar_month_rounded),
            ),
            IconButton(
              onPressed: () {},
              icon: const Icon(Icons.download_rounded),
            ),
          ],
          body: const Center(child: Text('Body')),
        ),
        dark: dark,
      );
    });
  }

  // ---------------------------------------------------------------
  // Drawer (mobile) + sidebar (web)
  // ---------------------------------------------------------------
  for (final dark in [false, true]) {
    for (final size in [
      const Size(320, 568),
      const Size(390, 700),
      const Size(360, 420),
    ]) {
      testWidgets('drawer long name/email at $size dark=$dark', (tester) async {
        await _pump(
          tester,
          size,
          Scaffold(
            drawer: AccountDrawer(
              roleLabel: 'Administrator',
              navItems: _longNavItems,
            ),
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
          dark: dark,
        );
        await tester.tap(find.text('Open'));
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull, reason: 'drawer at $size');
        expect(find.text(_longName), findsOneWidget);
      });
    }

    for (final size in [
      const Size(1024, 700),
      const Size(1200, 600),
      const Size(1024, 460),
    ]) {
      testWidgets('web sidebar long labels at $size dark=$dark', (
        tester,
      ) async {
        await _pump(
          tester,
          size,
          Scaffold(
            body: Row(
              children: [
                WebSidebar(roleLabel: 'Administrator', navItems: _longNavItems),
                const Expanded(child: Center(child: Text('Content'))),
              ],
            ),
          ),
          dark: dark,
        );
        expect(find.text(_longName), findsOneWidget);
      });
    }
  }

  // ---------------------------------------------------------------
  // Login + splash
  // ---------------------------------------------------------------
  for (final dark in [false, true]) {
    for (final size in [
      const Size(320, 568),
      const Size(360, 640),
      const Size(390, 700),
      const Size(1200, 800),
      const Size(1024, 560),
      const Size(1200, 480),
    ]) {
      testWidgets('login at $size dark=$dark', (tester) async {
        await _pump(tester, size, const LoginView(), dark: dark);
        expect(find.text('Welcome Back!'), findsOneWidget);
      });
    }

    testWidgets('login at 320x568 with 1.3 text scale dark=$dark', (
      tester,
    ) async {
      await _pump(
        tester,
        const Size(320, 568),
        const LoginView(),
        dark: dark,
        textScale: 1.3,
      );
    });

    for (final size in [const Size(320, 568), const Size(320, 420)]) {
      testWidgets('splash at $size dark=$dark', (tester) async {
        await _pump(tester, size, const SplashView(), dark: dark);
        expect(find.text('PHINTECH'), findsOneWidget);
        // Let the 3s splash timer fire (fake auth restores the
        // session, so no navigation happens).
        await tester.pump(const Duration(seconds: 4));
        expect(tester.takeException(), isNull);
      });
    }
  }

  // ---------------------------------------------------------------
  // Teaching-form dialogs with long class / subject / teacher names
  // ---------------------------------------------------------------
  const longClasses = [
    ClassInfo(id: 'c1', name: _longClass),
    ClassInfo(id: 'c2', name: 'Grade 9 - Computer Science Section B'),
  ];
  const longTeachers = [
    TeacherInfo(id: 't1', name: _longName),
    TeacherInfo(id: 't2', name: 'Fatima Zahra Binte Muhammad Siddique'),
  ];

  Future<void> openDialog(
    WidgetTester tester,
    Size size,
    bool dark,
    Future<void> Function(BuildContext) show,
  ) async {
    await _pump(
      tester,
      size,
      Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: ElevatedButton(
              onPressed: () => show(context),
              child: const Text('Open dialog'),
            ),
          ),
        ),
      ),
      dark: dark,
    );
    await tester.tap(find.text('Open dialog'));
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      tester.takeException(),
      isNull,
      reason: 'dialog overflow at $size dark=$dark',
    );
  }

  for (final dark in [false, true]) {
    for (final size in [
      const Size(320, 568),
      const Size(390, 640),
      const Size(360, 460),
      const Size(1200, 800),
    ]) {
      testWidgets('timetable dialog long names at $size dark=$dark', (
        tester,
      ) async {
        await openDialog(tester, size, dark, (context) async {
          await showTimetableEntryDialog(
            context,
            classes: longClasses,
            teachers: longTeachers,
            initial: const TimetableEntry(
              id: 'e1',
              classId: 'c1',
              className: _longClass,
              dayOfWeek: 3,
              periodNo: 12,
              startTime: '08:00',
              endTime: '08:45',
              subject: _longSubject,
              room: 'Science Laboratory Block B, Room 204',
              teacherId: 't1',
              teacherName: _longName,
            ),
          );
        });
        expect(find.text('Edit Period'), findsOneWidget);
      });

      testWidgets('exam dialog long names at $size dark=$dark', (tester) async {
        await openDialog(tester, size, dark, (context) async {
          await showExamDialog(
            context,
            classes: longClasses,
            initial: ExamItem(
              id: 'x1',
              classId: 'c1',
              className: _longClass,
              subject: _longSubject,
              examDate: DateTime(2026, 12, 31),
              startTime: '09:00',
              endTime: '11:00',
              room: 'Main Examination Hall, Block C',
            ),
          );
        });
        expect(find.text('Edit Exam'), findsOneWidget);
      });

      testWidgets('event dialog long names at $size dark=$dark', (
        tester,
      ) async {
        await openDialog(tester, size, dark, (context) async {
          await showEventDialog(
            context,
            classes: longClasses,
            initial: SchoolEvent(
              id: 'v1',
              title:
                  'Annual Parent Teacher Meeting and Result '
                  'Announcement Ceremony for All Classes',
              date: DateTime(2026, 12, 31),
              startTime: '10:00',
              endTime: '12:00',
              location: 'Main School Auditorium and Assembly Hall, Block A',
              type: 'Meeting',
              classId: 'c1',
              className: _longClass,
            ),
          );
        });
        expect(find.text('Edit Event'), findsOneWidget);
      });

      testWidgets('confirm dialog long message at $size dark=$dark', (
        tester,
      ) async {
        await openDialog(tester, size, dark, (context) async {
          await showTeachingConfirmDialog(
            context,
            title: 'Delete this timetable period permanently?',
            message:
                '$_longSubject • $_longClass on Wednesday (Period 12) '
                'will be removed from the timetable for the whole '
                'school year. This cannot be undone.',
            confirmLabel: 'Delete Permanently',
          );
        });
      });
    }
  }

  // ---------------------------------------------------------------
  // The three dashboards (short phones are the risky heights)
  // ---------------------------------------------------------------
  final dashboards = <String, Widget Function()>{
    'admin': () => const AdminDashboard(),
    'teacher': () => const TeacherDashboard(),
    'student': () => const StdDashboardScreen(),
  };
  for (final entry in dashboards.entries) {
    for (final size in [
      const Size(320, 568),
      const Size(360, 640),
      const Size(390, 760),
      const Size(1024, 640),
      const Size(1200, 800),
    ]) {
      testWidgets('${entry.key} dashboard at $size', (tester) async {
        await _pump(tester, size, entry.value(), reason: entry.key);
        expect(find.text('Quick Access'), findsOneWidget);
      });
    }
    for (final size in [const Size(320, 568), const Size(1200, 800)]) {
      testWidgets('${entry.key} dashboard dark at $size', (tester) async {
        await _pump(tester, size, entry.value(), dark: true, reason: entry.key);
        expect(find.text('Quick Access'), findsOneWidget);
      });
    }
    // Short landscape phone (mobile layout, very little height)
    // and short web window.
    for (final size in [
      const Size(800, 360),
      const Size(800, 320),
      const Size(320, 480),
      const Size(1024, 480),
    ]) {
      testWidgets('${entry.key} dashboard short at $size', (tester) async {
        await _pump(tester, size, entry.value(), reason: entry.key);
        expect(find.text('Quick Access'), findsOneWidget);
      });
    }
  }

  // ---------------------------------------------------------------
  // Extra edge cases
  // ---------------------------------------------------------------
  for (final dark in [false, true]) {
    // Hadith stat pills appear from 600px up, where the card is
    // still narrow: long pills must wrap/ellipsize, not overflow.
    for (final width in [600.0, 768.0]) {
      testWidgets('extra hadith stats at $width dark=$dark', (tester) async {
        await _pump(
          tester,
          Size(width, 700),
          _scrollPage([
            SizedBox(
              height: 268,
              child: HadithBannerCard(
                hadith: _longestHadith,
                stats: const [
                  BannerStat(
                    Icons.people_rounded,
                    '1,234 Teachers and Staff Members',
                  ),
                  BannerStat(Icons.school_rounded, _longClass),
                  BannerStat(
                    Icons.calendar_month_rounded,
                    'Wednesday, 31 December 2026',
                  ),
                ],
              ),
            ),
          ]),
          dark: dark,
        );
      });
    }

    testWidgets('extra pills and trailing at 320 dark=$dark', (tester) async {
      await _pump(
        tester,
        const Size(320, 900),
        _scrollPage([
          const Align(
            alignment: Alignment.centerLeft,
            child: SubjectPill(subject: _longSubject),
          ),
          const Align(
            alignment: Alignment.centerLeft,
            child: StatusPill(status: 'Leave (Approved by Administration)'),
          ),
          const TimelineTile(
            time: '08:00 AM',
            periodLabel: 'P1',
            subject: _longSubject,
            meta: _longClass,
            trailing: Text('Room 204, Science Block B, Second Floor'),
          ),
          const PercentRing(
            percent: 100,
            size: 116,
            caption: 'Attendance percentage this term',
          ),
          GlassSummaryBand(
            title: 'Fees',
            subtitle: 'Collection overview',
            icon: Icons.payments_rounded,
            gradientColors: [AppColors.fees, AppColors.primary],
            stats: const [
              GlassStat(
                icon: Icons.payments_rounded,
                label: 'Collected',
                value: 98765432,
              ),
            ],
          ),
        ]),
        dark: dark,
      );
    });

    testWidgets('extra drawer 1.3 text scale dark=$dark', (tester) async {
      await _pump(
        tester,
        const Size(320, 568),
        Scaffold(
          drawer: AccountDrawer(
            roleLabel: 'Administrator',
            navItems: _longNavItems,
          ),
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
        dark: dark,
        textScale: 1.3,
      );
      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull);
    });

    testWidgets('extra sidebar 1.3 text scale dark=$dark', (tester) async {
      await _pump(
        tester,
        const Size(1024, 640),
        Scaffold(
          body: Row(
            children: [
              WebSidebar(roleLabel: 'Administrator', navItems: _longNavItems),
              const Expanded(child: Center(child: Text('Content'))),
            ],
          ),
        ),
        dark: dark,
        textScale: 1.3,
      );
    });

    testWidgets('extra timetable dialog 1.3 text scale dark=$dark', (
      tester,
    ) async {
      AppColors.dark = dark;
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        GetMaterialApp(
          theme: ThemeData(
            brightness: dark ? Brightness.dark : Brightness.light,
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: ElevatedButton(
                  onPressed: () => showTimetableEntryDialog(
                    context,
                    classes: longClasses,
                    teachers: longTeachers,
                  ),
                  child: const Text('Open dialog'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Open dialog'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(tester.takeException(), isNull);
      expect(find.text('Add Period'), findsWidgets);
    });
  }
}
