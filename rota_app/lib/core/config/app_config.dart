abstract final class AppConfig {
  static const String appName = 'ROTA';
  static const String appFullTitle = 'ROTA - Student Notes System';
  static const String appVersion = '1.0.0';
  static const String deliveryTarget = 'December 12, 2026';

  static const List<String> allowedEmailDomains = <String>['.edu', '.edu.tr'];
  static const int minPasswordLength = 8;
  static const int mockOtpLength = 6;
  static const String defaultMockotpCode = '123456';

  static const int maxUploadFileSizeBytes = 20 * 1024 * 1024;
  static const double maxUploadFileSizeMB = 20.0;
  static const List<String> allowedImageExtensions = <String>[
    'jpg',
    'jpeg',
    'png',
  ];
  static const List<String> allowedPdfExtensions = <String>['pdf'];
  static const List<String> allAllowedExtensions = <String>[
    ...allowedImageExtensions,
    ...allowedPdfExtensions,
  ];

  static const int maxPdfPagesToProcess = 30;
  static const double pdfRenderScale = 2.0;

  static const String requiredLanguageCode = 'en';
  static const double minEnglishConfidence = 0.65;
  static const int minOcrTextCharacters = 20;

  static const String demoStudentAId = 'user_student_a';
  static const String demoStudentBId = 'user_student_b';

  static bool isBytesWithinLimit(int bytes) =>
      bytes > 0 && bytes <= maxUploadFileSizeBytes;
}
