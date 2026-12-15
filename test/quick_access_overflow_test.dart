// Quick Access card overflow regression: on Fahad's phone the
// Teacher dashboard cards showed "bottom overflowed by 6.1
// pixels" — the card's fixed minimum icon/font sizes were taller
// than the grid row. The shared CustomDashboardCard (Admin,
// Teacher and Student dashboards) now scales its content down to
// fit. These tests pump the card at short row heights and all
// three dashboards at phone/web sizes with larger text scaling.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/controllers/admin_controller.dart';
import 'package:phintech/admin_app/views/admin_dashboard/admin_dashboard.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/students_app/Controllers/std_dashboard_controller.dart.dart';
import 'package:phintech/students_app/views/student_dashboard/std_dashboard_screen.dart';
import 'package:phintech/teachers_app/controllers/classes_controller/classes_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/utils/CustomWidgets/custom_dashboard_card.dart';
import 'package:phintech/teachers_app/views/TeacherDashboard/TeacherDashboard.dart';

class _FakeAuth extends AuthController {
  @override
  String get userName => 'Muhammad Abdullah Bin Abdul Rahman Al Hashmi';
  @override
  String get userEmail => 'muhammad.abdullah@phintech-school.edu.pk';
}

class _FakeAdmin extends AdminController {
  @override
  // ignore: must_call_super
  void onInit() {}
}

class _FakeStd extends StdDashboardController {
  @override
  // ignore: must_call_super
  void onInit() {
    studentName.value = 'Muhammad Abdullah Bin Abdul Rahman';
    studentClass.value = 'Class 10';
    rollNumber.value = '12';
  }
}

class _FakeClasses extends ClassesController {
  @override
  // ignore: must_call_super
  void onInit() {
    classes.assignAll(List.generate(12, (i) => 'Class ${i + 1}'));
  }
}

Future<void> _pump(
  WidgetTester tester,
  Size size,
  Widget home, {
  double textScale = 1.0,
  String reason = '',
}) async {
  AppColors.dark = false;
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GetMaterialApp(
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
        'overflow at $size scale=$textScale $reason\n'
        '${exception is FlutterError ? exception.diagnostics.map((d) => d.toStringDeep()).join('\n') : exception}',
  );
}

Widget _card({bool wide = false}) => CustomDashboardCard(
  title: 'Attendance',
  subtitle: 'Mark daily attendance',
  icon: Icons.fact_check_rounded,
  color: AppColors.attendance,
  wide: wide,
  onTap: () {},
);

void main() {
  setUp(() {
    Get.put<AuthController>(_FakeAuth());
    Get.put<AdminController>(_FakeAdmin());
    Get.put<StdDashboardController>(_FakeStd());
    Get.put<ClassesController>(_FakeClasses());
  });
  tearDown(Get.reset);

  // The exact failure: short grid rows (his phone's rows are
  // ~65-75px) with minimum icon/font sizes and larger text.
  for (final height in [48.0, 56.0, 64.0, 68.0, 72.0, 80.0, 96.0, 140.0]) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('quick access card ${height}px scale $scale', (
        tester,
      ) async {
        await _pump(
          tester,
          const Size(360, 800),
          Scaffold(
            body: Row(
              children: [
                Expanded(child: SizedBox(height: height, child: _card())),
                const SizedBox(width: 12),
                Expanded(child: SizedBox(height: height, child: _card())),
              ],
            ),
          ),
          textScale: scale,
          reason: 'card row',
        );
      });
      testWidgets('wide quick access card ${height}px scale $scale', (
        tester,
      ) async {
        await _pump(
          tester,
          const Size(360, 800),
          Scaffold(
            body: SizedBox(height: height, child: _card(wide: true)),
          ),
          textScale: scale,
          reason: 'wide card',
        );
      });
    }
  }

  final dashboards = <String, Widget Function()>{
    'admin': () => const AdminDashboard(),
    'teacher': () => const TeacherDashboard(),
    'student': () => const StdDashboardScreen(),
  };
  // 360x800 = Fahad's 720x1600 phone at 2x logical density.
  for (final entry in dashboards.entries) {
    for (final size in [
      const Size(320, 568),
      const Size(360, 640),
      const Size(360, 800),
      const Size(390, 844),
      const Size(1024, 768),
      const Size(1440, 900),
    ]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets(
          '${entry.key} dashboard quick access at $size scale $scale',
          (tester) async {
            await _pump(
              tester,
              size,
              entry.value(),
              textScale: scale,
              reason: entry.key,
            );
            expect(find.text('Quick Access'), findsOneWidget);
          },
        );
      }
    }
  }
}
