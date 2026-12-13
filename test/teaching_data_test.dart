import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/widgets/teaching_data.dart';

void main() {
  group('time helpers', () {
    test('prettyTime formats Postgres times', () {
      expect(prettyTime('08:00:00'), '08:00 AM');
      expect(prettyTime('13:30'), '01:30 PM');
      expect(prettyTime(''), '');
      expect(prettyTime(null), '');
    });

    test('dbTime converts back for Postgres', () {
      expect(dbTime('08:00 AM'), '08:00');
      expect(dbTime('01:30 PM'), '13:30');
      expect(dbTime('9:05'), '09:05');
      expect(dbTime(''), isNull);
      expect(dbTime('nonsense'), isNull);
    });

    test('timeRange handles all-day and partial times', () {
      expect(timeRange('', ''), 'All Day');
      expect(timeRange('09:00', ''), '09:00 AM');
      expect(timeRange('09:00', '10:00'), '09:00 AM - 10:00 AM');
    });
  });

  group('row mapping', () {
    test('homework row maps to display map', () {
      final item = HomeworkItem.fromRow({
        'id': 'h1',
        'class_id': 'c5',
        'subject': 'Mathematics',
        'title': 'Chapter 4 exercises',
        'description': 'Q1 to Q10',
        'due_date': '2026-12-15',
        'classes': {'name': 'Class 5'},
      });
      final map = item.toDisplayMap();
      expect(map['id'], 'h1');
      expect(map['className'], 'Class 5');
      expect(map['dueDate'], '15 Dec 2026');
      expect(map['dueRaw'], '2026-12-15');
    });

    test('homework without due date stays blank, not dummy', () {
      final item = HomeworkItem.fromRow({
        'id': 'h2',
        'subject': 'English',
        'title': 'Reading',
        'due_date': null,
        'classes': null,
      });
      expect(item.dueDate, isNull);
      expect(item.toDisplayMap()['dueDate'], '');
      expect(item.className, '');
    });

    test('timetable row maps times and class', () {
      final entry = TimetableEntry.fromRow({
        'id': 't1',
        'class_id': 'c5',
        'day_of_week': 1,
        'period_no': 2,
        'start_time': '08:45:00',
        'end_time': '09:30:00',
        'subject': 'Science',
        'room': 'Lab 1',
        'classes': {'name': 'Class 5'},
      });
      final map = entry.toDisplayMap();
      expect(map['period'], '2');
      expect(map['time'], '08:45 AM - 09:30 AM');
      expect(map['class'], 'Class 5');
      expect(map['startTime'], '08:45');
    });

    test('exam row maps date, day and type', () {
      final exam = ExamItem.fromRow({
        'id': 'e1',
        'class_id': 'c5',
        'subject': 'English',
        'exam_date': '2026-12-21',
        'start_time': '09:00:00',
        'end_time': '12:00:00',
        'room': 'Hall A',
        'exam_type': 'Written',
        'classes': {'name': 'Class 5'},
      });
      final map = exam.toDisplayMap();
      expect(map['date'], '21 Dec 2026');
      expect(map['day'], 'Monday');
      expect(map['type'], 'Written');
      expect(map['dateRaw'], '2026-12-21');
    });

    test('event row keeps whole-school class null', () {
      final event = SchoolEvent.fromRow({
        'id': 'ev1',
        'title': 'Sports Day',
        'event_date': '2026-12-25',
        'start_time': null,
        'end_time': null,
        'location': 'Ground',
        'event_type': 'Other',
        'class_id': null,
        'created_by': 'admin1',
        'classes': null,
      });
      expect(event.classId, isNull);
      expect(event.toDisplayMap()['time'], 'All Day');
      expect(event.toDisplayMap()['kind'], 'event');
    });

    test('exam becomes a read-only calendar item', () {
      final exam = ExamItem(
        id: 'e9',
        classId: 'c5',
        className: 'Class 5',
        subject: 'Urdu',
        examDate: DateTime(2026, 12, 22),
        startTime: '09:00',
        endTime: '11:00',
        room: 'Room 3',
      );
      final item = SchoolEvent.fromExam(exam);
      expect(item.isExam, isTrue);
      expect(item.title, 'Urdu Exam');
      expect(item.type, 'Exam');
      expect(item.toDisplayMap()['kind'], 'exam');
    });
  });

  group('grouping', () {
    test('timetable groups by day sorted by period', () {
      final grouped = groupTimetableByDay(const [
        TimetableEntry(
          dayOfWeek: 1,
          periodNo: 3,
          startTime: '10:00',
          endTime: '10:45',
          subject: 'Urdu',
        ),
        TimetableEntry(
          dayOfWeek: 1,
          periodNo: 1,
          startTime: '08:00',
          endTime: '08:45',
          subject: 'English',
        ),
        TimetableEntry(
          dayOfWeek: 2,
          periodNo: 1,
          startTime: '08:00',
          endTime: '08:45',
          subject: 'Science',
        ),
      ]);
      expect(grouped[1]!.map((e) => e.periodNo), [1, 3]);
      expect(grouped[2]!.single.subject, 'Science');
      expect(grouped[3], isNull);
    });

    test('events group by date, all-day first', () {
      final grouped = groupEventsByDate([
        SchoolEvent(
          title: 'Assembly',
          date: DateTime(2026, 12, 14),
          startTime: '08:00',
        ),
        SchoolEvent(title: 'Holiday', date: DateTime(2026, 12, 14)),
        SchoolEvent(title: 'Trip', date: DateTime(2026, 12, 15)),
      ]);
      expect(
        grouped['2026-12-14']!.map((e) => e.title),
        ['Holiday', 'Assembly'],
      );
      expect(grouped['2026-12-15']!.single.title, 'Trip');
    });
  });
}
