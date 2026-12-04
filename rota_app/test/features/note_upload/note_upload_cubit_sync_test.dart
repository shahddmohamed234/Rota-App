import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rota_app/core/enums/course_sort_option.dart';
import 'package:rota_app/core/enums/language_filter_status.dart';
import 'package:rota_app/core/enums/note_file_type.dart';
import 'package:rota_app/core/error/failures.dart';
import 'package:rota_app/features/auth/domain/entities/user_entity.dart';
import 'package:rota_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/login_with_edu_mail_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/register_student_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/reset_password_otp_usecase.dart';
import 'package:rota_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rota_app/features/courses/domain/entities/course_entity.dart';
import 'package:rota_app/features/courses/domain/entities/note_entity.dart';
import 'package:rota_app/features/courses/domain/repositories/courses_repository.dart';
import 'package:rota_app/features/courses/domain/usecases/get_courses_usecase.dart';
import 'package:rota_app/features/note_upload/domain/entities/ocr_pipeline_result_entity.dart';
import 'package:rota_app/features/note_upload/domain/entities/upload_draft_entity.dart';
import 'package:rota_app/features/note_upload/domain/repositories/note_upload_repository.dart';
import 'package:rota_app/features/note_upload/domain/usecases/execute_ocr_and_english_filter_usecase.dart';
import 'package:rota_app/features/note_upload/domain/usecases/pick_note_file_usecase.dart';
import 'package:rota_app/features/note_upload/domain/usecases/publish_verified_note_usecase.dart';
import 'package:rota_app/features/note_upload/presentation/cubit/note_upload_cubit.dart';
import 'package:rota_app/features/note_upload/presentation/cubit/note_upload_state.dart';
import 'package:rota_app/features/note_upload/presentation/pages/upload_note_page.dart';

class _MockCoursesRepository extends Mock implements CoursesRepository {}

class _MockNoteUploadRepository extends Mock implements NoteUploadRepository {}

class _MockGetCurrentUserUseCase extends Mock
    implements GetCurrentUserUseCase {}

class _MockLoginWithEduMailUseCase extends Mock
    implements LoginWithEduMailUseCase {}

class _MockRegisterStudentUseCase extends Mock
    implements RegisterStudentUseCase {}

class _MockLogoutUseCase extends Mock implements LogoutUseCase {}

class _MockResetPasswordOtpUseCase extends Mock
    implements ResetPasswordOtpUseCase {}

class _FakeUploadDraftEntity extends Fake implements UploadDraftEntity {}

