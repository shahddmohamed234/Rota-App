class RotaAppException implements Exception {
  final String message;
  final String? code;

  const RotaAppException(this.message, {this.code});

  @override
  String toString() {
    final String codePart = code != null ? '[$code]' : '';
    return '$runtimeType$codePart: $message';
  }
}

class LocalCacheException extends RotaAppException {
  const LocalCacheException(super.message, {super.code = 'LOCAL_CACHE_ERROR'});
}

class AuthenticationException extends RotaAppException {
  const AuthenticationException(super.message, {super.code = 'AUTH_ERROR'});
}

class UnauthorizedEduDomaninException extends RotaAppException {
  const UnauthorizedEduDomaninException(
    super.message, {
    super.code = 'UNAUTHORIZED_EDU_DOMAIN',
  });
}

class InvalidOtpException extends RotaAppException {
  const InvalidOtpException(super.message, {super.code = 'INVALID_OTP'});
}

class FileSizeLimitExceededException extends RotaAppException {
  final int actualBytes;

  const FileSizeLimitExceededException(
    super.message, {
    required this.actualBytes,
    super.code = ' FILE_SIZE_LIMIT_EXCEEDED',
  });

  @override
  String toString() => '${super.toString()} (actualBytes: $actualBytes)';
}

class UnsupportedFileFormatException extends RotaAppException {
  final String extension;

  const UnsupportedFileFormatException(
    super.message, {
    required this.extension,
    super.code = 'UNSUPPORTED_FILE_FORMAT',
  });

  @override
  String toString() => '${super.toString()} (extension: $extension)';
}

class PdfenderException extends RotaAppException {
  const PdfenderException(super.message, {super.code = 'PDF_RENDER_ERROR'});
}

class OcrProcessingException extends RotaAppException {
  const OcrProcessingException(
    super.message, {
    super.code = 'OCR_PROCESSING_ERROR',
  });
}

class NonEnglishNoteException extends RotaAppException {
  final String detectedLanguageCode;
  final double confidence;

  const NonEnglishNoteException(
    super.message, {
    required this.detectedLanguageCode,
    required this.confidence,
    super.code = 'NON_ENGLISH_NOTE',
  });

  @override
  String toString() =>
      '${super.toString()} (detectedLanguageCode: $detectedLanguageCode, confidence: $confidence)';
}

class UnauthorizedObjectionApprovalException extends RotaAppException {
  const UnauthorizedObjectionApprovalException(
    super.message, {
    super.code = 'UNAUTHORIZED_OBJECTION_APPROVAL',
  });
}

class TextPatchException extends RotaAppException {
  const TextPatchException(super.message, {super.code = 'TEXT_PATCH_ERROR'});
}
