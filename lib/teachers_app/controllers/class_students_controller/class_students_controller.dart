import 'package:get/get.dart';

class ClassStudentsController extends GetxController {
  final String className;

  ClassStudentsController(this.className);

  final RxMap<String, String> attendance = <String, String>{}.obs;

  final List<Map<String, String>> students = [
    {'name': 'Ali Raza', 'email': 'ali.raza@gmail.com'},
    {'name': 'Ahmed Khan', 'email': 'ahmed.khan@gmail.com'},
    {'name': 'Hassan Ali', 'email': 'hassan.ali@gmail.com'},
    {'name': 'Usman Tariq', 'email': 'usman.tariq@gmail.com'},
    {'name': 'Bilal Ahmed', 'email': 'bilal.ahmed@gmail.com'},
    {'name': 'Hamza Aslam', 'email': 'hamza.aslam@gmail.com'},
    {'name': 'Zain Malik', 'email': 'zain.malik@gmail.com'},
    {'name': 'Saad Hassan', 'email': 'saad.hassan@gmail.com'},
  ];

  @override
  void onInit() {
    super.onInit();

    for (final student in students) {
      attendance[student['email']!] = 'Not Marked';
    }
  }

  void markAttendance(String email) {
    final current = attendance[email];

    if (current == 'Present') {
      attendance[email] = 'Absent';
    } else if (current == 'Absent') {
      attendance[email] = 'Leave';
    } else if (current == 'Leave') {
      attendance[email] = 'Not Marked';
    } else {
      attendance[email] = 'Present';
    }
  }

  String getAttendance(String email) {
    return attendance[email] ?? 'Not Marked';
  }
}
