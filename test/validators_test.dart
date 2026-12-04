import 'package:flutter_test/flutter_test.dart';
import 'package:offpath/core/utils/validators.dart';

void main() {
  group('Login and register', () {
    test('name is required and at most 40 characters', () {
      expect(Validators.name(''), 'Please enter your name.');
      expect(Validators.name('   '), 'Please enter your name.'); // spaces only
      expect(Validators.name('a' * 41), 'Name must be 40 characters or fewer.');
      expect(Validators.name('Esandi'), isNull);
    });

    test('email must look like an address', () {
      expect(Validators.email(''), 'Please enter your email.');
      expect(Validators.email('esandi'), 'Please enter a valid email address.');
      expect(Validators.email('esandi@mail'), 'Please enter a valid email address.');
      expect(Validators.email('e s@mail.com'), 'Please enter a valid email address.');
      expect(Validators.email('  traveller@example.com  '), isNull); // trimmed
    });

    test('login password only has to be entered', () {
      expect(Validators.loginPassword(''), 'Please enter your password.');
      expect(Validators.loginPassword('x'), isNull); // Firebase checks the rest
    });

    test('new password needs 6 characters (Firebase minimum)', () {
      expect(Validators.newPassword(''), 'Please enter a password.');
      expect(Validators.newPassword('12345'),
          'Password must be at least 6 characters.');
      expect(Validators.newPassword('123456'), isNull); // exactly 6 is fine
    });

    test('confirm password must match', () {
      expect(Validators.confirmPassword('', 'secret1'),
          'Please confirm your password.');
      expect(Validators.confirmPassword('secret2', 'secret1'),
          'Passwords do not match.');
      expect(Validators.confirmPassword('secret1', 'secret1'), isNull);
    });
  });

  group('Suggest a Gem', () {
    test('country is required and at most 40 characters', () {
      expect(Validators.suggestionCountry(''), 'Please enter the country.');
      expect(Validators.suggestionCountry('a' * 41),
          'Country must be 40 characters or fewer.');
      expect(Validators.suggestionCountry('Sri Lanka'), isNull);
    });

    test('a category must be chosen', () {
      expect(Validators.suggestionCategory(null), 'Choose a category.');
      expect(Validators.suggestionCategory('nature'), isNull);
    });

    test('description and why are required, up to 500 characters', () {
      expect(Validators.suggestionDescription(''),
          "Please describe what's there.");
      expect(Validators.suggestionWhy(''), "Please say why it's a hidden gem.");
      expect(Validators.suggestionDescription('a' * 501),
          'Keep this to 500 characters or fewer.');
      expect(Validators.suggestionWhy('a' * 500), isNull); // the limit itself is fine
    });
  });
}