import 'package:flutter_test/flutter_test.dart';

String? validateActivityTitle(String? value) {
  final title = (value ?? '').trim();
  if (title.isEmpty || title.length > 60) {
    return 'ต้องใส่ชื่อหรือใส่เกิน 60 ตัวอักษร';
  }
  return null;
}

void main() {
  group('validateActivityTitle', () {
    test('rejects blank title', () {
      expect(
        validateActivityTitle('   '),
        'ต้องใส่ชื่อหรือใส่เกิน 60 ตัวอักษร',
      );
    });

    test('rejects title longer than 60 characters', () {
      final longTitle = 'a' * 61;
      expect(
        validateActivityTitle(longTitle),
        'ต้องใส่ชื่อหรือใส่เกิน 60 ตัวอักษร',
      );
    });

    test('accepts valid title (1-60 chars)', () {
      expect(validateActivityTitle('เดินเล่น'), isNull);
    });
  });
}

