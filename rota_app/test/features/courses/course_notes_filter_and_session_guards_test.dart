import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rota_app/core/enums/language_filter_status.dart';
import 'package:rota_app/core/enums/note_file_type.dart';
import 'package:rota_app/core/error/failures.dart';
import 'package:rota_app/features/auth/domain/entities/user_entity.dart';
import 'package:rota_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:rota_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/login_with_edu_mail_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/register_student_usecase.dart';
import 'package:rota_app/features/auth/domain/usecases/reset_password_otp_usecase.dart';
import 'package:rota_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rota_app/features/auth/presentation/cubit/auth_state.dart';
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
import 'package:rota_app/features/courses/presentation/cubit/saved_notes_cubit.dart';
import 'package:rota_app/features/home/domain/entities/dashboard_summary_entity.dart';
import 'package:rota_app/features/home/domain/repositories/home_repository.dart';
import 'package:rota_app/features/home/domain/usecases/get_dashboard_data_usecase.dart';
import 'package:rota_app/features/home/domain/usecases/search_library_usecase.dart';
import 'package:rota_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:rota_app/features/profile/domain/entities/local_notification_entity.dart';
import 'package:rota_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:rota_app/features/profile/domain/usecases/change_password_usecase.dart';
import 'package:rota_app/features/profile/domain/usecases/manage_local_notifications_usecase.dart';
import 'package:rota_app/features/profile/domain/usecases/update_student_profile_usecase.dart';
import 'package:rota_app/features/profile/presentation/cubit/profile_cubit.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockCoursesRepository extends Mock implements CoursesRepository {}

class _MockHomeRepository extends Mock implements HomeRepository {}

