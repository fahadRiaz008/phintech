import 'package:get/get.dart';

class HomeworkController extends GetxController {
  final List<String> homeworkClasses = [
    'Nursery',
    'Prep',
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

  final homeworkList = <Map<String, dynamic>>[
    {
      'className': 'Class 1',
      'subject': 'Mathematics',
      'title': 'Exercise 4.2 Questions',
      'description': 'Solve questions 1 to 10 from exercise 4.2.',
      'dueDate': '30 Sep 2026',
    },
    {
      'className': 'Class 1',
      'subject': 'English',
      'title': 'Essay Writing',
      'description': 'Write an essay on My Favourite Teacher.',
      'dueDate': '01 Oct 2026',
    },
    {
      'className': 'Class 2',
      'subject': 'Science',
      'title': 'Chapter 3 Reading',
      'description': 'Read chapter 3 and prepare the given questions.',
      'dueDate': '02 Oct 2026',
    },
    {
      'className': 'Class 3',
      'subject': 'Urdu',
      'title': 'Urdu Lesson',
      'description': 'Read the lesson and write difficult words.',
      'dueDate': '03 Oct 2026',
    },
  ].obs;

  List<Map<String, dynamic>> getHomeworkForClass(String className) {
    return homeworkList
        .where((homework) => homework['className'] == className)
        .toList();
  }

  void addHomework(Map<String, dynamic> homework) {
    homeworkList.add(homework);
  }

  void updateHomework(
    Map<String, dynamic> oldHomework,
    Map<String, dynamic> updatedHomework,
  ) {
    final index = homeworkList.indexOf(oldHomework);

    if (index != -1) {
      homeworkList[index] = updatedHomework;
      homeworkList.refresh();
    }
  }

  void deleteHomework(Map<String, dynamic> homework) {
    homeworkList.remove(homework);
  }
}
