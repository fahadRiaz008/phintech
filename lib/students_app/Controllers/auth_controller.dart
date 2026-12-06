import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phintech/admin_app/views/admin_dashboard/admin_dashboard.dart';
import 'package:phintech/login/login_view.dart';
import 'package:phintech/students_app/views/student_dashboard/std_dashboard_screen.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/teachers_app/views/TeacherDashboard/TeacherDashboard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum UserRole { student, teacher, admin }

class AuthController extends GetxController {
  SupabaseClient get _db => Supabase.instance.client;

  // Login
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // Signup
  final nameController = TextEditingController();
  final studentIdController = TextEditingController();
  final classController = TextEditingController();

  // Selected role on the login / signup screens. After a real login this
  // is overwritten with the role stored in the user's profile.
  final selectedRole = UserRole.student.obs;

  bool get isStudent => selectedRole.value == UserRole.student;
  bool get isTeacher => selectedRole.value == UserRole.teacher;
  bool get isAdmin => selectedRole.value == UserRole.admin;

  String get roleName {
    switch (selectedRole.value) {
      case UserRole.student:
        return 'Student';
      case UserRole.teacher:
        return 'Teacher';
      case UserRole.admin:
        return 'Admin';
    }
  }

  // Password
  final hidePassword = true.obs;

  // Profile picture URL (profiles.avatar_url), loaded on login.
  // Empty when the user has not set a photo yet.
  final RxString avatarUrl = ''.obs;

  // Loading
  final isLoading = false.obs;

  void changeRole(UserRole role) {
    selectedRole.value = role;
  }

  void changePasswordVisibility() {
    hidePassword.value = !hidePassword.value;
  }

  static UserRole? roleFromString(String? value) {
    switch (value) {
      case 'student':
        return UserRole.student;
      case 'teacher':
        return UserRole.teacher;
      case 'admin':
        return UserRole.admin;
      default:
        return null;
    }
  }

  // Navigates to the correct dashboard for [role] and makes it the
  // controller's current role.
  void _goToDashboardFor(UserRole role) {
    selectedRole.value = role;
    switch (role) {
      case UserRole.student:
        Get.offAll(() => StdDashboardScreen());
        break;
      case UserRole.teacher:
        Get.offAll(() => const TeacherDashboard());
        break;
      case UserRole.admin:
        Get.offAll(() => const AdminDashboard());
        break;
    }
  }

  // Reads the signed-in user's role from the profiles table (and
  // their profile picture URL, for the drawer).
  Future<UserRole?> _fetchMyRole() async {
    final user = _db.auth.currentUser;
    if (user == null) return null;
    final row = await _db
        .from('profiles')
        .select('role, avatar_url')
        .eq('id', user.id)
        .maybeSingle();
    if (row == null) return null;
    avatarUrl.value = (row['avatar_url'] ?? '').toString();
    return roleFromString(row['role'] as String?);
  }

  // Lets the signed-in user pick a profile photo from the gallery
  // and uploads it to the "avatars" storage bucket, saving the URL
  // on their profile. Called from the account drawer.
  Future<void> pickAndUploadAvatar() async {
    final user = _db.auth.currentUser;
    if (user == null) return;

    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 90,
    );
    if (picked == null) return;