class _MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  final UserEntity userA = UserEntity(
    id: 'user_student_a',
    fullName: 'Student A',
    email: 'student.a@rota.edu.tr',
    university: 'ROTA Tech',
    department: 'Computer Engineering',
    semester: 5,
    createdAt: DateTime(2026, 11, 1),
  );

  final UserEntity userB = UserEntity(
    id: 'user_student_b',
    fullName: 'Student B',
    email: 'student.b@rota.edu.tr',
    university: 'ROTA Tech',
    department: 'Computer Engineering',
    semester: 4,
    createdAt: DateTime(2026, 11, 2),
  );

  final CourseEntity course = CourseEntity(
    id: 'course_comp305',
    code: 'COMP305',
    title: 'Operating Systems',
    department: 'Computer Engineering',
    instructorName: 'Dr. Ada',
    semester: 5,
    summaryDescription: 'OS fundamentals.',
    keyTopics: const <String>['Scheduling', 'Memory'],
    notesCount: 2,
    discussionsCount: 0,
    updatedAt: DateTime(2026, 12, 1),
  );

  NoteEntity buildNote(String id, String title) => NoteEntity(
    id: id,
    courseId: course.id,
    courseCode: course.code,
    title: title,
    weekLabel: 'Week 1',
    ownerId: userA.id,
    ownerName: userA.fullName,
    ownerEmail: userA.email,
    fileType: NoteFileType.pdfDocument,
    originalFileName: '$id.pdf',
    originalFilePath: '/docs/$id.pdf',
    renderedImagePaths: <String>['/docs/$id.png'],
    fileSizeBytes: 1024,
    ocrText: 'Verified English lecture note for $title',
    detectedLanguageCode: 'en',
    languageConfidence: 0.95,
    languageStatus: LanguageFilterStatus.validEnglish,
    appliedObjectionPatchesCount: 0,
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );

  group('CourseDetailCubit verified vs filtered notes separation', () {
    test(
      'searching notes updates filteredNotes without mutating full verified notes',
      () async {
        final _MockCoursesRepository coursesRepo = _MockCoursesRepository();
        final NoteEntity note1 = buildNote('n1', 'Deadlocks');
        final NoteEntity note2 = buildNote('n2', 'Paging');

        when(() => coursesRepo.getCourseById(course.id)).thenAnswer(
          (_) async => Right<Failure, CourseEntity>(course),
        );
        when(() => coursesRepo.getNotesByCourseId(course.id)).thenAnswer(
          (_) async => Right<Failure, List<NoteEntity>>(<NoteEntity>[
            note1,
            note2,
          ]),
        );
        when(
          () => coursesRepo.getNotesByCourseId(
            course.id,
            searchQuery: 'Deadlocks',
          ),
        ).thenAnswer(
          (_) async => Right<Failure, List<NoteEntity>>(<NoteEntity>[note1]),
        );
        when(() => coursesRepo.getCourseDiscussions(course.id)).thenAnswer(
          (_) async => const Right<Failure, List<DiscussionPostEntity>>(
            <DiscussionPostEntity>[],
          ),
        );
        when(
          () => coursesRepo.getSavedNoteIds(userId: userA.id),
        ).thenAnswer((_) async => const Right<Failure, List<String>>(<String>[]));

        final CourseDetailCubit cubit = CourseDetailCubit(
          getCoursesUseCase: GetCoursesUseCase(coursesRepo),
          getCourseNotesUseCase: GetCourseNotesUseCase(coursesRepo),
          getSavedNotesUseCase: GetSavedNotesUseCase(coursesRepo),
          toggleSaveNoteUseCase: ToggleSaveNoteUseCase(coursesRepo),
          manageCourseDiscussionsUseCase: ManageCourseDiscussionsUseCase(
            coursesRepo,
          ),
        );

        await cubit.loadCourseDetail(
          courseId: course.id,
          currentUserId: userA.id,
        );
        expect(cubit.state.notes, <NoteEntity>[note1, note2]);
        expect(cubit.state.displayedNotes, <NoteEntity>[note1, note2]);

        await cubit.searchNotesInCourse(
          courseId: course.id,
          query: 'Deadlocks',
        );
        expect(cubit.state.notes, <NoteEntity>[note1, note2]);
        expect(cubit.state.filteredNotes, <NoteEntity>[note1]);
        expect(cubit.state.displayedNotes, <NoteEntity>[note1]);

        await cubit.searchNotesInCourse(courseId: course.id, query: '');
        expect(cubit.state.notes, <NoteEntity>[note1, note2]);
        expect(cubit.state.displayedNotes, <NoteEntity>[note1, note2]);

        await cubit.close();
      },
    );
  });

  group('Concurrent demo-account switching & stale refresh guards', () {
    test(
      'AuthCubit guards concurrent switchDemoAccount calls and stale user updates',
      () async {
        final _MockAuthRepository authRepo = _MockAuthRepository();
        final Completer<Either<Failure, UserEntity>> switchCompleter =
            Completer<Either<Failure, UserEntity>>();

        when(
          () => authRepo.switchDemoAccount(targetUserId: userB.id),
        ).thenAnswer((_) => switchCompleter.future);

        final AuthCubit authCubit = AuthCubit(
          getCurrentUserUseCase: GetCurrentUserUseCase(authRepo),
          loginWithEduMailUseCase: LoginWithEduMailUseCase(authRepo),
          registerStudentUseCase: RegisterStudentUseCase(authRepo),
          logoutUseCase: LogoutUseCase(authRepo),
          resetPasswordOtpUseCase: ResetPasswordOtpUseCase(authRepo),
        )..updateCurrentUser(userA);

        final Future<void> firstSwitch = authCubit.switchDemoAccount(userB.id);
        final Future<void> concurrentSwitch = authCubit.switchDemoAccount(
          userB.id,
        );
        await concurrentSwitch;

        verify(
          () => authRepo.switchDemoAccount(targetUserId: userB.id),
        ).called(1);

        switchCompleter.complete(Right<Failure, UserEntity>(userB));
        await firstSwitch;

        expect(authCubit.state.status, AuthStatus.authenticated);
        expect(authCubit.state.currentUser, userB);

        // Stale update from userA must be ignored after switching to userB.
        authCubit.updateCurrentUser(userA.copyWith(fullName: 'Stale User A'));
        expect(authCubit.state.currentUser, userB);

        await authCubit.close();
      },
    );

    test(
      'HomeCubit, ProfileCubit, and SavedNotesCubit ignore stale responses from previous user',
      () async {
        final _MockHomeRepository homeRepo = _MockHomeRepository();
        final _MockProfileRepository profileRepo = _MockProfileRepository();
        final _MockCoursesRepository coursesRepo = _MockCoursesRepository();
        final _MockAuthRepository authRepo = _MockAuthRepository();

        final Completer<Either<Failure, DashboardSummaryEntity>> homeUserA =
            Completer<Either<Failure, DashboardSummaryEntity>>();
        final Completer<Either<Failure, DashboardSummaryEntity>> homeUserB =
            Completer<Either<Failure, DashboardSummaryEntity>>();
        when(
          () => homeRepo.getDashboardSummary(currentUserId: userA.id),
        ).thenAnswer((_) => homeUserA.future);
        when(
          () => homeRepo.getDashboardSummary(currentUserId: userB.id),
        ).thenAnswer((_) => homeUserB.future);

        final HomeCubit homeCubit = HomeCubit(
          getDashboardDataUseCase: GetDashboardDataUseCase(homeRepo),
          searchLibraryUseCase: SearchLibraryUseCase(homeRepo),
        );

        final Future<void> loadHomeA = homeCubit.loadDashboard(
          currentUserId: userA.id,
        );
        final Future<void> loadHomeB = homeCubit.loadDashboard(
          currentUserId: userB.id,
        );

        const DashboardSummaryEntity summaryB = DashboardSummaryEntity(
          featuredCourses: <CourseEntity>[],
          recentNotes: <NoteEntity>[],
          totalVerifiedNotesCount: 2,
          myUploadedNotesCount: 0,
          mySavedNotesCount: 1,
          pendingObjectionsOnMyNotesCount: 0,
        );
        const DashboardSummaryEntity summaryA = DashboardSummaryEntity(
          featuredCourses: <CourseEntity>[],
          recentNotes: <NoteEntity>[],
          totalVerifiedNotesCount: 99,
          myUploadedNotesCount: 99,
          mySavedNotesCount: 99,
          pendingObjectionsOnMyNotesCount: 99,
        );

        homeUserB.complete(const Right<Failure, DashboardSummaryEntity>(summaryB));
        await loadHomeB;
        homeUserA.complete(const Right<Failure, DashboardSummaryEntity>(summaryA));
        await loadHomeA;

        expect(homeCubit.state.summary, summaryB);

        // ProfileCubit stale response check
        final Completer<Either<Failure, List<LocalNotificationEntity>>> notifA =
            Completer<Either<Failure, List<LocalNotificationEntity>>>();
        final Completer<Either<Failure, List<LocalNotificationEntity>>> notifB =
            Completer<Either<Failure, List<LocalNotificationEntity>>>();
        when(
          () => profileRepo.getLocalNotifications(userId: userA.id),
        ).thenAnswer((_) => notifA.future);
        when(
          () => profileRepo.getLocalNotifications(userId: userB.id),
        ).thenAnswer((_) => notifB.future);
        when(
          () => profileRepo.getNotificationsEnabledPreference(),
        ).thenAnswer((_) async => const Right<Failure, bool>(true));

        final AuthCubit authCubit = AuthCubit(
          getCurrentUserUseCase: GetCurrentUserUseCase(authRepo),
          loginWithEduMailUseCase: LoginWithEduMailUseCase(authRepo),
          registerStudentUseCase: RegisterStudentUseCase(authRepo),
          logoutUseCase: LogoutUseCase(authRepo),
          resetPasswordOtpUseCase: ResetPasswordOtpUseCase(authRepo),
        );
        final ProfileCubit profileCubit = ProfileCubit(
          updateStudentProfileUseCase: UpdateStudentProfileUseCase(profileRepo),
          changePasswordUseCase: ChangePasswordUseCase(profileRepo),
          manageLocalNotificationsUseCase: ManageLocalNotificationsUseCase(
            profileRepo,
          ),
          authCubit: authCubit,
        );

        final Future<void> loadProfileA = profileCubit.loadProfileData(
          userId: userA.id,
        );
        final Future<void> loadProfileB = profileCubit.loadProfileData(
          userId: userB.id,
        );

        final LocalNotificationEntity notifForB = LocalNotificationEntity(
          id: 'notif_b',
          recipientUserId: userB.id,
          title: 'For B',
          body: 'Only B',
          createdAt: DateTime(2026, 12, 4),
        );
        final LocalNotificationEntity notifForA = LocalNotificationEntity(
          id: 'notif_a',
          recipientUserId: userA.id,
          title: 'Stale A',
          body: 'Stale A',
          createdAt: DateTime(2026, 12, 4),
        );

        notifB.complete(
          Right<Failure, List<LocalNotificationEntity>>(
            <LocalNotificationEntity>[notifForB],
          ),
        );
        await loadProfileB;
        notifA.complete(
          Right<Failure, List<LocalNotificationEntity>>(
            <LocalNotificationEntity>[notifForA],
          ),
        );
        await loadProfileA;

        expect(profileCubit.state.notifications, <LocalNotificationEntity>[
          notifForB,
        ]);

        // SavedNotesCubit stale response check
        final Completer<Either<Failure, List<NoteEntity>>> savedA =
            Completer<Either<Failure, List<NoteEntity>>>();
        final Completer<Either<Failure, List<NoteEntity>>> savedB =
            Completer<Either<Failure, List<NoteEntity>>>();
        when(
          () => coursesRepo.getSavedNotes(userId: userA.id),
        ).thenAnswer((_) => savedA.future);
        when(
          () => coursesRepo.getSavedNotes(userId: userB.id),
        ).thenAnswer((_) => savedB.future);

        final SavedNotesCubit savedCubit = SavedNotesCubit(
          getSavedNotesUseCase: GetSavedNotesUseCase(coursesRepo),
          toggleSaveNoteUseCase: ToggleSaveNoteUseCase(coursesRepo),
        );

        final Future<void> loadSavedA = savedCubit.loadSavedNotes(
          userId: userA.id,
        );
        final Future<void> loadSavedB = savedCubit.loadSavedNotes(
          userId: userB.id,
        );
        final NoteEntity noteB = buildNote('note_b', 'B Note');
        final NoteEntity noteA = buildNote('note_a', 'Stale A Note');

        savedB.complete(Right<Failure, List<NoteEntity>>(<NoteEntity>[noteB]));
        await loadSavedB;
        savedA.complete(Right<Failure, List<NoteEntity>>(<NoteEntity>[noteA]));
        await loadSavedA;

        expect(savedCubit.state.savedNotes, <NoteEntity>[noteB]);

        await homeCubit.close();
        await profileCubit.close();
        await authCubit.close();
        await savedCubit.close();
      },
    );
  });
}
