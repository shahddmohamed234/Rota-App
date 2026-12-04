import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rota_app/core/enums/objection_status.dart';
import 'package:rota_app/core/error/failures.dart';
import 'package:rota_app/features/courses/domain/repositories/courses_repository.dart';
import 'package:rota_app/features/courses/domain/usecases/get_course_notes_usecase.dart';
import 'package:rota_app/features/objections/domain/entities/objection_entity.dart';
import 'package:rota_app/features/objections/domain/repositories/objections_repository.dart';
import 'package:rota_app/features/objections/domain/usecases/get_objections_usecase.dart';
import 'package:rota_app/features/objections/domain/usecases/review_objection_by_owner_usecase.dart';
import 'package:rota_app/features/objections/domain/usecases/submit_ocr_objection_usecase.dart';
import 'package:rota_app/features/objections/presentation/cubit/objections_cubit.dart';
import 'package:rota_app/features/objections/presentation/cubit/objections_state.dart';

class _MockObjectionsRepository extends Mock
    implements ObjectionsRepository {}

class _MockCoursesRepository extends Mock implements CoursesRepository {}

void main() {
  late _MockObjectionsRepository objectionsRepository;
  late _MockCoursesRepository coursesRepository;
  late SubmitOcrObjectionUseCase submitUseCase;
  late ObjectionsCubit cubit;

  ObjectionEntity buildCreatedObjection({String? explanation}) {
    return ObjectionEntity(
      id: 'obj_1',
      noteId: 'note_1',
      noteTitle: 'Week 4 Lecture Notes',
      courseId: 'course_comp305',
      courseCode: 'COMP305',
      noteOwnerId: 'user_student_a',
      noteOwnerName: 'Student A',
      submitterId: 'user_student_b',
      submitterName: 'Student B',
      submitterEmail: 'student.b@rota.edu.tr',
      erroneousSnippet: 'backpropogation',
      proposedCorrection: 'backpropagation',
      explanation: explanation,
      status: ObjectionStatus.inReview,
      createdAt: DateTime(2026, 12, 4),
    );
  }

  setUp(() {
    objectionsRepository = _MockObjectionsRepository();
    coursesRepository = _MockCoursesRepository();
    submitUseCase = SubmitOcrObjectionUseCase(objectionsRepository);
    cubit = ObjectionsCubit(
      getObjectionsUseCase: GetObjectionsUseCase(objectionsRepository),
      submitOcrObjectionUseCase: submitUseCase,
      reviewObjectionByOwnerUseCase: ReviewObjectionByOwnerUseCase(
        objectionsRepository,
      ),
      getCourseNotesUseCase: GetCourseNotesUseCase(coursesRepository),
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  group('SubmitOcrObjectionUseCase & ObjectionsCubit explanation support', () {
    test('forwards trimmed explanation to repository', () async {
      final ObjectionEntity expected = buildCreatedObjection(
        explanation: 'Spelling typo in gradient term',
      );
      when(
        () => objectionsRepository.submitOcrObjection(
          noteId: 'note_1',
          submitterId: 'user_student_b',
          submitterName: 'Student B',
          submitterEmail: 'student.b@rota.edu.tr',
          erroneousSnippet: 'backpropogation',
          proposedCorrection: 'backpropagation',
          explanation: 'Spelling typo in gradient term',
        ),
      ).thenAnswer((_) async => Right<Failure, ObjectionEntity>(expected));

      final Either<Failure, ObjectionEntity> result = await submitUseCase(
        const SubmitObjectionParams(
          noteId: 'note_1',
          submitterId: 'user_student_b',
          submitterName: 'Student B',
          submitterEmail: 'student.b@rota.edu.tr',
          erroneousSnippet: 'backpropogation',
          proposedCorrection: 'backpropagation',
          explanation: '  Spelling typo in gradient term  ',
        ),
      );

      expect(result.rightOrNull?.explanation, 'Spelling typo in gradient term');
      verify(
        () => objectionsRepository.submitOcrObjection(
          noteId: 'note_1',
          submitterId: 'user_student_b',
          submitterName: 'Student B',
          submitterEmail: 'student.b@rota.edu.tr',
          erroneousSnippet: 'backpropogation',
          proposedCorrection: 'backpropagation',
          explanation: 'Spelling typo in gradient term',
        ),
      ).called(1);
    });

    test('normalizes whitespace-only explanation to null', () async {
      final ObjectionEntity expected = buildCreatedObjection();
      when(
        () => objectionsRepository.submitOcrObjection(
          noteId: 'note_1',
          submitterId: 'user_student_b',
          submitterName: 'Student B',
          submitterEmail: 'student.b@rota.edu.tr',
          erroneousSnippet: 'backpropogation',
          proposedCorrection: 'backpropagation',
          explanation: null,
        ),
      ).thenAnswer((_) async => Right<Failure, ObjectionEntity>(expected));

      final Either<Failure, ObjectionEntity> result = await submitUseCase(
        const SubmitObjectionParams(
          noteId: 'note_1',
          submitterId: 'user_student_b',
          submitterName: 'Student B',
          submitterEmail: 'student.b@rota.edu.tr',
          erroneousSnippet: 'backpropogation',
          proposedCorrection: 'backpropagation',
          explanation: '   ',
        ),
      );

      expect(result.rightOrNull?.explanation, isNull);
    });

    test(
      'ObjectionsCubit forwards optional explanation and preserves single-flight guard',
      () async {
        final Completer<Either<Failure, ObjectionEntity>> completer =
            Completer<Either<Failure, ObjectionEntity>>();
        final ObjectionEntity expected = buildCreatedObjection(
          explanation: 'Clarifies OCR scan artifact',
        );

        when(
          () => objectionsRepository.submitOcrObjection(
            noteId: 'note_1',
            submitterId: 'user_student_b',
            submitterName: 'Student B',
            submitterEmail: 'student.b@rota.edu.tr',
            erroneousSnippet: 'backpropogation',
            proposedCorrection: 'backpropagation',
            explanation: 'Clarifies OCR scan artifact',
          ),
        ).thenAnswer((_) => completer.future);

        final Future<void> firstSubmit = cubit.submitObjection(
          noteId: 'note_1',
          submitterId: 'user_student_b',
          submitterName: 'Student B',
          submitterEmail: 'student.b@rota.edu.tr',
          erroneousSnippet: 'backpropogation',
          proposedCorrection: 'backpropagation',
          explanation: 'Clarifies OCR scan artifact',
        );
        final Future<void> duplicateSubmit = cubit.submitObjection(
          noteId: 'note_1',
          submitterId: 'user_student_b',
          submitterName: 'Student B',
          submitterEmail: 'student.b@rota.edu.tr',
          erroneousSnippet: 'backpropogation',
          proposedCorrection: 'backpropagation',
          explanation: 'Clarifies OCR scan artifact',
        );
        await duplicateSubmit;

        verify(
          () => objectionsRepository.submitOcrObjection(
            noteId: 'note_1',
            submitterId: 'user_student_b',
            submitterName: 'Student B',
            submitterEmail: 'student.b@rota.edu.tr',
            erroneousSnippet: 'backpropogation',
            proposedCorrection: 'backpropagation',
            explanation: 'Clarifies OCR scan artifact',
          ),
        ).called(1);

        completer.complete(Right<Failure, ObjectionEntity>(expected));
        await firstSubmit;

        expect(cubit.state.status, ObjectionsCubitStatus.submitSuccess);
        expect(
          cubit.state.selectedObjection?.explanation,
          'Clarifies OCR scan artifact',
        );
      },
    );
  });
}
