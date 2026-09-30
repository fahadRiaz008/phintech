import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CalendarController extends GetxController {
  final selectedDate = DateTime.now().obs;
  final displayedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  ).obs;

  final Map<String, List<Map<String, String>>> events = {
    '2026-09-30': [
      {
        'title': 'Parent Teacher Meeting',
        'time': '10:00 AM - 01:00 PM',
        'location': 'School Hall',
        'type': 'Meeting',
      },
    ],
    '2026-10-01': [
      {
        'title': 'Staff Meeting',
        'time': '02:00 PM - 03:00 PM',
        'location': 'Staff Room',
        'type': 'Meeting',
      },
    ],
    '2026-10-05': [
      {
        'title': 'School Holiday',
        'time': 'All Day',
        'location': 'School',
        'type': 'Holiday',
      },
    ],
    '2026-10-08': [
      {
        'title': 'Monthly Test',
        'time': '09:00 AM - 11:00 AM',
        'location': 'Classrooms',
        'type': 'Exam',
      },
    ],
  };

  void selectDate(DateTime date) {
    selectedDate.value = date;
  }

  void previousMonth() {
    final current = displayedMonth.value;

    displayedMonth.value = DateTime(current.year, current.month - 1);
  }

  void nextMonth() {
    final current = displayedMonth.value;

    displayedMonth.value = DateTime(current.year, current.month + 1);
  }

  String dateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  List<Map<String, String>> getEventsForDate(DateTime date) {
    return events[dateKey(date)] ?? [];
  }

  bool hasEvent(DateTime date) {
    return events.containsKey(dateKey(date));
  }

  void goToToday() {
    final today = DateTime.now();

    displayedMonth.value = DateTime(today.year, today.month);

    selectedDate.value = today;
  }
}
