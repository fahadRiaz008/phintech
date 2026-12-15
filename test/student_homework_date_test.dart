// Student homework by date (today only, previous days = history,
// no due dates) + Admin student list scrolls below the fixed
// header exactly like the teacher list.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:phintech/admin_app/controllers/admin_controller.dart';
import 'package:phintech/admin_app/views/students/manage_students_screen.dart';
import 'package:phintech/students_app/Controllers/std_homework_controller.dart';
import 'package:phintech/widgets/teaching_data.dart';

class _FakeAdminController extends AdminController {
  @override
  // ignore: must_call_super
  void onInit() {}

  @override
  Future<void> refreshLists() async {}
}

void main() {
  group('homework given date', () {
    test('created_at maps to givenRaw/givenDate', () {
      final item = HomeworkItem.fromRow({
        'id': 'h1',
        'subject': 'Mathematics',
        'title': 'Chapter 4',
        'created_at': '2026-12-14T10:30:00',
        'classes': {'name': 'Class 5'},
      });
      final map = item.toDisplayMap();
      expect(map['givenRaw'], '2026-12-14');
      expect(map['givenDate'], '14 Dec 2026');
    });

    test('homeworkGivenOn returns only that day, empty when none', () {
      final list = <Map<String, dynamic>>[
        {'title': 'Today task', 'givenRaw': '2026-12-15'},
        {'title': 'Yesterday task', 'givenRaw': '2026-12-14'},
        {'title': 'No date task', 'givenRaw': ''},
      ];
      expect(
        homeworkGivenOn(list, DateTime(2026, 12, 15)).single['title'],
        'Today task',
      );
      expect(
        homeworkGivenOn(list, DateTime(2026, 12, 14)).single['title'],
        'Yesterday task',
      );
      expect(homeworkGivenOn(list, DateTime(2026, 12, 13)), isEmpty);
    });

    test('controller starts today, steps back, never past today', () {
      final c = StdHomeworkController();
      expect(c.isToday, isTrue);
      c.nextDay();
      expect(c.isToday, isTrue);
      c.previousDay();
      expect(c.isToday, isFalse);
      c.nextDay();
      expect(c.isToday, isTrue);
      c.selectDate(DateTime.now().add(const Duration(days: 5)));
      expect(c.isToday, isTrue);
    });
  });

  testWidgets('student list mobile: header+summary fixed, search/list scroll', (
    tester,
  ) async {
    addTearDown(Get.reset);
    final controller = _FakeAdminController();
    controller.classes.assignAll(['Class 5']);
    controller.students.assignAll([
      for (var i = 1; i <= 30; i++)
        {
          'name': 'Student Number $i',
          'email': 'student$i@example.com',
          'className': 'Class 5',
          'roll': '$i',
          'admissionNo': 'ADM-$i',
          'fatherName': 'Father $i',
          'guardianPhone': '0300$i',
          'avatarUrl': '',
        },
    ]);
    Get.put<AdminController>(controller);
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GetMaterialApp(home: ManageStudentsScreen()));
    await tester.pump(const Duration(milliseconds: 600));

    final headerBefore = tester.getTopLeft(find.text('Students & Admissions'));
    final searchBefore = tester.getTopLeft(find.byType(TextField).first);
    await tester.drag(
      find.text('Student Number 1').first,
      const Offset(0, -400),
    );
    await tester.pump(const Duration(milliseconds: 600));

    // Header stays put; the search field scrolls up with the list.
    expect(tester.getTopLeft(find.text('Students & Admissions')), headerBefore);
    expect(
      tester.getTopLeft(find.byType(TextField).first).dy,
      lessThan(searchBefore.dy),
    );
    expect(tester.takeException(), isNull);
  });
}
