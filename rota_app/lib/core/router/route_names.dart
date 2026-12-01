abstract final class RouteNames {
  RouteNames._();

  static const String splashPath = '/splash';
  static const String onboardingPath = '/onboarding';
  static const String loginPath = '/login';
  static const String signupPath = '/signup';
  static const String forgotPasswordPath = '/forgot-password';

  static const String homePath = '/home';
  static const String coursesPath = '/courses';
  static const String uploadPath = '/upload';
  static const String objectionsPath = '/objections';
  static const String profilePath = '/profile';

  static const String globalSearchPath = '/home/search';

  static const String coursesDetailPath = '/courses/detail/:courseId';
  static const String noteDetailReaderPath = '/courses/note/:noteId';
  static const String savedNotesPath = '/courses/saved';

  static const String ocrProcessingPath = '/upload/processing';
  static const String englishFilterResultPath = '/upload/language-gate';
  static const String ocrSplitReviewPath = '/upload/split-review';
  static const String uploadSuccessPath = '/upload/success';

  static const String submitObjectionPath = '/objections/submit/:noteId';
  static const String objectionReviewDetailPath =
      '/objections/detail/:objectionId';
  static const String objectionConfirmationPath = '/objections/confirmed';

  static const String editProfilePath = '/profile/edit';
  static const String changePasswordPath = '/profile/change-password';
  static const String notificationsPath = '/profile/notifications';
  static const String aboutRotaPath = '/profile/about';

  static const String splashName = 'splash';
  static const String onboardingName = 'onboarding';
  static const String loginName = 'login';
  static const String signupName = 'signup';
  static const String forgotPasswordName = 'forgot_password';

  static const String homeName = 'home';
  static const String coursesName = 'courses';
  static const String uploadName = 'upload';
  static const String objectionsName = 'objections';
  static const String profileName = 'profile';

  static const String globalSearchName = 'global_search';
  static const String courseDetailName = 'course_detail';
  static const String noteDetailReaderName = 'note_detail_reader';
  static const String savedNotesName = 'saved_notes';

  static const String ocrProcessingName = 'ocr_processing';
  static const String englishFilterResultName = 'english_filter_result';
  static const String ocrSplitReviewName = 'ocr_split_review';
  static const String uploadSuccessName = 'upload_success';

  static const String submitObjectionName = 'submit_objection';
  static const String objectionReviewDetailName = 'objection_review_detail';
  static const String objectionConfirmationName = 'objection_confirmation';

  static const String editProfileName = 'edit_profile';
  static const String changePasswordName = 'change_password';
  static const String notificationsName = 'notifications';
  static const String aboutRotaName = 'about_rota';

  static const List<String> publicRoutes = <String>[
    splashPath,
    onboardingPath,
    loginPath,
    signupPath,
    forgotPasswordPath,
  ];

  static const List<String> shellRootRoutes = <String>[
    homePath,
    coursesPath,
    uploadPath,
    objectionsPath,
    profilePath,
  ];

  static bool isPublicRoute(String location) => publicRoutes.contains(location);

  static String courseDetail(String courseId) =>
      '/courses/detail/${Uri.encodeComponent(courseId)}';

  static String noteReader(String noteId) =>
      '/courses/note/${Uri.encodeComponent(noteId)}';

  static String submitObjection(String noteId) =>
      '/objections/submit/${Uri.encodeComponent(noteId)}';

  static String objectionDetail(String objectionId) =>
      '/objections/detail/${Uri.encodeComponent(objectionId)}';
}