class _FakeOcrPipelineResultEntity extends Fake
    implements OcrPipelineResultEntity {}

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeUploadDraftEntity());
    registerFallbackValue(_FakeOcrPipelineResultEntity());
  });

  final CourseEntity courseA = CourseEntity(
    id: 'course_comp305',
    code: 'COMP305',
    title: 'Operating Systems',
    department: 'Computer Engineering',
    instructorName: 'Dr. A',
    semester: 5,
    summaryDescription: 'OS concepts.',
    keyTopics: const <String>['Processes'],
    notesCount: 1,
    discussionsCount: 0,
    updatedAt: DateTime(2026, 12, 1),
  );

  final CourseEntity courseB = CourseEntity(
    id: 'course_comp402',
    code: 'COMP402',
    title: 'Computer Vision',
    department: 'Computer Engineering',
    instructorName: 'Dr. B',
    semester: 7,
    summaryDescription: 'Vision concepts.',
    keyTopics: const <String>['Filters'],
    notesCount: 2,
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

  late _MockCoursesRepository coursesRepository;
  late _MockNoteUploadRepository uploadRepository;
  late NoteUploadCubit cubit;
  late AuthCubit authCubit;

  setUp(() {
    coursesRepository = _MockCoursesRepository();
    uploadRepository = _MockNoteUploadRepository();

    when(
      () => coursesRepository.getCourses(
        searchQuery: any(named: 'searchQuery'),
        sortOption: CourseSortOption.codeAscending,
      ),
    ).thenAnswer(
      (_) async => Right<Failure, List<CourseEntity>>(<CourseEntity>[
        courseA,
        courseB,
      ]),
    );

    cubit = NoteUploadCubit(
      getCoursesUseCase: GetCoursesUseCase(coursesRepository),
      pickNoteFileUseCase: PickNoteFileUseCase(uploadRepository),
      executeOcrAndEnglishFilterUseCase: ExecuteOcrAndEnglishFilterUseCase(
        uploadRepository,
      ),
      publishVerifiedNoteUseCase: PublishVerifiedNoteUseCase(uploadRepository),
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

  group('NoteUploadCubit changeFile & draft metadata sync', () {
    test(
      'changeFile clears currentDraft and OCR state while preserving course, title, and week',
      () async {
        await cubit.initUploadForm();
        cubit.selectCourse(courseB);
        cubit.updateMetadata(title: 'Edge Detection Notes', weekLabel: 'Week 6');
        cubit.selectDemoSampleFile(
          isEnglishSample: true,
          isPdfSample: true,
          ownerId: testUser.id,
          ownerName: testUser.fullName,
          ownerEmail: testUser.email,
        );

        expect(cubit.state.currentDraft, isNotNull);

        cubit.changeFile();

        expect(cubit.state.status, NoteUploadStepStatus.initial);
        expect(cubit.state.currentDraft, isNull);
        expect(cubit.state.pipelineResult, isNull);
        expect(cubit.state.editableOcrText, isEmpty);
        expect(cubit.state.selectedCourse, courseB);
        expect(cubit.state.noteTitle, 'Edge Detection Notes');
        expect(cubit.state.weekLabel, 'Week 6');
        expect(cubit.state.availableCourses, <CourseEntity>[courseA, courseB]);
      },
    );

    test(
      'updating course, title, and week after selecting a file syncs currentDraft and publish payload',
      () async {
        await cubit.initUploadForm();
        cubit.updateMetadata(title: 'Old Title', weekLabel: 'Week 2');
        cubit.selectDemoSampleFile(
          isEnglishSample: true,
          isPdfSample: false,
          ownerId: testUser.id,
          ownerName: testUser.fullName,
          ownerEmail: testUser.email,
        );

        cubit.selectCourse(courseB);
        cubit.updateMetadata(title: 'Updated Vision Notes', weekLabel: 'Week 8');

        expect(cubit.state.currentDraft?.courseId, courseB.id);
        expect(cubit.state.currentDraft?.courseCode, courseB.code);
        expect(cubit.state.currentDraft?.title, 'Updated Vision Notes');
        expect(cubit.state.currentDraft?.weekLabel, 'Week 8');

        OcrPipelineResultEntity? capturedResult;
        when(
          () => uploadRepository.executeOcrAndLanguagePipeline(
            draft: any(named: 'draft'),
            simulatedOcrTextOverride: any(named: 'simulatedOcrTextOverride'),
          ),
        ).thenAnswer((Invocation invocation) async {
          final UploadDraftEntity draft =
              invocation.namedArguments[#draft] as UploadDraftEntity;
          return Right<Failure, OcrPipelineResultEntity>(
            OcrPipelineResultEntity(
              draft: draft,
              renderedImagePaths: <String>[draft.filePath],
              totalPagesProcessed: 1,
              extractedOcrText:
                  'Sobel operators detect edges in grayscale images cleanly.',
              detectedLanguageCode: 'en',
              languageConfidence: 0.96,
              languageStatus: LanguageFilterStatus.validEnglish,
              verdictReasonMessage: 'Verified English text',
            ),
          );
        });

        when(
          () => uploadRepository.publishVerifiedNote(
            pipelineResult: any(named: 'pipelineResult'),
            finalReviewedOcrText: any(named: 'finalReviewedOcrText'),
          ),
        ).thenAnswer((Invocation invocation) async {
          capturedResult =
              invocation.namedArguments[#pipelineResult]
                  as OcrPipelineResultEntity;
          final UploadDraftEntity draft = capturedResult!.draft;
          return Right<Failure, NoteEntity>(
            NoteEntity(
              id: 'note_1',
              courseId: draft.courseId,
              courseCode: draft.courseCode,
              title: draft.title,
              weekLabel: draft.weekLabel,
              ownerId: draft.ownerId,
              ownerName: draft.ownerName,
              ownerEmail: draft.ownerEmail,
              fileType: NoteFileType.handwrittenImage,
              originalFileName: draft.fileName,
              originalFilePath: draft.filePath,
              renderedImagePaths: capturedResult!.renderedImagePaths,
              fileSizeBytes: draft.fileSizeBytes,
              ocrText:
                  invocation.namedArguments[#finalReviewedOcrText] as String,
              detectedLanguageCode: 'en',
              languageConfidence: 0.96,
              languageStatus: LanguageFilterStatus.validEnglish,
              appliedObjectionPatchesCount: 0,
              createdAt: DateTime(2026, 12, 4),
              updatedAt: DateTime(2026, 12, 4),
            ),
          );
        });

        await cubit.runOcrAndLanguageGate();
        cubit.updateMetadata(title: 'Final Published Title', weekLabel: 'Week 9');
        await cubit.publishVerifiedNote();

        expect(capturedResult?.draft.courseId, courseB.id);
        expect(capturedResult?.draft.courseCode, courseB.code);
        expect(capturedResult?.draft.title, 'Final Published Title');
        expect(capturedResult?.draft.weekLabel, 'Week 9');
      },
    );
  });

  group('UploadNotePage integration', () {
    testWidgets(
      'tapping Change File clears draft while keeping course, title, and week in the form',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<AuthCubit>.value(value: authCubit),
              BlocProvider<NoteUploadCubit>.value(value: cubit),
            ],
            child: const MaterialApp(home: UploadNotePage()),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Note Title'),
          'Synchronization Lecture',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Week Label'),
          'Week 7',
        );
        await tester.pump();

        await tester.tap(
          find.text('Test Sample 1: Valid English Lecture PDF (1.4 MB)'),
        );
        await tester.pumpAndSettle();

        expect(find.text('Change File'), findsOneWidget);
        expect(cubit.state.currentDraft, isNotNull);

        await tester.tap(find.text('Change File'));
        await tester.pumpAndSettle();

        expect(cubit.state.currentDraft, isNull);
        expect(find.text('Select Lecture Note Source'), findsOneWidget);
        expect(find.text('Synchronization Lecture'), findsOneWidget);
        expect(find.text('Week 7'), findsOneWidget);
        expect(cubit.state.selectedCourse, courseA);
      },
    );
  });
}
