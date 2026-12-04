import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rota_app/core/enums/course_sort_option.dart';
import 'package:rota_app/core/error/failures.dart';
import 'package:rota_app/features/auth/domain/entities/user_entity.dart';
import 'package:rota_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/login_with_edu_mail_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/register_student_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/reset_password_otp_usecase.dart';
import 'package:rota_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rota_app/features/courses/domain/entities/course_entity.dart';
import 'package:rota_app/features/courses/domain/entities/discussion_post_entity.dart';
import 'package:rota_app/features/courses/domain/entities/note_entity.dart';
import 'package:rota_app/features/courses/domain/repositories/courses_repository.dart';
import 'package:rota_app/features/courses/domain/usecases/get_course_notes_usecase.dart';
import 'package:rota_app/features/courses/domain/usecases/get_courses_usecase.dart';
import 'package:rota_app/features/courses/domain/usecases/get_saved_notes_usecase.dart';
import 'package:rota_app/features/courses/domain/usecases/manage_course_discussions_usecase.dart';
import 'package:rota_app/features/courses/domain/usecases/toggle_save_note_usecase.dart';
import 'package:rota_app/features/courses/presentation/cubit/course_detail_cubit.dart';
import 'package:rota_app/features/courses/presentation/cubit/course_detail_state.dart';
import 'package:rota_app/features/courses/presentation/pages/course_detail_page.dart';
import 'package:rota_app/features/courses/presentation/widgets/course_discussion_thread.dart';

class _MockCoursesRepository extends Mock implements CoursesRepository {}

class _MockGetCurrentUserUseCase extends Mock
    implements GetCurrentUserUseCase {}

class _MockLoginWithEduMailUseCase extends Mock
    implements LoginWithEduMailUseCase {}

class _MockRegisterStudentUseCase extends Mock
    implements RegisterStudentUseCase {}

class _MockLogoutUseCase extends Mock implements LogoutUseCase {}

class _MockResetPasswordOtpUseCase extends Mock
    implements ResetPasswordOtpUseCase {}

