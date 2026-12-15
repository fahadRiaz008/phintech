import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:phintech/students_app/Controllers/auth_controller.dart';
import 'package:phintech/teachers_app/utils/AppColors/app_colors.dart';
import 'package:phintech/widgets/glass_polish.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Validation for the My Profile form. Empty optional fields are
/// always allowed (fill in only what you know); a filled field
/// must look right.
String? validateProfileName(String value) =>
    value.trim().isEmpty ? 'Please enter your name' : null;

String? validateProfilePhone(String value) {
  final v = value.trim();
  if (v.isEmpty) return null;
  final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.length >= 10 && digits.length <= 15
      ? null
      : 'Enter a valid phone number';
}

String? validateProfileExperience(String value) {
  final v = value.trim();
  if (v.isEmpty) return null;
  final years = int.tryParse(v);
  return years != null && years >= 0 && years <= 60
      ? null
      : 'Enter years of experience (0-60)';
}

/// Teacher self-edit payload: only own-information columns, never
/// subject / joining date (admin-controlled, guarded in the DB).
Map<String, dynamic> teacherProfilePayload({
  required String phone,
  required String qualification,
  required String experience,
  required String gender,
  required String address,
}) => {
  'phone': phone.trim(),
  'qualification': qualification.trim(),
  'experience_years': experience.trim().isEmpty
      ? null
      : int.tryParse(experience.trim()),
  'gender': gender.trim(),
  'address': address.trim(),
};

/// Student self-edit payload: only own-information columns, never
/// class / roll / admission details (admin-controlled).
Map<String, dynamic> studentProfilePayload({
  required String fatherName,
  required String guardianPhone,
  required String gender,
  required DateTime? dateOfBirth,
  required String address,
}) => {
  'father_name': fatherName.trim(),
  'guardian_phone': guardianPhone.trim(),
  'gender': gender.trim(),
  'date_of_birth': dateOfBirth == null
      ? null
      : DateFormat('yyyy-MM-dd').format(dateOfBirth),
  'address': address.trim(),
};

/// Full-screen My Profile: photo (with a clear empty placeholder
/// and Add/Change Photo), read-only account facts (email, role,
/// class/subject), and editable own information so missing
/// details can be filled in by the user themselves.
class MyProfileScreen extends StatefulWidget {
  const MyProfileScreen({super.key});

  @override
  State<MyProfileScreen> createState() => _MyProfileScreenState();
}

