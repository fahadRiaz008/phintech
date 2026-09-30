import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TimetableController extends GetxController {
  final selectedDay = DateTime.now().weekday.obs;

  final Map<int, List<Map<String, String>>> timetable = {
    1: [
      {
        'period': '1',
        'time': '08:00 - 08:40',
        'subject': 'Mathematics',
        'class': 'Class 5',
        'room': 'Room 05',
      },
      {
        'period': '2',
        'time': '08:40 - 09:20',
        'subject': 'Science',
        'class': 'Class 7',
        'room': 'Room 07',
      },
      {
        'period': '3',
        'time': '09:20 - 10:00',
        'subject': 'English',
        'class': 'Class 3',
        'room': 'Room 03',
      },
      {
        'period': '4',
        'time': '10:20 - 11:00',
        'subject': 'Computer',
        'class': 'Class 6',
        'room': 'Lab 01',
      },
      {
        'period': '5',
        'time': '11:00 - 11:40',
        'subject': 'Urdu',
        'class': 'Class 4',
        'room': 'Room 04',
      },
    ],
    2: [
      {
        'period': '1',
        'time': '08:00 - 08:40',
        'subject': 'English',
        'class': 'Class 3',
        'room': 'Room 03',
      },
      {
        'period': '2',
        'time': '08:40 - 09:20',
        'subject': 'Mathematics',
        'class': 'Class 5',
        'room': 'Room 05',
      },
      {
        'period': '3',
        'time': '09:20 - 10:00',
        'subject': 'Science',
        'class': 'Class 7',
        'room': 'Room 07',
      },
      {
        'period': '4',
        'time': '10:20 - 11:00',
        'subject': 'Islamiyat',
        'class': 'Class 4',
        'room': 'Room 04',
      },
      {
        'period': '5',
        'time': '11:00 - 11:40',
        'subject': 'Computer',
        'class': 'Class 6',
        'room': 'Lab 01',
      },
    ],
    3: [
      {
        'period': '1',
        'time': '08:00 - 08:40',
        'subject': 'Science',
        'class': 'Class 7',
        'room': 'Room 07',
      },
      {
        'period': '2',
        'time': '08:40 - 09:20',
        'subject': 'English',
        'class': 'Class 3',
        'room': 'Room 03',
      },
      {
        'period': '3',
        'time': '09:20 - 10:00',
        'subject': 'Mathematics',
        'class': 'Class 5',
        'room': 'Room 05',
      },
      {
        'period': '4',
        'time': '10:20 - 11:00',
        'subject': 'Urdu',
        'class': 'Class 4',
        'room': 'Room 04',
      },
      {
        'period': '5',
        'time': '11:00 - 11:40',
        'subject': 'Computer',
        'class': 'Class 6',
        'room': 'Lab 01',
      },
    ],
    4: [
      {
        'period': '1',
        'time': '08:00 - 08:40',
        'subject': 'Mathematics',
        'class': 'Class 5',
        'room': 'Room 05',
      },
      {
        'period': '2',
        'time': '08:40 - 09:20',
        'subject': 'Urdu',
        'class': 'Class 4',
        'room': 'Room 04',
      },
      {
        'period': '3',
        'time': '09:20 - 10:00',
        'subject': 'Science',
        'class': 'Class 7',
        'room': 'Room 07',
      },
      {
        'period': '4',
        'time': '10:20 - 11:00',
        'subject': 'English',
        'class': 'Class 3',
        'room': 'Room 03',
      },
      {
        'period': '5',
        'time': '11:00 - 11:40',
        'subject': 'Islamiyat',
        'class': 'Class 6',
        'room': 'Room 06',
      },
    ],
    5: [
      {
        'period': '1',
        'time': '08:00 - 08:40',
        'subject': 'English',
        'class': 'Class 3',
        'room': 'Room 03',
      },
      {
        'period': '2',
        'time': '08:40 - 09:20',
        'subject': 'Mathematics',
        'class': 'Class 5',
        'room': 'Room 05',
      },
      {
        'period': '3',
        'time': '09:20 - 10:00',
        'subject': 'Computer',
        'class': 'Class 6',
        'room': 'Lab 01',
      },
      {
        'period': '4',
        'time': '10:20 - 11:00',
        'subject': 'Science',
        'class': 'Class 7',
        'room': 'Room 07',
      },
      {
        'period': '5',
        'time': '11:00 - 11:40',
        'subject': 'Urdu',
        'class': 'Class 4',
        'room': 'Room 04',
      },
    ],
  };

  void selectDay(int day) {
    selectedDay.value = day;
  }

  List<Map<String, String>> getScheduleForDay(int day) {
    return timetable[day] ?? [];
  }

  String dayName(int day) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    return days[day - 1];
  }

  bool isToday(int day) {
    return DateTime.now().weekday == day;
  }
}
