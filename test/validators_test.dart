import 'package:flutter_test/flutter_test.dart';
import 'package:strelema/core/utils/validators.dart';

void main() {
  group('email', () {
    test('rejects empty and badly formatted emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('   '), isNotNull);
      expect(Validators.email('abc'), isNotNull);
      expect(Validators.email('abc@'), isNotNull);
      expect(Validators.email('abc@mail'), isNotNull);
    });

    test('accepts a valid email', () {
      expect(Validators.email('field.worker@strelema.com'), isNull);
      expect(Validators.email('  user@mail.in  '), isNull);
    });
  });

  group('password', () {
    test('needs at least 6 characters', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });
  });

  group('name', () {
    test('needs at least 3 characters', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('ab'), isNotNull);
      expect(Validators.name('Anuj'), isNull);
    });
  });

  group('confirmPassword', () {
    test('must match the password', () {
      expect(Validators.confirmPassword('', 'secret1'), isNotNull);
      expect(Validators.confirmPassword('secret2', 'secret1'), isNotNull);
      expect(Validators.confirmPassword('secret1', 'secret1'), isNull);
    });
  });
}
