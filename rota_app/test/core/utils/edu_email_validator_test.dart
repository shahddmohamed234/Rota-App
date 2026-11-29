/*
 * ============================================================================
 * FILE: test/core/utils/edu_email_validator_test.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 4 — QA & Business Rule Tests
 * ============================================================================
 *
 * PURPOSE:
 * Unit test suite verifying **Critical Business Rule 1 (.edu Domain Gate)**
 * inside `Validators.isValidEduEmail` and `Validators.validateEduEmail`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:flutter_test/flutter_test.dart`
 * - `lib/core/utils/validators.dart`
 * - `lib/core/constants/app_strings.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate): Only valid university `.edu` and `.edu.tr`
 *   email addresses are accepted at registration and login; commercial domains
 *   and malformed lookalikes are strictly rejected.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `void main()` with `group('Rule 1 — .edu & .edu.tr Email Domain Gate Tests', () { ... })`.
 * 2. Happy Path Test Cases (Must return `true` / `null` error):
 *    - Test 1: Accepts standard `.edu` university email (`'john.doe@mit.edu'`, `'student123@stanford.edu'`).
 *    - Test 2: Accepts Turkish university `.edu.tr` email (`'student.a@rota.edu.tr'`, `'ayse.yilmaz@boun.edu.tr'`, `'ali@itu.edu.tr'`).
 *    - Test 3: Accepts subdomain `.edu` and `.edu.tr` emails (`'user@cs.berkeley.edu'`, `'user@ceng.metu.edu.tr'`) and handles uppercase/leading-trailing whitespace (`'  STUDENT@ROTA.EDU.TR  '`).
 * 3. Failure & Edge Test Cases (Must return `false` / `AppStrings.errInvalidEduEmail`):
 *    - Test 4: Rejects commercial email providers (`'student@gmail.com'`, `'user@outlook.com'`, `'user@yahoo.com'`, `'user@icloud.com'`).
 *    - Test 5: Rejects deceptive `.edu` lookalike domains (`'hacker@edu.com'`, `'user@myedu.org'`, `'user@university.edu.com'`, `'user@fake.edu.tr.com'`).
 *    - Test 6: Rejects malformed addresses (`''`, `'   '`, `'@rota.edu.tr'`, `'student@.edu'`, `'student@rota..edu.tr'`, `'student_at_rota.edu'`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Write happy-path tests for `.edu`, `.edu.tr`, subdomains, and case-insensitivity.
 * - [ ] Write negative tests for `@gmail.com`, `@edu.com` lookalikes, and malformed strings.
 * ============================================================================
 */
import 'package:flutter_test/flutter_test.dart';

import 'package:rota_app/core/constants/app_strings.dart';
import 'package:rota_app/core/utils/validators.dart';

void main() {
  group('Rule 1 - .edu & .edu.tr Email Domain Gate Tests', () {
    void expectValid(String email) {
      expect(Validators.isValidEduEmail(email), isTrue);
      expect(Validators.validateEduEmail(email), isNull);
    }

    void expectInvalid(String email) {
      expect(Validators.isValidEduEmail(email), isFalse);
      expect(Validators.validateEduEmail(email), AppStrings.errInvalidEduEmail);
    }

    // Test 1
    test('Accepts standard .edu university emails', () {
      expectValid('john.doe@mit.edu');
      expectValid('student123@stanford.edu');
    });

    // Test 2
    test('Accepts Turkish university .edu.tr emails', () {
      expectValid('student.a@rota.edu.tr');
      expectValid('ayse.yilmaz@boun.edu.tr');
      expectValid('ali@itu.edu.tr');
    });

    // Test 3
    test('Accepts subdomains, uppercase and whitespace', () {
      expectValid('user@cs.berkeley.edu');
      expectValid('user@ceng.metu.edu.tr');
      expectValid('  STUDENT@ROTA.EDU.TR  ');
    });

    // Test 4
    test('Rejects commercial email providers', () {
      expectInvalid('student@gmail.com');
      expectInvalid('user@outlook.com');
      expectInvalid('user@yahoo.com');
      expectInvalid('user@icloud.com');
    });

    // Test 5
    test('Rejects deceptive educational domains', () {
      expectInvalid('hacker@edu.com');
      expectInvalid('user@myedu.org');
      expectInvalid('user@university.edu.com');
      expectInvalid('user@fake.edu.tr.com');
    });

    // Test 6
    test('Rejects malformed and empty email addresses', () {
      expectInvalid('@rota.edu.tr');
      expectInvalid('student@.edu');
      expectInvalid('student@rota..edu.tr');
      expectInvalid('student_at_rota.edu');

      expect(Validators.isValidEduEmail(''), isFalse);
      expect(Validators.isValidEduEmail('   '), isFalse);
      expect(Validators.isValidEduEmail(null), isFalse);

      expect(Validators.validateEduEmail(''), 'Email is required.');

      expect(Validators.validateEduEmail('   '), 'Email is required.');

      expect(Validators.validateEduEmail(null), 'Email is required.');
    });
  });
}
