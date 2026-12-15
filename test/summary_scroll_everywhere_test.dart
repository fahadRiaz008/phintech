// Mobile (<1024): header + summary fixed, list scrolls.
// Web (>=1024): header fixed, summary scrolls with the list.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/views/reports/reports_screen.dart';
import 'package:phintech/teachers_app/controllers/classes_controller/classes_controller.dart';
import 'package:phintech/teachers_app/views/Classes/classes_screen.dart';
import 'package:phintech/teachers_app/controllers/class_students_controller/class_students_controller.dart';
import 'package:phintech/teachers_app/views/students_screen/class_students_screen.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeClassesController extends ClassesController {
  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> refresh() async {}
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/shared_preferences'),
      (call) async => <String, dynamic>{},
    );
    await Supabase.initialize(
      url: 'https://example.supabase.co',
      publishableKey: 'test-anon-key',
    );
  });

  Future<void> pump(WidgetTester tester, Widget screen,
      {Size size = const Size(360, 640)}) async {
    Get.testMode = true;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    await tester.pumpWidget(GetMaterialApp(home: screen));
    await tester.pump(const Duration(milliseconds: 700));
  }

  Future<void> expectSummaryScrolls(WidgetTester tester,
      {Finder? headerFinder, bool bandFixed = false}) async {
    final band = find.byType(GlassSummaryBand);
    final header = headerFinder ?? find.byType(ModernInnerHeader);
    expect(band, findsOneWidget);
    expect(header, findsOneWidget);
    final bandTopBefore = tester.getTopLeft(band).dy;
    final headerTopBefore = tester.getTopLeft(header).dy;

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -420),
    );
    await tester.pump(const Duration(milliseconds: 700));

    if (bandFixed) {
      expect(tester.getTopLeft(band).dy, bandTopBefore);
    } else {
      expect(tester.getTopLeft(band).dy, lessThan(bandTopBefore - 40));
    }
    expect(tester.getTopLeft(header).dy, headerTopBefore);
    expect(tester.takeException(), isNull);
  }

  testWidgets('reports (mobile): summary fixed, header fixed', (tester) async {
    await pump(tester, const ReportsScreen());
    await expectSummaryScrolls(tester, bandFixed: true);
  });

  testWidgets('teacher classes (mobile): summary fixed, header fixed',
      (tester) async {
    final c = _FakeClassesController();
    c.classes.assignAll([
      for (var i = 1; i <= 12; i++) 'Class $i',
    ]);
    c.isLoading.value = false;
    Get.put<ClassesController>(c);
    await pump(tester, ClassesScreen());
    await expectSummaryScrolls(tester,
        headerFinder: find.text('Manage your classes'), bandFixed: true);
  });

  // Fahad's screenshot screen, at web width: the big teal
  // Attendance summary card must scroll up with the page while
  // the white header stays fixed.
  testWidgets('teacher class students (web): summary scrolls, header fixed',
      (tester) async {
    await pump(tester, ClassStudentsScreen(className: 'Class 6'),
        size: const Size(1280, 800));
    final c = Get.find<ClassStudentsController>();
    c.students.assignAll([
      for (var i = 1; i <= 11; i++)
        {
          'id': 's$i',
          'name': 'Student Number $i',
          'roll': '$i',
          'avatarUrl': '',
          'classId': 'c6',
          'className': 'Class 6',
        },
    ]);
    c.attendance.assignAll({
      for (var i = 1; i <= 11; i++) 's$i': i == 1 ? 'Absent' : 'Present',
    });
    c.isLoading.value = false;
    c.loadError.value = '';
    await tester.pump(const Duration(milliseconds: 700));
    await expectSummaryScrolls(tester, headerFinder: find.text('Students').first);
  });
}
