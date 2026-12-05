import 'package:get/get.dart';

class AdminController extends GetxController {
  // ---------------------------------------------------------------------------
  // Teachers: name, email, subject, assignedClasses (List<String>)
  // ---------------------------------------------------------------------------
  final teachers = <Map<String, dynamic>>[
    {
      'name': 'Ayesha Khan',
      'email': 'ayesha.khan@phintech.edu',
      'subject': 'Mathematics',
      'assignedClasses': <String>['Class 5', 'Class 7'],
    },
    {
      'name': 'Bilal Ahmed',
      'email': 'bilal.ahmed@phintech.edu',
      'subject': 'English',
      'assignedClasses': <String>['Class 3', 'Class 4'],
    },
    {
      'name': 'Fatima Noor',
      'email': 'fatima.noor@phintech.edu',
      'subject': 'Science',
      'assignedClasses': <String>['Class 6', 'Class 7'],
    },
    {
      'name': 'Usman Tariq',
      'email': 'usman.tariq@phintech.edu',
      'subject': 'Computer',
      'assignedClasses': <String>['Class 6'],
    },
    {
      'name': 'Hira Shahid',
      'email': 'hira.shahid@phintech.edu',
      'subject': 'Urdu',
      'assignedClasses': <String>['Class 4', 'Class 5'],
    },
  ].obs;

  // ---------------------------------------------------------------------------
  // Students: name, email, roll, className
  // ---------------------------------------------------------------------------
  final students = <Map<String, String>>[
    {'name': 'Ali Raza', 'email': 'ali.raza@gmail.com', 'roll': '01', 'className': 'Class 5'},
    {'name': 'Ahmed Khan', 'email': 'ahmed.khan@gmail.com', 'roll': '02', 'className': 'Class 5'},
    {'name': 'Hassan Ali', 'email': 'hassan.ali@gmail.com', 'roll': '03', 'className': 'Class 3'},
    {'name': 'Usman Malik', 'email': 'usman.malik@gmail.com', 'roll': '04', 'className': 'Class 7'},
    {'name': 'Bilal Ahmed', 'email': 'bilal.ahmed@gmail.com', 'roll': '05', 'className': 'Class 5'},
    {'name': 'Hamza Aslam', 'email': 'hamza.aslam@gmail.com', 'roll': '06', 'className': 'Class 6'},
    {'name': 'Zain Malik', 'email': 'zain.malik@gmail.com', 'roll': '07', 'className': 'Class 7'},
    {'name': 'Saad Hassan', 'email': 'saad.hassan@gmail.com', 'roll': '08', 'className': 'Class 4'},
  ].obs;

  // ---------------------------------------------------------------------------
  // Classes
  // ---------------------------------------------------------------------------
  final classes = <String>[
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
  ].obs;

  // ---------------------------------------------------------------------------
  // Events (same style as the teacher CalendarController)
  // ---------------------------------------------------------------------------
  final events = <Map<String, String>>[
    {
      'title': 'Parent Teacher Meeting',
      'time': '10:00 AM - 01:00 PM',
      'location': 'School Hall',
      'type': 'Meeting',
    },
    {
      'title': 'Staff Meeting',
      'time': '02:00 PM - 03:00 PM',
      'location': 'Staff Room',
      'type': 'Meeting',
    },
    {
      'title': 'School Holiday',
      'time': 'All Day',
      'location': 'School',
      'type': 'Holiday',
    },
    {
      'title': 'Monthly Test',
      'time': '09:00 AM - 11:00 AM',
      'location': 'Classrooms',
      'type': 'Exam',
    },
  ].obs;

  // ---------------------------------------------------------------------------
  // Exams / Date sheet (same style as the teacher DateSheetController)
  // ---------------------------------------------------------------------------
  final exams = <Map<String, String>>[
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
  ].obs;

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------
  int get totalTeachers => teachers.length;

  int get totalStudents => students.length;

  int get totalClasses => classes.length;

  int studentsInClass(String className) {
    return students.where((s) => s['className'] == className).length;
  }

  List<Map<String, dynamic>> teachersForClass(String className) {
    return teachers.where((t) {
      final assigned = t['assignedClasses'];
      return assigned is List && assigned.contains(className);
    }).toList();
  }

  // ---------------------------------------------------------------------------
  // Teacher CRUD
  // ---------------------------------------------------------------------------
  void addTeacher(Map<String, dynamic> teacher) {
    teachers.add(teacher);
  }

  void updateTeacher(
    Map<String, dynamic> oldTeacher,
    Map<String, dynamic> newTeacher,
  ) {
    final index = teachers.indexOf(oldTeacher);
    if (index != -1) {
      teachers[index] = newTeacher;
      teachers.refresh();
    }
  }

  void deleteTeacher(Map<String, dynamic> teacher) {
    teachers.remove(teacher);
  }

  // ---------------------------------------------------------------------------
  // Student CRUD (admitStudent is the admission entry point)
  // ---------------------------------------------------------------------------
  void admitStudent(Map<String, String> student) {
    students.add(student);
  }

  void updateStudent(
    Map<String, String> oldStudent,
    Map<String, String> newStudent,
  ) {
    final index = students.indexOf(oldStudent);
    if (index != -1) {
      students[index] = newStudent;
      students.refresh();
    }
  }

  void deleteStudent(Map<String, String> student) {
    students.remove(student);
  }

  // ---------------------------------------------------------------------------
  // Class CRUD
  // ---------------------------------------------------------------------------
  void addClass(String className) {
    final name = className.trim();
    if (name.isEmpty || classes.contains(name)) return;
    classes.add(name);
  }

  void deleteClass(String className) {
    classes.remove(className);
  }

  // ---------------------------------------------------------------------------
  // Class assignment
  // ---------------------------------------------------------------------------
  void assignClassToTeacher(Map<String, dynamic> teacher, String className) {
    final assigned = teacher['assignedClasses'];
    if (assigned is List<String>) {
      if (!assigned.contains(className)) {
        assigned.add(className);
        teachers.refresh();
      }
    } else if (assigned is List) {
      if (!assigned.contains(className)) {
        assigned.add(className);
        teachers.refresh();
      }
    }
  }

  void removeClassFromTeacher(Map<String, dynamic> teacher, String className) {
    final assigned = teacher['assignedClasses'];
    if (assigned is List) {
      assigned.remove(className);
      teachers.refresh();
    }
  }
}
