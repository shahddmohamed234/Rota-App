import 'package:flutter_test/flutter_test.dart';
import 'package:rota_app/features/auth/data/models/user_model.dart';
import 'package:rota_app/features/auth/domain/entities/user_entity.dart';

void main() {
  final user = UserModel(
    id: 'student-001',
    fullName: 'MOHAMMED HASSAN',
    email: '2203021100@student.beykent.edu.tr',
    university: 'Beykent University',
    department: 'Computer Engineering',
    semester: 7,
    studentNumber: '2203021100',
    createdAt: DateTime.utc(2026, 11, 29),
    passwordHash: List.filled(64, 'a').join(),
  );

  test('Storage round trip preserves all user data', () {
    final restored = UserModel.fromMap(user.toMap());

    expect(restored.toEntity(), user.toEntity());
    expect(restored.passwordHash, user.passwordHash);
    expect(user.toMap()['createdAt'], '2026-11-29T00:00:00.000Z');
  });

  test('Optional student number can be absent', () {
    final map = user.toMap()..remove('studentNumber');
    final restored = UserModel.fromMap(map);

    expect(restored.studentNumber, isNull);
  });

  test('toEntity creates a pure domain object', () {
    final entity = user.toEntity();

    expect(entity.runtimeType, UserEntity);
    expect(entity, isNot(isA<UserModel>()));
    expect(entity.fullName, user.fullName);
  });

  test('fromEntity preserves profile and uses the supplied hash', () {
    final model = UserModel.fromEntity(
      user.toEntity(),
      passwordHash: List.filled(64, 'b').join(),
    );

    expect(model.toEntity(), user.toEntity());
    expect(model.passwordHash, List.filled(64, 'b').join());
  });

  test('Profile update preserves the original and unchanged fields', () {
    final updated = user.copyWithModel(
      fullName: 'Mohammed Hassan',
      semester: 8,
    );

    expect(updated.fullName, 'Mohammed Hassan');
    expect(updated.semester, 8);
    expect(updated.id, user.id);
    expect(updated.email, user.email);
    expect(updated.passwordHash, user.passwordHash);
    expect(updated.createdAt, user.createdAt);
    expect(updated.studentNumber, user.studentNumber);
    expect(user.fullName, 'MOHAMMED HASSAN');
    expect(user.semester, 7);
  });

  test('Student number can be explicitly cleared', () {
    final updated = user.toEntity().copyWith(
          clearStudentNumber: true,
        );

    expect(updated.studentNumber, isNull);
    expect(user.studentNumber, '2203021100');
  });

  test('Initials handle full, single and empty names', () {
    expect(user.initials, 'MH');
    expect(user.copyWith(fullName: '  Mohammed   Hassan  ').initials, 'MH');
    expect(user.copyWith(fullName: 'Mohammed').initials, 'M');
    expect(user.copyWith(fullName: '   ').initials, '');
  });
}