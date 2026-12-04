import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/login_with_edu_mail_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/register_student_usecase.dart';
import '../../features/auth/domain/usecases/reset_password_otp_usecase.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/courses/data/datasources/courses_local_datasource.dart';
import '../../features/courses/data/repositories/courses_repository_impl.dart';
import '../../features/courses/domain/repositories/courses_repository.dart';
import '../../features/courses/domain/usecases/get_course_notes_usecase.dart';
import '../../features/courses/domain/usecases/get_courses_usecase.dart';
import '../../features/courses/domain/usecases/get_saved_notes_usecase.dart';
import '../../features/courses/domain/usecases/manage_course_discussions_usecase.dart';
import '../../features/courses/domain/usecases/toggle_save_note_usecase.dart';
import '../../features/courses/presentation/cubit/course_detail_cubit.dart';
import '../../features/courses/presentation/cubit/courses_cubit.dart';
import '../../features/courses/presentation/cubit/saved_notes_cubit.dart';
import '../../features/home/data/datasources/home_local_datasource.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/domain/usecases/get_dashboard_data_usecase.dart';
import '../../features/home/domain/usecases/search_library_usecase.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/note_upload/data/datasources/note_upload_local_datasource.dart';
import '../../features/note_upload/data/repositories/note_upload_repository_impl.dart';
import '../../features/note_upload/domain/repositories/note_upload_repository.dart';
import '../../features/note_upload/domain/usecases/execute_ocr_and_english_filter_usecase.dart';
import '../../features/note_upload/domain/usecases/pick_note_file_usecase.dart';
import '../../features/note_upload/domain/usecases/publish_verified_note_usecase.dart';
import '../../features/note_upload/presentation/cubit/note_upload_cubit.dart';
import '../../features/objections/data/datasources/objections_local_datasource.dart';
import '../../features/objections/data/repositories/objections_repository_impl.dart';
import '../../features/objections/domain/repositories/objections_repository.dart';
import '../../features/objections/domain/usecases/get_objections_usecase.dart';
import '../../features/objections/domain/usecases/review_objection_by_owner_usecase.dart';
import '../../features/objections/domain/usecases/submit_ocr_objection_usecase.dart';
import '../../features/objections/presentation/cubit/objections_cubit.dart';
import '../../features/profile/data/datasources/profile_local_datasource.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/domain/usecases/change_password_usecase.dart';
import '../../features/profile/domain/usecases/manage_local_notifications_usecase.dart';
import '../../features/profile/domain/usecases/update_student_profile_usecase.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';