class _MyProfileScreenState extends State<MyProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _qualification = TextEditingController();
  final _experience = TextEditingController();
  final _address = TextEditingController();
  final _fatherName = TextEditingController();
  final _guardianPhone = TextEditingController();

  String _role = '';
  String _email = '';
  String _gender = '';
  DateTime? _dateOfBirth;
  final _readOnly = <List<String>>[];
  bool _loading = true;
  bool _saving = false;
  String _error = '';

  AuthController get _auth => Get.find<AuthController>();
  SupabaseClient get _db => Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _qualification,
      _experience,
      _address,
      _fatherName,
      _guardianPhone,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final user = _db.auth.currentUser;
    if (user == null) {
      setState(() {
        _loading = false;
        _error = 'You are not signed in.';
      });
      return;
    }
    _email = user.email ?? '';
    try {
      final profile = await _db
          .from('profiles')
          .select('full_name, email, role, avatar_url')
          .eq('id', user.id)
          .maybeSingle();
      _role = (profile?['role'] ?? '').toString();
      _name.text = (profile?['full_name'] ?? '').toString();
      if (_name.text.isEmpty) _name.text = _auth.userName;
      _auth.avatarUrl.value = (profile?['avatar_url'] ?? '').toString();

      if (_role == 'teacher') {
        final t = await _db
            .from('teachers')
            .select(
              'subject, phone, qualification, experience_years, '
              'gender, address, joining_date',
            )
            .eq('profile_id', user.id)
            .maybeSingle();
        if (t != null) {
          _phone.text = (t['phone'] ?? '').toString();
          _qualification.text = (t['qualification'] ?? '').toString();
          _experience.text = t['experience_years']?.toString() ?? '';
          _gender = (t['gender'] ?? '').toString();
          _address.text = (t['address'] ?? '').toString();
          _addReadOnly('Subject', t['subject']);
          _addReadOnly('Joining Date', t['joining_date']);
        }
      } else if (_role == 'student') {
        final st = await _db
            .from('students')
            .select(
              'roll_number, admission_no, father_name, guardian_phone, '
              'gender, date_of_birth, address, classes(name)',
            )
            .eq('profile_id', user.id)
            .maybeSingle();
        if (st != null) {
          _fatherName.text = (st['father_name'] ?? '').toString();
          _guardianPhone.text = (st['guardian_phone'] ?? '').toString();
          _gender = (st['gender'] ?? '').toString();
          _address.text = (st['address'] ?? '').toString();
          _dateOfBirth = DateTime.tryParse(
            (st['date_of_birth'] ?? '').toString(),
          );
          final cls = st['classes'];
          if (cls is Map) _addReadOnly('Class', cls['name']);
          _addReadOnly('Roll No', st['roll_number']);
          _addReadOnly('Admission No', st['admission_no']);
        }
      }
    } catch (_) {
      _error = "Couldn't load your profile. Check your connection.";
    }
    if (mounted) setState(() => _loading = false);
  }

  void _addReadOnly(String label, dynamic value) {
    final v = (value ?? '').toString();
    if (v.isNotEmpty) _readOnly.add([label, v]);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final user = _db.auth.currentUser;
    if (user == null) return;
    setState(() => _saving = true);
    try {
      await _db
          .from('profiles')
          .update({'full_name': _name.text.trim()})
          .eq('id', user.id);
      if (_role == 'teacher') {
        await _db
            .from('teachers')
            .update(
              teacherProfilePayload(
                phone: _phone.text,
                qualification: _qualification.text,
                experience: _experience.text,
                gender: _gender,
                address: _address.text,
              ),
            )
            .eq('profile_id', user.id);
      } else if (_role == 'student') {
        await _db
            .from('students')
            .update(
              studentProfilePayload(
                fatherName: _fatherName.text,
                guardianPhone: _guardianPhone.text,
                gender: _gender,
                dateOfBirth: _dateOfBirth,
                address: _address.text,
              ),
            )
            .eq('profile_id', user.id);
      }
      Get.snackbar(
        'My Profile',
        'Your information has been saved',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (_) {
      Get.snackbar(
        'Could not save',
        'Your information could not be saved. Please try again, '
            'or ask the school admin for help.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                width >= 1024 ? 28 : (compact ? 14 : 20),
                compact ? 10 : 14,
                width >= 1024 ? 28 : (compact ? 14 : 20),
                16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ModernInnerHeader(
                    title: 'My Profile',
                    subtitle: 'Your photo and information ✦',
                    icon: Icons.person_rounded,
                    gradientColors: [AppColors.primary, Color(0xFF0B6E7A)],
                    onBack: () => Get.back(),
                  ),
                  SizedBox(height: compact ? 12 : 16),
                  Expanded(child: _body(compact, width)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(bool compact, double width) {
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_error.isNotEmpty && _role.isEmpty) {
      return GlassEmptyState(
        icon: Icons.cloud_off_rounded,
        title: 'Something went wrong',
        subtitle: _error,
        color: AppColors.notification,
      );
    }
    final photoCard = _photoCard(compact);
    final formCard = _formCard(compact);
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      child: width >= 900
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 330, child: photoCard),
                const SizedBox(width: 18),
                Expanded(child: formCard),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                photoCard,
                SizedBox(height: compact ? 12 : 16),
                formCard,
              ],
            ),
    );
  }

  Widget _photoCard(bool compact) {
    return SoftCard(
      tint: AppColors.primary,
      child: Column(
        children: [
          Obx(() {
            final url = _auth.avatarUrl.value;
            final hasPhoto = url.isNotEmpty;
            return Column(
              children: [
                Container(
                  width: compact ? 128 : 148,
                  height: compact ? 128 : 148,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: hasPhoto
                        ? null
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.primary.withOpacity(0.16),
                              AppColors.primary.withOpacity(0.06),
                            ],
                          ),
                    border: Border.all(
                      color: AppColors.primary.withOpacity(0.35),
                      width: 2,
                    ),
                    image: hasPhoto
                        ? DecorationImage(
                            image: NetworkImage(url),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: hasPhoto
                      ? null
                      : Icon(
                          Icons.school_rounded,
                          size: compact ? 56 : 64,
                          color: AppColors.primary,
                        ),
                ),
                SizedBox(height: compact ? 10 : 12),
                Text(
                  hasPhoto ? 'Your profile photo' : 'No photo yet',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: compact ? 14 : 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hasPhoto
                      ? 'Tap below to change it'
                      : 'Add your photo so teachers and students '
                            'can recognise you',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: compact ? 12 : 13,
                  ),
                ),
              ],
            );
          }),
          SizedBox(height: compact ? 12 : 14),
          Obx(
            () => ElevatedButton.icon(
              onPressed: _auth.pickAndUploadAvatar,
              icon: const Icon(Icons.camera_alt_rounded, size: 17),
              label: Text(
                _auth.avatarUrl.value.isEmpty ? 'Add Photo' : 'Change Photo',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 18 : 22,
                  vertical: compact ? 11 : 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: TextStyle(
                  fontSize: compact ? 13 : 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 14 : 16),
          Divider(height: 1, color: AppColors.border),
          SizedBox(height: compact ? 12 : 14),
          _factRow('Email', _email),
          if (_role.isNotEmpty)
            _factRow('Role', '${_role[0].toUpperCase()}${_role.substring(1)}'),
          for (final row in _readOnly) _factRow(row[0], row[1]),
          const SizedBox(height: 6),
          Text(
            'Email, role${_role == 'student'
                ? ', class and roll number'
                : _role == 'teacher'
                ? ' and subject'
                : ''} '
            'are managed by the school admin.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: compact ? 11.5 : 12.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _factRow(String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _formCard(bool compact) {
    return SoftCard(
      tint: AppColors.primary,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Your Information',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: compact ? 16 : 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Fill in anything that is missing — you can update '
              'your own information any time.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: compact ? 12 : 13,
              ),
            ),
            SizedBox(height: compact ? 14 : 18),
            _field(
              compact,
              controller: _name,
              label: 'Full Name',
              icon: Icons.person_rounded,
              validator: validateProfileName,
            ),
            if (_role == 'teacher') ...[
              _field(
                compact,
                controller: _phone,
                label: 'Phone',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                validator: validateProfilePhone,
              ),
              _field(
                compact,
                controller: _qualification,
                label: 'Qualification',
                icon: Icons.workspace_premium_rounded,
              ),
              _field(
                compact,
                controller: _experience,
                label: 'Experience (years)',
                icon: Icons.work_history_rounded,
                keyboardType: TextInputType.number,
                validator: validateProfileExperience,
              ),
              _genderField(compact),
              _field(
                compact,
                controller: _address,
                label: 'Address',
                icon: Icons.home_rounded,
                maxLines: 2,
              ),
            ],
            if (_role == 'student') ...[
              _field(
                compact,
                controller: _fatherName,
                label: "Father's Name",
                icon: Icons.family_restroom_rounded,
              ),
              _field(
                compact,
                controller: _guardianPhone,
                label: 'Guardian Phone',
                icon: Icons.phone_rounded,
                keyboardType: TextInputType.phone,
                validator: validateProfilePhone,
              ),
              _genderField(compact),
              _dobField(compact),
              _field(
                compact,
                controller: _address,
                label: 'Address',
                icon: Icons.home_rounded,
                maxLines: 2,
              ),
            ],
            SizedBox(height: compact ? 6 : 8),
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 17,
                      height: 17,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_rounded, size: 17),
              label: Text(_saving ? 'Saving…' : 'Save Information'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(vertical: compact ? 13 : 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: TextStyle(
                  fontSize: compact ? 14 : 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            SizedBox(height: compact ? 10 : 12),
            OutlinedButton.icon(
              onPressed: _auth.showChangePasswordDialog,
              icon: const Icon(Icons.lock_rounded, size: 17),
              label: const Text('Change Password'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(color: AppColors.primary.withOpacity(0.45)),
                padding: EdgeInsets.symmetric(vertical: compact ? 12 : 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                textStyle: TextStyle(
                  fontSize: compact ? 13.5 : 14.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _decoration(
    bool compact, {
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppColors.primary, size: 19),
      filled: true,
      fillColor: AppColors.primary.withOpacity(0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(compact ? 13 : 15),
        borderSide: BorderSide(color: AppColors.primary.withOpacity(0.20)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(compact ? 13 : 15),
        borderSide: BorderSide(color: AppColors.primary.withOpacity(0.20)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(compact ? 13 : 15),
        borderSide: BorderSide(color: AppColors.primary, width: 1.6),
      ),
    );
  }

  Widget _field(
    bool compact, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String)? validator,
    int maxLines = 1,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 11 : 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator == null ? null : (v) => validator(v ?? ''),
        decoration: _decoration(
          compact,
          label: label,
          icon: icon,
          hint: controller.text.isEmpty ? 'Not added yet' : null,
        ),
      ),
    );
  }

  Widget _genderField(bool compact) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 11 : 14),
      child: DropdownButtonFormField<String>(
        value: const ['Male', 'Female'].contains(_gender) ? _gender : null,
        decoration: _decoration(
          compact,
          label: 'Gender',
          icon: Icons.wc_rounded,
          hint: 'Not added yet',
        ),
        items: const [
          DropdownMenuItem(value: 'Male', child: Text('Male')),
          DropdownMenuItem(value: 'Female', child: Text('Female')),
        ],
        onChanged: (v) => setState(() => _gender = v ?? ''),
      ),
    );
  }

  Widget _dobField(bool compact) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 11 : 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(compact ? 13 : 15),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: _dateOfBirth ?? DateTime(2015),
            firstDate: DateTime(1990),
            lastDate: DateTime.now(),
          );
          if (picked != null) setState(() => _dateOfBirth = picked);
        },
        child: InputDecorator(
          decoration: _decoration(
            compact,
            label: 'Date of Birth',
            icon: Icons.cake_rounded,
          ),
          child: Text(
            _dateOfBirth == null
                ? 'Not added yet'
                : DateFormat('d MMM yyyy').format(_dateOfBirth!),
            style: TextStyle(
              color: _dateOfBirth == null
                  ? AppColors.textSecondary
                  : AppColors.textPrimary,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
