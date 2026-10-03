import 'package:get/get.dart';

class StdHomeworkController extends GetxController {
  final homeworkList = <Map<String, dynamic>>[
    {
      'className': 'Class 5',
      'subject': 'Mathematics',
      'title': 'Exercise 4.2 Questions',
      'description': 'Solve questions 1 to 10 from exercise 4.2.',
      'dueDate': '05 Oct 2026',
    },
    {
      'className': 'Class 5',
      'subject': 'English',
      'title': 'Essay Writing',
      'description': 'Write an essay on My Favourite Teacher.',
      'dueDate': '06 Oct 2026',
    },
    {
      'className': 'Class 5',
      'subject': 'Science',
      'title': 'Chapter 3 Reading',
      'description': 'Read chapter 3 and prepare question answers.',
      'dueDate': '07 Oct 2026',
    },
    {
      'className': 'Class 4',
      'subject': 'Urdu',
      'title': 'Urdu Lesson',
      'description': 'Read the lesson and write difficult words.',
      'dueDate': '08 Oct 2026',
    },
  ].obs;

  List<Map<String, dynamic>> getHomeworkForClass(String className) {
    return homeworkList.where((hw) => hw['className'] == className).toList();
  }
}