    // Let the user crop the photo (square, for avatars) before
    // it is uploaded. Cancelling the crop cancels the change.
    final cropped = await ImageCropper().cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 85,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Photo Crop Karen',
          toolbarColor: AppColors.primary,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppColors.primary,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: 'Photo Crop Karen',
          aspectRatioLockEnabled: true,
        ),
        if (kIsWeb && Get.context != null)
          WebUiSettings(context: Get.context!),
      ],
    );
    if (cropped == null) return;

    try {
      final bytes = await cropped.readAsBytes();
      final path = '${user.id}.jpg';
      await _db.storage.from('avatars').uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );
      // Cache-bust so the new photo shows immediately everywhere.
      final url = '${_db.storage.from('avatars').getPublicUrl(path)}'
          '?v=${DateTime.now().millisecondsSinceEpoch}';
      await _db
          .from('profiles')
          .update({'avatar_url': url}).eq('id', user.id);
      avatarUrl.value = url;
      Get.snackbar(
        'Profile Photo',
        'Photo update ho gayi hai',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'Error',
        'Photo upload nahi hui. Dobara koshish karen.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void _showError(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  Future<void> login() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      Get.snackbar(
        'Required',
        'Please enter email and password',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;
    try {
      await _db.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final role = await _fetchMyRole();
      if (role == null) {
        await _db.auth.signOut();
        _showError(
          'Profile not found for this account. Please sign up first, '
          'or ask the admin to check the profiles table.',
        );
        return;
      }

      _goToDashboardFor(role);
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Login failed. Please check your connection and try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signup() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      Get.snackbar(
        'Required',
        'Please fill all required fields',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;
    try {
      final response = await _db.auth.signUp(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        data: {
          'full_name': nameController.text.trim(),
          'role': roleName.toLowerCase(),
        },
      );

      // Email confirmation is enabled on the project: there is no session
      // yet, so the user must confirm and then log in.
      if (response.session == null) {
        Get.snackbar(
          'Account Created',
          'Please confirm your email, then log in.',
          snackPosition: SnackPosition.BOTTOM,
        );
        Get.offAll(() => const LoginView());
        return;
      }

      final userId = response.user?.id ?? _db.auth.currentUser?.id;
      if (userId != null) {
        await _createRoleDetails(userId);
      }

      Get.snackbar(
        'Success',
        'Account created successfully',
        snackPosition: SnackPosition.BOTTOM,
      );

      _goToDashboardFor(selectedRole.value);
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('Signup failed. Please check your connection and try again.');
    } finally {
      isLoading.value = false;
    }
  }

  // Creates the teachers / students detail row for a fresh signup.
  // The profiles row itself is created by the handle_new_user trigger.
  Future<void> _createRoleDetails(String userId) async {
    try {
      if (isTeacher) {
        await _db.from('teachers').upsert(
          {'profile_id': userId, 'subject': ''},
          onConflict: 'profile_id',
        );
      } else if (isStudent) {
        String? classId;
        final className = classController.text.trim();
        if (className.isNotEmpty) {
          final classRow = await _db
              .from('classes')
              .select('id')
              .eq('name', className)
              .maybeSingle();
          classId = classRow?['id'] as String?;
        }
        await _db.from('students').upsert(
          {
            'profile_id': userId,
            'class_id': classId,
            'roll_number': '',
            'admission_no': studentIdController.text.trim().isEmpty
                ? null
                : studentIdController.text.trim(),
          },
          onConflict: 'profile_id',
        );
      }
    } catch (_) {
      // Non-fatal: the admin can complete the record from the Admin panel.
    }
  }

  // Used by the splash screen: if a session already exists, go straight
  // to that user's dashboard. Returns true when it navigated.
  Future<bool> restoreSession() async {
    try {
      if (_db.auth.currentSession == null) return false;
      final role = await _fetchMyRole();
      if (role == null) return false;
      _goToDashboardFor(role);
      return true;
    } catch (_) {
      return false;
    }
  }

  // Lets the signed-in user change their own password. Built into
  // Supabase Auth — no admin or Edge Function needed. Called from
  // the lock button on all three dashboards.
  // Notifications: upcoming school events and exams, read live from
  // Supabase. RLS scopes the rows automatically — admin sees
  // everything, teachers their classes, students their own class.
  Future<void> showNotifications() async {
    final items = <Map<String, dynamic>>[];
    try {
      final now = DateTime.now();
      final today =
          '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final events = await _supabase
          .from('events')
          .select('title, event_date')
          .gte('event_date', today)
          .order('event_date')
          .limit(10);
      for (final e in events) {
        items.add({
          'icon': Icons.event_rounded,
          'color': AppColors.calendar,
          'title': (e['title'] ?? 'Event').toString(),
          'date': (e['event_date'] ?? '').toString(),
        });
      }
      final exams = await _supabase
          .from('exams')
          .select('subject, exam_date')
          .gte('exam_date', today)
          .order('exam_date')
          .limit(10);
      for (final e in exams) {
        items.add({
          'icon': Icons.assignment_rounded,
          'color': AppColors.datesheet,
          'title': '${e['subject'] ?? ''} Exam',
          'date': (e['exam_date'] ?? '').toString(),
        });
      }
      items.sort(
          (a, b) => (a['date'] as String).compareTo(b['date'] as String));
    } catch (_) {
      // Tables missing or offline: fall through to the empty state.
    }

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.notifications_rounded,
                      color: AppColors.primary),
                  const SizedBox(width: 8),
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close_rounded),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Koi nayi notification nahi hai.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final it = items[i];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor:
                              (it['color'] as Color).withOpacity(0.12),
                          child: Icon(it['icon'] as IconData,
                              color: it['color'] as Color, size: 20),
                        ),
                        title: Text(
                          it['title'] as String,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        subtitle: Text(it['date'] as String),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void showChangePasswordDialog() {
    final newPasswordCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newPasswordCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New Password'),
            ),
            TextField(
              controller: confirmCtrl,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: 'Confirm New Password'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.white,
            ),
            onPressed: () async {
              final newPassword = newPasswordCtrl.text;
              if (newPassword.length < 6) {
                Get.snackbar(
                  'Required',
                  'Password kam az kam 6 characters ka rakhen',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              if (newPassword != confirmCtrl.text) {
                Get.snackbar(
                  'Mismatch',
                  'Dono passwords aik jese nahi hain',
                  snackPosition: SnackPosition.BOTTOM,
                );
                return;
              }
              try {
                await _db.auth.updateUser(
                  UserAttributes(password: newPassword),
                );
                Get.back();
                Get.snackbar(
                  'Success',
                  'Password change ho gaya hai',
                  snackPosition: SnackPosition.BOTTOM,
                );
              } on AuthException catch (e) {
                Get.snackbar(
                  'Error',
                  e.message,
                  snackPosition: SnackPosition.BOTTOM,
                );
              } catch (_) {
                Get.snackbar(
                  'Error',
                  'Password change nahi hua. Dobara koshish karen.',
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  // Signed-in user's details, shown in the account drawer.
  String get userEmail => _db.auth.currentUser?.email ?? '';

  String get userName =>
      (_db.auth.currentUser?.userMetadata?['full_name'] ?? '').toString();

  // Loads the signed-in user's profile (+ teacher/student record)
  // and shows it in a dialog. Used by the account drawer.
  Future<void> showProfileDialog() async {
    final user = _db.auth.currentUser;
    if (user == null) return;

    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    final rows = <List<String>>[
      ['Name', userName.isEmpty ? '—' : userName],
      ['Email', userEmail],
    ];

    try {
      final profile = await _db
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();
      final role = (profile?['role'] ?? '').toString();
      if (role.isNotEmpty) {
        rows.add([
          'Role',
          '${role[0].toUpperCase()}${role.substring(1)}',
        ]);
      }

      if (role == 'teacher') {
        final t = await _db
            .from('teachers')
            .select('subject, phone, qualification, experience_years')
            .eq('profile_id', user.id)
            .maybeSingle();
        if (t != null) {
          void addIf(String label, dynamic value) {
            final v = (value ?? '').toString();
            if (v.isNotEmpty) rows.add([label, v]);
          }

          addIf('Subject', t['subject']);
          addIf('Phone', t['phone']);
          addIf('Qualification', t['qualification']);
          if (t['experience_years'] != null) {
            rows.add(['Experience', '${t['experience_years']} years']);
          }
        }
      } else if (role == 'student') {
        final st = await _db
            .from('students')
            .select('roll_number, admission_no, classes(name)')
            .eq('profile_id', user.id)
            .maybeSingle();
        if (st != null) {
          void addIf(String label, dynamic value) {
            final v = (value ?? '').toString();
            if (v.isNotEmpty) rows.add([label, v]);
          }

          final cls = st['classes'];
          if (cls is Map) addIf('Class', cls['name']);
          addIf('Roll No', st['roll_number']);
          addIf('Admission No', st['admission_no']);
        }
      }
    } catch (_) {
      // Profile dialog still shows the basic rows.
    }

    Get.back(); // close the loading spinner

    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('My Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rows
              .map(
                (r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 105,
                        child: Text(
                          r[0],
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          r[1],
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  // App info dialog, used by the account drawer.
  void showAboutDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('About Phintech'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Image.asset(
                'assets/images/phintech_logo.jpeg',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.school_rounded,
                  color: AppColors.primary,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Phintech LMS',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'School Learning Management System\nVersion 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  // Confirmation before logging out (used by the account drawer).
  void showLogoutDialog() {
    Get.dialog(
      AlertDialog(
        backgroundColor: AppColors.white,
        title: const Text('Logout'),
        content: const Text('Kya aap waqai logout karna chahte hain?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.notification,
              foregroundColor: AppColors.white,
            ),
            onPressed: () {
              Get.back();
              logout();
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> logout() async {
    try {
      await _db.auth.signOut();
    } catch (_) {
      // Even if the network call fails, leave the app logged out locally.
    }

    avatarUrl.value = '';
    emailController.clear();
    passwordController.clear();

    Get.offAll(
      () => const LoginView(),
    );
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    studentIdController.dispose();
    classController.dispose();

    super.onClose();
  }
}
