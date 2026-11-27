import 'package:equatable/equatable.dart';

sealed class Either<L, R> extends Equatable {
  const Either();

  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;

  L? get leftOrNull => switch (this) {
    Left<L, R>(value: final L left) => left,
    Right<L, R>() => null,
  };

  R? get rightOrNull => switch (this) {
    Left<L, R>() => null,
    Right<L, R>(value: final R right) => right,
  };

  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    return switch (this) {
      Left<L, R>(value: final L left) => onLeft(left),
      Right<L, R>(value: final R right) => onRight(right),
    };
  }
}

final class Left<L, R> extends Either<L, R> {
  final L value;

  const Left(this.value);

  @override
  List<Object?> get props => <Object?>[value];
}

final class Right<L, R> extends Either<L, R> {
  final R value;

  const Right(this.value);

  @override
  List<Object?> get props => <Object?>[value];
}

abstract class Failure extends Equatable {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  List<Object?> get props => <Object?>[message, code];
}

class LocalStorageFailure extends Failure {
  const LocalStorageFailure(
    super.message, {
    super.code = 'LOCAL_STORAGE_FAİLURE',
  });
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code = 'AUTH_FAILURE'});
}

class EduDomainGateFailure extends Failure {
  const EduDomainGateFailure(
    super.message, {
    super.code = 'EDU_DOMAIN_GATE_FAILURE',
  });
}

class FileSizeExceededFailure extends Failure {
  const FileSizeExceededFailure(
    super.message, {
    super.code = 'FILE_SIZE_EXCEEDED',
  });
}

class UnsupportedFileFormatFailure extends Failure {
  const UnsupportedFileFormatFailure(
    super.message, {
    super.code = 'UNSUPPORTED_FILE_FORMAT',
  });
}

class PdfConversionFailure extends Failure {
  const PdfConversionFailure(
    super.message, {
    super.code = 'PDF_CONVERSION_FAILURE',
  });
}

class OcrExtractionFailure extends Failure {
  const OcrExtractionFailure(
    super.message, {
    super.code = 'OCR_EXTRACTION_FAILURE',
  });
}

class NonEnglishLanguageFailure extends Failure {
  final String detectedLanguage;

  const NonEnglishLanguageFailure(
    super.message, {
    required this.detectedLanguage,
    super.code = 'NON_ENGLISH_LANGUAGE',
  });

  @override
  List<Object?> get props => <Object?>[...super.props, detectedLanguage];
}

class ObjectionPermissionFailure extends Failure {
  const ObjectionPermissionFailure(
    super.message, {
    super.code = 'OBJECTION_PERMISSION_FAILURE',
  });
}

class NotePatchFailure extends Failure {
  const NotePatchFailure(super.message, {super.code = 'NOTE_PATCH_FAILURE'});
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code = 'VALIDATION_FAILURE'});
}
