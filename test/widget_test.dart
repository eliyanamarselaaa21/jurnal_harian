import 'package:flutter_test/flutter_test.dart';
import 'package:jurnal_harian/core/utils/validators.dart';

void main() {
  group('AppValidators smoke test', () {
    test('email validation rejects invalid format and accepts valid email', () {
      expect(AppValidators.email('bukan-email'), isNotNull);
      expect(AppValidators.email('pengguna@contoh.com'), isNull);
    });

    test('password requires minimum length and a digit', () {
      expect(AppValidators.password('pendek1'), isNotNull);
      expect(AppValidators.password('tanpaangka'), isNotNull);
      expect(AppValidators.password('rahasia123'), isNull);
    });
  });
}
