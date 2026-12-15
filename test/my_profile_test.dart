// My Profile form validation + self-edit payloads (only own
// information columns; admin-controlled fields never included).
import 'package:flutter_test/flutter_test.dart';
import 'package:phintech/widgets/my_profile_screen.dart';

void main() {
  group('profile validation', () {
    test('name is required', () {
      expect(validateProfileName(''), isNotNull);
      expect(validateProfileName('  '), isNotNull);
      expect(validateProfileName('Ali Hassan'), isNull);
    });

    test('phone optional but must look valid when filled', () {
      expect(validateProfilePhone(''), isNull);
      expect(validateProfilePhone('0321-3456703'), isNull);
      expect(validateProfilePhone('123'), isNotNull);
    });

    test('experience optional, 0-60 when filled', () {
      expect(validateProfileExperience(''), isNull);
      expect(validateProfileExperience('9'), isNull);
      expect(validateProfileExperience('99'), isNotNull);
      expect(validateProfileExperience('abc'), isNotNull);
    });
  });

  group('profile payloads', () {
    test('teacher payload has own fields only, trims values', () {
      final payload = teacherProfilePayload(
        phone: ' 0321-3456703 ',
        qualification: ' MSc Mathematics ',
        experience: '9',
        gender: 'Male',
        address: ' Lahore ',
      );
      expect(payload['phone'], '0321-3456703');
      expect(payload['experience_years'], 9);
      expect(payload.containsKey('subject'), isFalse);
      expect(payload.containsKey('joining_date'), isFalse);
    });

    test('teacher empty experience saves as null', () {
      final payload = teacherProfilePayload(
        phone: '',
        qualification: '',
        experience: '',
        gender: '',
        address: '',
      );
      expect(payload['experience_years'], isNull);
    });

    test('student payload has own fields only, formats dob', () {
      final payload = studentProfilePayload(
        fatherName: ' Muhammad Raza ',
        guardianPhone: '0310-1000000',
        gender: 'Male',
        dateOfBirth: DateTime(2016, 3, 5),
        address: 'Lahore',
      );
      expect(payload['father_name'], 'Muhammad Raza');
      expect(payload['date_of_birth'], '2016-03-05');
      expect(payload.containsKey('class_id'), isFalse);
      expect(payload.containsKey('roll_number'), isFalse);
      expect(payload.containsKey('admission_no'), isFalse);
    });
  });
}
