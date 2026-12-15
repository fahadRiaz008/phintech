// Fahad's report: summary card "moveable ni" on Classes /
// Homework even though it sits inside the scroll view. Root
// cause: with few classes/items the content fits the screen,
// so the scroll view had no extent and the card could not move.
// These tests use FEW items on a tall web screen (the exact
// failing condition) and assert the summary band still moves
// up on drag while the header stays fixed.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/students_app/Controllers/std_homework_controller.dart';
import 'package:phintech/students_app/views/std_homework_screen.dart';
import 'package:phintech/teachers_app/controllers/classes_controller/classes_controller.dart';
import 'package:phintech/teachers_app/controllers/homework_controller/homework_controller.dart';
import 'package:phintech/teachers_app/views/Classes/classes_screen.dart';
import 'package:phintech/teachers_app/views/Homework/homework_classes.dart';
import 'package:phintech/teachers_app/views/Homework/homework_list.dart';
import 'package:phintech/teachers_app/controllers/callender_controller/calendar_controller.dart';
import 'package:phintech/teachers_app/views/Calender/calendar_screen.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeClassesController extends ClassesController {
  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> refresh() async {}
}

class _FakeHomeworkController extends HomeworkController {
  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> refresh() async {}
}

class _FakeCalendarController extends CalendarController {
  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> refresh() async {}
}