import '../router/app_router.dart';
import '../router/auth_guard.dart';
import '../services/file_picker_service.dart';
import '../services/hive_init_service.dart';
import '../services/language_filter_service.dart';
import '../services/local_perferences_service.dart';
import '../services/local_seed_service.dart';
import '../services/ocr_engine_service.dart';
import '../services/pdf_to_image_service.dart';
import '../services/security_hash_service.dart';
import '../theme/theme_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies() async {
  final SharedPreferences sharedPreferences =
      await SharedPreferences.getInstance();

  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<LocalPreferencesService>(
    () => LocalPreferencesService(sl<SharedPreferences>()),
  );

  final HiveInitService hiveInitService = HiveInitService();
  await hiveInitService.initHive();
  sl.registerLazySingleton<HiveInitService>(() => hiveInitService);

  sl.registerLazySingleton<SecurityHashService>(() => SecurityHashService());
  sl.registerLazySingleton<FilePickerService>(() => FilePickerService());
  sl.registerLazySingleton<PdfToImageService>(() => PdfToImageService());
  sl.registerLazySingleton<OcrEngineService>(() => OcrEngineService());
  sl.registerLazySingleton<LanguageFilterService>(
    () => LanguageFilterService(),
  );

  sl.registerLazySingleton<LocalSeedService>(
    () => LocalSeedService(
      hiveInitService: sl<HiveInitService>(),
      preferencesService: sl<LocalPreferencesService>(),
      securityHashService: sl<SecurityHashService>(),
    ),
  );

  await sl<LocalSeedService>().seedInitialDataIfNeeded();

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(
      hiveService: sl<HiveInitService>(),
      preferencesService: sl<LocalPreferencesService>(),
      hashService: sl<SecurityHashService>(),
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(localDataSource: sl<AuthLocalDataSource>()),
  );

  sl.registerLazySingleton<GetCurrentUserUseCase>(
    () => GetCurrentUserUseCase(sl<AuthRepository>()),
  );

  sl.registerLazySingleton<LoginWithEduMailUseCase>(
    () => LoginWithEduMailUseCase(sl<AuthRepository>()),
  );
  sl.registerLazySingleton<RegisterStudentUseCase>(
    () => RegisterStudentUseCase(sl<AuthRepository>()),
  );

  sl.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(sl<AuthRepository>()),
  );

  sl.registerLazySingleton<ResetPasswordOtpUseCase>(
    () => ResetPasswordOtpUseCase(sl<AuthRepository>()),
  );

  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      getCurrentUserUseCase: sl<GetCurrentUserUseCase>(),
      loginWithEduMailUseCase: sl<LoginWithEduMailUseCase>(),
      registerStudentUseCase: sl<RegisterStudentUseCase>(),
      logoutUseCase: sl<LogoutUseCase>(),
      resetPasswordOtpUseCase: sl<ResetPasswordOtpUseCase>(),
    ),
  );

  sl.registerLazySingleton<HomeLocalDataSource>(
    () => HomeLocalDataSourceImpl(hiveService: sl<HiveInitService>()),
  );
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(localDataSource: sl<HomeLocalDataSource>()),
  );
  sl.registerLazySingleton<GetDashboardDataUseCase>(
    () => GetDashboardDataUseCase(sl<HomeRepository>()),
  );
  sl.registerLazySingleton<SearchLibraryUseCase>(
    () => SearchLibraryUseCase(sl<HomeRepository>()),
  );

  sl.registerFactory<HomeCubit>(
    () => HomeCubit(
      getDashboardDataUseCase: sl<GetDashboardDataUseCase>(),
      searchLibraryUseCase: sl<SearchLibraryUseCase>(),
    ),
  );

  sl.registerLazySingleton<CoursesLocalDataSource>(
    () => CoursesLocalDataSourceImpl(hiveService: sl<HiveInitService>()),
  );
  sl.registerLazySingleton<CoursesRepository>(
    () => CoursesRepositoryImpl(localDataSource: sl<CoursesLocalDataSource>()),
  );
  sl.registerLazySingleton<GetCoursesUseCase>(
    () => GetCoursesUseCase(sl<CoursesRepository>()),
  );
  sl.registerLazySingleton<GetCourseNotesUseCase>(
    () => GetCourseNotesUseCase(sl<CoursesRepository>()),
  );
  sl.registerLazySingleton<GetSavedNotesUseCase>(
    () => GetSavedNotesUseCase(sl<CoursesRepository>()),
  );
  sl.registerLazySingleton<ToggleSaveNoteUseCase>(
    () => ToggleSaveNoteUseCase(sl<CoursesRepository>()),
  );
  sl.registerLazySingleton<ManageCourseDiscussionsUseCase>(
    () => ManageCourseDiscussionsUseCase(sl<CoursesRepository>()),
  );

  sl.registerFactory<CoursesCubit>(
    () => CoursesCubit(getCoursesUseCase: sl<GetCoursesUseCase>()),
  );
  sl.registerFactory<CourseDetailCubit>(
    () => CourseDetailCubit(
      getCoursesUseCase: sl<GetCoursesUseCase>(),
      getCourseNotesUseCase: sl<GetCourseNotesUseCase>(),
      getSavedNotesUseCase: sl<GetSavedNotesUseCase>(),
      toggleSaveNoteUseCase: sl<ToggleSaveNoteUseCase>(),
      manageCourseDiscussionsUseCase: sl<ManageCourseDiscussionsUseCase>(),
    ),
  );

  sl.registerFactory<SavedNotesCubit>(
    () => SavedNotesCubit(
      getSavedNotesUseCase: sl<GetSavedNotesUseCase>(),
      toggleSaveNoteUseCase: sl<ToggleSaveNoteUseCase>(),
    ),
  );

  sl.registerLazySingleton<NoteUploadLocalDataSource>(
    () => NoteUploadLocalDataSourceImpl(
      filePickerService: sl<FilePickerService>(),
      pdfToImageService: sl<PdfToImageService>(),
      ocrEngineService: sl<OcrEngineService>(),
      languageFilterService: sl<LanguageFilterService>(),
      hiveService: sl<HiveInitService>(),
    ),
  );
  sl.registerLazySingleton<NoteUploadRepository>(
    () => NoteUploadRepositoryImpl(
      localDataSource: sl<NoteUploadLocalDataSource>(),
    ),
  );
  sl.registerLazySingleton<PickNoteFileUseCase>(
    () => PickNoteFileUseCase(sl<NoteUploadRepository>()),
  );
  sl.registerLazySingleton<ExecuteOcrAndEnglishFilterUseCase>(
    () => ExecuteOcrAndEnglishFilterUseCase(sl<NoteUploadRepository>()),
  );
  sl.registerLazySingleton<PublishVerifiedNoteUseCase>(
    () => PublishVerifiedNoteUseCase(sl<NoteUploadRepository>()),
  );

  sl.registerFactory<NoteUploadCubit>(
    () => NoteUploadCubit(
      getCoursesUseCase: sl<GetCoursesUseCase>(),
      pickNoteFileUseCase: sl<PickNoteFileUseCase>(),
      executeOcrAndEnglishFilterUseCase:
          sl<ExecuteOcrAndEnglishFilterUseCase>(),
      publishVerifiedNoteUseCase: sl<PublishVerifiedNoteUseCase>(),
    ),
  );

  sl.registerLazySingleton<ObjectionsLocalDataSource>(
    () => ObjectionsLocalDataSourceImpl(hiveService: sl<HiveInitService>()),
  );
  sl.registerLazySingleton<ObjectionsRepository>(
    () => ObjectionsRepositoryImpl(
      localDataSource: sl<ObjectionsLocalDataSource>(),
    ),
  );
  sl.registerLazySingleton<GetObjectionsUseCase>(
    () => GetObjectionsUseCase(sl<ObjectionsRepository>()),
  );
  sl.registerLazySingleton<SubmitOcrObjectionUseCase>(
    () => SubmitOcrObjectionUseCase(sl<ObjectionsRepository>()),
  );
  sl.registerLazySingleton<ReviewObjectionByOwnerUseCase>(
    () => ReviewObjectionByOwnerUseCase(sl<ObjectionsRepository>()),
  );

  sl.registerFactory<ObjectionsCubit>(
    () => ObjectionsCubit(
      getObjectionsUseCase: sl<GetObjectionsUseCase>(),
      submitOcrObjectionUseCase: sl<SubmitOcrObjectionUseCase>(),
      reviewObjectionByOwnerUseCase: sl<ReviewObjectionByOwnerUseCase>(),
      getCourseNotesUseCase: sl<GetCourseNotesUseCase>(),
    ),
  );

  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(
      hiveService: sl<HiveInitService>(),
      preferencesService: sl<LocalPreferencesService>(),
      hashService: sl<SecurityHashService>(),
    ),
  );

  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(localDataSource: sl<ProfileLocalDataSource>()),
  );
  sl.registerLazySingleton<UpdateStudentProfileUseCase>(
    () => UpdateStudentProfileUseCase(sl<ProfileRepository>()),
  );
  sl.registerLazySingleton<ChangePasswordUseCase>(
    () => ChangePasswordUseCase(sl<ProfileRepository>()),
  );
  sl.registerLazySingleton<ManageLocalNotificationsUseCase>(
    () => ManageLocalNotificationsUseCase(sl<ProfileRepository>()),
  );

  sl.registerFactory<ProfileCubit>(
    () => ProfileCubit(
      updateStudentProfileUseCase: sl<UpdateStudentProfileUseCase>(),
      changePasswordUseCase: sl<ChangePasswordUseCase>(),
      manageLocalNotificationsUseCase: sl<ManageLocalNotificationsUseCase>(),
      authCubit: sl<AuthCubit>(),
    ),
  );

  sl.registerLazySingleton<ThemeCubit>(() => ThemeCubit());
  sl.registerLazySingleton<AuthGuard>(
    () => AuthGuard(
      preferencesService: sl<LocalPreferencesService>(),
      getActiveUser: () => sl<AuthCubit>().state.currentUser,
    ),
  );
  sl.registerLazySingleton<GoRouterRefreshStream>(
    () => GoRouterRefreshStream(sl<AuthCubit>().stream),
  );
  sl.registerLazySingleton<AppRouter>(
    () => AppRouter(
      authGuard: sl<AuthGuard>(),
      refreshListenable: sl<GoRouterRefreshStream>(),
    ),
  );

  await sl<AuthCubit>().checkSession();
}