void main() {
  final CourseEntity testCourse = CourseEntity(
    id: 'course_comp305',
    code: 'COMP305',
    title: 'Operating Systems',
    department: 'Computer Engineering',
    instructorName: 'Dr. Ada Lovelace',
    semester: 5,
    summaryDescription: 'Processes, threads, scheduling, and memory.',
    keyTopics: const <String>['Processes', 'Scheduling'],
    notesCount: 0,
    discussionsCount: 0,
    updatedAt: DateTime(2026, 12, 1),
  );

  final UserEntity testUser = UserEntity(
    id: 'user_student_a',
    fullName: 'Student A',
    email: 'student.a@rota.edu.tr',
    university: 'ROTA Technical University',
    department: 'Computer Engineering',
    semester: 5,
    createdAt: DateTime(2026, 11, 1),
  );

  late _MockCoursesRepository repository;
  late CourseDetailCubit cubit;
  late AuthCubit authCubit;

  setUp(() {
    repository = _MockCoursesRepository();
    when(
      () => repository.getCourses(
        searchQuery: any(named: 'searchQuery'),
        sortOption: CourseSortOption.codeAscending,
      ),
    ).thenAnswer((_) async => Right<Failure, List<CourseEntity>>(<CourseEntity>[testCourse]));
    when(
      () => repository.getCourseById(testCourse.id),
    ).thenAnswer((_) async => Right<Failure, CourseEntity>(testCourse));
    when(
      () => repository.getNotesByCourseId(
        testCourse.id,
        searchQuery: any(named: 'searchQuery'),
      ),
    ).thenAnswer((_) async => const Right<Failure, List<NoteEntity>>(<NoteEntity>[]));
    when(
      () => repository.getCourseDiscussions(testCourse.id),
    ).thenAnswer(
      (_) async => const Right<Failure, List<DiscussionPostEntity>>(
        <DiscussionPostEntity>[],
      ),
    );
    when(
      () => repository.getSavedNoteIds(userId: any(named: 'userId')),
    ).thenAnswer((_) async => const Right<Failure, List<String>>(<String>[]));

    cubit = CourseDetailCubit(
      getCoursesUseCase: GetCoursesUseCase(repository),
      getCourseNotesUseCase: GetCourseNotesUseCase(repository),
      getSavedNotesUseCase: GetSavedNotesUseCase(repository),
      toggleSaveNoteUseCase: ToggleSaveNoteUseCase(repository),
      manageCourseDiscussionsUseCase: ManageCourseDiscussionsUseCase(
        repository,
      ),
    );

    authCubit = AuthCubit(
      getCurrentUserUseCase: _MockGetCurrentUserUseCase(),
      loginWithEduMailUseCase: _MockLoginWithEduMailUseCase(),
      registerStudentUseCase: _MockRegisterStudentUseCase(),
      logoutUseCase: _MockLogoutUseCase(),
      resetPasswordOtpUseCase: _MockResetPasswordOtpUseCase(),
    )..updateCurrentUser(testUser);
  });

  tearDown(() async {
    await cubit.close();
    await authCubit.close();
  });

  group('CourseDetailCubit.postDiscussion', () {
    test('returns true and prepends post on confirmed success', () async {
      final DiscussionPostEntity createdPost = DiscussionPostEntity(
        id: 'post_1',
        courseId: testCourse.id,
        authorId: testUser.id,
        authorName: testUser.fullName,
        authorEmail: testUser.email,
        content: 'How does round-robin quantum affect turnaround?',
        createdAt: DateTime(2026, 12, 4),
      );
      when(
        () => repository.addCourseDiscussionPost(
          courseId: testCourse.id,
          authorId: testUser.id,
          authorName: testUser.fullName,
          authorEmail: testUser.email,
          content: createdPost.content,
        ),
      ).thenAnswer(
        (_) async => Right<Failure, DiscussionPostEntity>(createdPost),
      );

      await cubit.loadCourseDetail(
        courseId: testCourse.id,
        currentUserId: testUser.id,
      );

      final bool result = await cubit.postDiscussion(
        courseId: testCourse.id,
        authorId: testUser.id,
        authorName: testUser.fullName,
        authorEmail: testUser.email,
        content: createdPost.content,
      );

      expect(result, isTrue);
      expect(cubit.state.status, CourseDetailStatus.loaded);
      expect(cubit.state.discussions, <DiscussionPostEntity>[createdPost]);
      expect(cubit.state.errorMessage, isNull);
    });

    test(
      'returns false and keeps course loaded on failure so composer stays mounted',
      () async {
        when(
          () => repository.addCourseDiscussionPost(
            courseId: testCourse.id,
            authorId: testUser.id,
            authorName: testUser.fullName,
            authorEmail: testUser.email,
            content: 'Draft question',
          ),
        ).thenAnswer(
          (_) async => const Left<Failure, DiscussionPostEntity>(
            LocalStorageFailure('Disk write failed'),
          ),
        );

        await cubit.loadCourseDetail(
          courseId: testCourse.id,
          currentUserId: testUser.id,
        );

        final bool result = await cubit.postDiscussion(
          courseId: testCourse.id,
          authorId: testUser.id,
          authorName: testUser.fullName,
          authorEmail: testUser.email,
          content: 'Draft question',
        );

        expect(result, isFalse);
        expect(cubit.state.status, CourseDetailStatus.loaded);
        expect(cubit.state.course, testCourse);
        expect(cubit.state.errorMessage, 'Disk write failed');
      },
    );

    test('prevents duplicate submissions while a post is in progress', () async {
      final Completer<Either<Failure, DiscussionPostEntity>> completer =
          Completer<Either<Failure, DiscussionPostEntity>>();
      when(
        () => repository.addCourseDiscussionPost(
          courseId: testCourse.id,
          authorId: testUser.id,
          authorName: testUser.fullName,
          authorEmail: testUser.email,
          content: 'Concurrent post',
        ),
      ).thenAnswer((_) => completer.future);

      await cubit.loadCourseDetail(
        courseId: testCourse.id,
        currentUserId: testUser.id,
      );

      final Future<bool> firstCall = cubit.postDiscussion(
        courseId: testCourse.id,
        authorId: testUser.id,
        authorName: testUser.fullName,
        authorEmail: testUser.email,
        content: 'Concurrent post',
      );
      final bool duplicateCallResult = await cubit.postDiscussion(
        courseId: testCourse.id,
        authorId: testUser.id,
        authorName: testUser.fullName,
        authorEmail: testUser.email,
        content: 'Concurrent post',
      );

      expect(duplicateCallResult, isFalse);
      verify(
        () => repository.addCourseDiscussionPost(
          courseId: testCourse.id,
          authorId: testUser.id,
          authorName: testUser.fullName,
          authorEmail: testUser.email,
          content: 'Concurrent post',
        ),
      ).called(1);

      completer.complete(
        Right<Failure, DiscussionPostEntity>(
          DiscussionPostEntity(
            id: 'post_2',
            courseId: testCourse.id,
            authorId: testUser.id,
            authorName: testUser.fullName,
            authorEmail: testUser.email,
            content: 'Concurrent post',
            createdAt: DateTime(2026, 12, 4),
          ),
        ),
      );

      expect(await firstCall, isTrue);
    });
  });

  group('CourseDetailPage & CourseDiscussionThread wiring', () {
    testWidgets(
      'keeps composer mounted and preserves draft when posting fails, then clears on success',
      (WidgetTester tester) async {
        int attempts = 0;
        when(
          () => repository.addCourseDiscussionPost(
            courseId: testCourse.id,
            authorId: testUser.id,
            authorName: testUser.fullName,
            authorEmail: testUser.email,
            content: 'My preserved question',
          ),
        ).thenAnswer((_) async {
          attempts++;
          if (attempts == 1) {
            return const Left<Failure, DiscussionPostEntity>(
              LocalStorageFailure('Temporary error'),
            );
          }
          return Right<Failure, DiscussionPostEntity>(
            DiscussionPostEntity(
              id: 'post_ok',
              courseId: testCourse.id,
              authorId: testUser.id,
              authorName: testUser.fullName,
              authorEmail: testUser.email,
              content: 'My preserved question',
              createdAt: DateTime(2026, 12, 4),
            ),
          );
        });

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<AuthCubit>.value(value: authCubit),
              BlocProvider<CourseDetailCubit>.value(value: cubit),
            ],
            child: MaterialApp(
              home: CourseDetailPage(courseId: testCourse.id),
            ),
          ),
        );
        await tester.pumpAndSettle();

        cubit.selectTab(CourseDetailTab.discussions);
        await tester.pumpAndSettle();

        final Finder textField = find.descendant(
          of: find.byType(CourseDiscussionThread),
          matching: find.byType(TextField),
        );
        await tester.enterText(textField, 'My preserved question');
        await tester.pump();

        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();

        expect(find.byType(CourseDiscussionThread), findsOneWidget);
        expect(find.text('Post failed. Your draft is still here.'), findsOneWidget);
        final TextField failedField = tester.widget<TextField>(textField);
        expect(failedField.controller?.text, 'My preserved question');

        await tester.tap(find.byIcon(Icons.send_rounded));
        await tester.pumpAndSettle();

        final TextField succeededField = tester.widget<TextField>(textField);
        expect(succeededField.controller?.text, isEmpty);
        expect(find.text('My preserved question'), findsOneWidget);
      },
    );
  });
}