class _FakeStdHomeworkController extends StdHomeworkController {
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
      {Size size = const Size(1280, 800)}) async {
    Get.testMode = true;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(Get.reset);
    await tester.pumpWidget(GetMaterialApp(home: screen));
    await tester.pump(const Duration(milliseconds: 700));
  }

  Future<void> expectBandMoves(WidgetTester tester) async {
    final band = find.byType(GlassSummaryBand);
    expect(band, findsOneWidget);
    final before = tester.getTopLeft(band).dy;
    await tester.drag(band, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 700));
    // Band moved up — or scrolled far enough to leave the tree.
    if (band.evaluate().isNotEmpty) {
      expect(tester.getTopLeft(band).dy, lessThan(before - 40),
          reason: 'summary card must move up even when the list is short');
    }
    expect(tester.takeException(), isNull);
  }

  testWidgets('teacher classes (2 classes, web): summary moves',
      (tester) async {
    final c = _FakeClassesController();
    c.classes.assignAll(['Class 5', 'Class 6']);
    c.isLoading.value = false;
    Get.put<ClassesController>(c);
    await pump(tester, ClassesScreen());
    await expectBandMoves(tester);
  });

  // Mobile rule: summary card stays FIXED, only the list moves.
  testWidgets('teacher classes (phone): summary fixed, list moves',
      (tester) async {
    final c = _FakeClassesController();
    c.classes.assignAll([for (var i = 1; i <= 12; i++) 'Class $i']);
    c.isLoading.value = false;
    Get.put<ClassesController>(c);
    await pump(tester, ClassesScreen(), size: const Size(360, 800));
    final band = find.byType(GlassSummaryBand);
    final bandBefore = tester.getTopLeft(band).dy;
    final itemBefore = tester.getTopLeft(find.text('Class 1').first).dy;
    await tester.drag(
        find.byType(SingleChildScrollView).first, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.getTopLeft(band).dy, bandBefore,
        reason: 'mobile summary card must stay fixed');
    expect(tester.getTopLeft(find.text('Class 1').first).dy,
        lessThan(itemBefore - 80),
        reason: 'mobile list must scroll under the fixed summary');
    expect(tester.takeException(), isNull);
  });

  testWidgets('homework classes (2 classes, web): summary moves',
      (tester) async {
    final c = _FakeHomeworkController();
    c.homeworkClasses.assignAll(['Class 5', 'Class 6']);
    c.isLoading.value = false;
    Get.put<HomeworkController>(c);
    await pump(tester, HomeworkClasses());
    await expectBandMoves(tester);
  });

  testWidgets('homework list (1 item, web): summary moves', (tester) async {
    final c = _FakeHomeworkController();
    c.homeworkClasses.assignAll(['Class 6']);
    c.homeworkList.assignAll([
      {
        'id': 'h1',
        'className': 'Class 6',
        'subject': 'Mathematics',
        'title': 'Chapter 4 exercises',
        'description': 'Q1 to Q5',
        'dueDate': '20 Dec 2026',
        'dueRaw': '2026-12-20',
      },
    ]);
    c.isLoading.value = false;
    Get.put<HomeworkController>(c);
    await pump(tester, HomeworkList(className: 'Class 6'));
    await expectBandMoves(tester);
  });

  testWidgets('student homework: summary moves, no Days stat',
      (tester) async {
    final c = _FakeStdHomeworkController();
    c.hasClass.value = true;
    c.className.value = 'Class 6';
    c.isLoading.value = false;
    Get.put<StdHomeworkController>(c);
    await pump(tester, const StdHomeworkScreen());
    expect(find.text('Days'), findsNothing);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Subjects'), findsOneWidget);
    await expectBandMoves(tester);
  });

  // Fahad's exact screenshots: 1280x800 Chrome, 11 classes / 8 tasks.
  // Summary card AND section header must scroll up; header fixed.
  testWidgets('teacher classes (11 classes, 1280x800): band+section move',
      (tester) async {
    final c = _FakeClassesController();
    c.classes.assignAll([for (var i = 1; i <= 11; i++) 'Class $i']);
    c.isLoading.value = false;
    Get.put<ClassesController>(c);
    await pump(tester, ClassesScreen());
    final bandBefore = tester.getTopLeft(find.byType(GlassSummaryBand)).dy;
    final sectionBefore = tester.getTopLeft(find.text('Select a Class')).dy;
    final headerBefore = tester.getTopLeft(find.text('Classes').first).dy;
    await tester.drag(find.byType(SingleChildScrollView).first,
        const Offset(0, -350));
    await tester.pump(const Duration(milliseconds: 700));
    expect(tester.getTopLeft(find.byType(GlassSummaryBand)).dy,
        lessThan(bandBefore - 80));
    expect(tester.getTopLeft(find.text('Select a Class')).dy,
        lessThan(sectionBefore - 80));
    expect(tester.getTopLeft(find.text('Classes').first).dy, headerBefore);
    expect(tester.takeException(), isNull);
  });

  testWidgets('homework classes (11 classes, 1280x800): band moves',
      (tester) async {
    final c = _FakeHomeworkController();
    c.homeworkClasses.assignAll([for (var i = 1; i <= 11; i++) 'Class $i']);
    c.isLoading.value = false;
    Get.put<HomeworkController>(c);
    await pump(tester, HomeworkClasses());
    await expectBandMoves(tester);
  });

  testWidgets('homework list (8 tasks, 1280x800): band moves',
      (tester) async {
    final c = _FakeHomeworkController();
    c.homeworkClasses.assignAll(['Class 2']);
    c.homeworkList.assignAll([
      for (var i = 1; i <= 8; i++)
        {
          'id': 'h$i',
          'className': 'Class 2',
          'subject': 'Mathematics',
          'title': 'Task $i',
          'description': 'Demo homework seeded for testing.',
          'dueDate': '20 Dec 2026',
          'dueRaw': '2026-12-20',
        },
    ]);
    c.isLoading.value = false;
    Get.put<HomeworkController>(c);
    await pump(tester, HomeworkList(className: 'Class 2'));
    await expectBandMoves(tester);
  });

  testWidgets('teacher events & exams: calendar + events/exams only',
      (tester) async {
    final c = _FakeCalendarController();
    final today = DateTime.now();
    c.selectedDate.value = today;
    c.displayedMonth.value = DateTime(today.year, today.month);
    c.events.assignAll({
      c.dateKey(today): [
        {
          'kind': 'event',
          'title': 'Sports Day',
          'time': '09:00 AM',
          'location': 'Ground',
          'class': '',
          'type': 'Event',
        },
        {
          'kind': 'exam',
          'title': 'Mathematics Exam',
          'time': '11:00 AM',
          'location': 'Demo Hall',
          'class': 'Class 2',
          'type': 'Exam',
        },
      ],
    });
    Get.put<CalendarController>(c);
    await pump(tester, CalendarScreen());
    expect(find.byType(GlassSummaryBand), findsNothing);
    expect(find.text('Event Days'), findsNothing);
    expect(find.text('Total Items'), findsNothing);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Exams'), findsOneWidget);
    expect(find.text('Sports Day'), findsOneWidget);
    expect(find.text('Mathematics Exam'), findsOneWidget);
    expect(find.text('Add Event'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
