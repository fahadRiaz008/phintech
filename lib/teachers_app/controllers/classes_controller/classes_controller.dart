import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ClassesController extends GetxController {
  // Starts with the full school list; once the signed-in teacher's
  // assignments load, it is replaced with ONLY their assigned classes
  // (teacher_classes table, managed by the Admin).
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

  @override
  void onInit() {
    super.onInit();
    loadAssignedClasses();
  }

  Future<void> loadAssignedClasses() async {
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) return; // Not logged in — keep the default list.

      final rows = await client
          .from('teacher_classes')
          .select('classes(name)')
          .eq('teacher_id', user.id);

      final names = <String>[];
      for (final row in rows) {
        final cls = row['classes'];
        final name = cls is Map ? cls['name'] : null;
        if (name is String) names.add(name);
      }
      // A logged-in teacher sees exactly their assigned classes,
      // even when that is none yet.
      classes.assignAll(names);
    } catch (_) {
      // Tables not created yet (Phase 1 SQL not run) — keep defaults.
    }
  }

  void selectClass(String className) {
    // Class screen navigation later
  }
}
