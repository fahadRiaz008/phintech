import 'package:get/get.dart';

class DateSheetController extends GetxController {
  final selectedClass = 'All Classes'.obs;

  final List<String> classes = [
    'All Classes',
    'Class 1',
    'Class 2',
    'Class 3',
    'Class 4',
    'Class 5',
    'Class 6',
    'Class 7',
    'Class 8',
    'Class 9',
    'Class 10',
  ];

  final List<Map<String, String>> dateSheet = [
    {
      'date': '05 Oct 2026',
      'day': 'Monday',
      'subject': 'Mathematics',
      'class': 'Class 5',
      'time': '09:00 AM - 11:00 AM',
      'room': 'Room 05',
      'type': 'Written',
    },
    {
      'date': '06 Oct 2026',
      'day': 'Tuesday',
      'subject': 'English',
      'class': 'Class 3',
      'time': '09:00 AM - 11:00 AM',
      'room': 'Room 03',
      'type': 'Written',
    },
    {
      'date': '07 Oct 2026',
      'day': 'Wednesday',
      'subject': 'Science',
      'class': 'Class 7',
      'time': '09:00 AM - 11:00 AM',
      'room': 'Room 07',
      'type': 'Written',
    },
    {
      'date': '08 Oct 2026',
      'day': 'Thursday',
      'subject': 'Computer',
      'class': 'Class 6',
      'time': '10:00 AM - 12:00 PM',
      'room': 'Computer Lab',
      'type': 'Practical',
    },
    {
      'date': '09 Oct 2026',
      'day': 'Friday',
      'subject': 'Urdu',
      'class': 'Class 4',
      'time': '09:00 AM - 11:00 AM',
      'room': 'Room 04',
      'type': 'Written',
    },
  ];

  List<Map<String, String>> get filteredDateSheet {
    if (selectedClass.value == 'All Classes') {
      return dateSheet;
    }

    return dateSheet
        .where((item) => item['class'] == selectedClass.value)
        .toList();
  }

  void changeClass(String value) {
    selectedClass.value = value;
  }
}
