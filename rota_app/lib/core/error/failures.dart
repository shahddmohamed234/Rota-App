/*
 * ============================================================================
 * FILE: lib/core/error/failures.dart
 * OWNER: Developer 1 (Team Lead & Core Architecture)
 * PHASE: Phase 0 — Foundation
 * ============================================================================
 *
 * PURPOSE:
 * Defines immutable, value-comparable Domain-layer `Failure` classes (plus a
 * lightweight `Either<L, R>` / `Result` functional union if `dartz`/`fpdart` is
 * not installed in `pubspec.yaml`) returned by all `Repository` interfaces and
 * `UseCase` classes to the `Cubit` state management layer.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `package:equatable/equatable.dart` (or pure Dart value equality)
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 5 (Clean Layer Isolation): Domain and Presentation layers communicate
 *   errors exclusively through `Failure` subclasses without leaking Hive or
 *   platform exceptions.
 * - Rules 1–4: Dedicated failure subclasses for `.edu` domain rejection, 20 MB
 *   file size violations, non-English note blocking, and unauthorized objection
 *   review attempts.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Provide a clean functional result wrapper `sealed class Either<L, R>` (with
 *    `final class Left<L, R> extends Either<L, R>` and `final class Right<L, R> extends Either<L, R>`,
 *    plus `T fold<T>(T Function(L left) onLeft, T Function(R right) onRight)`,
 *    `bool get isLeft`, `bool get isRight`) OR re-export `Either` so all Domain
 *    repositories and usecases have a rock-solid `Either<Failure, T>` contract.
 * 2. Define `abstract class Failure extends Equatable`:
 *    - `final String message;`
 *    - `final String? code;`
 *    - `const Failure(this.message, {this.code});`
 *    - `@override List<Object?> get props => [message, code];`
 * 3. Define concrete `Failure` subclasses:
 *    - `class LocalStorageFailure extends Failure` (Hive / SharedPreferences failure)
 *    - `class AuthFailure extends Failure` (Wrong password, account not found, duplicate email)
 *    - `class EduDomainGateFailure extends Failure` (Rule 1: non-`.edu`/`.edu.tr` email rejected)
 *    - `class FileSizeExceededFailure extends Failure` (Rule 2: file > 20 MB)
 *    - `class UnsupportedFileFormatFailure extends Failure` (Rule 2: not JPG/PNG/PDF)
 *    - `class PdfConversionFailure extends Failure` (Rule 2: `pdfx` page rendering failed)
 *    - `class OcrExtractionFailure extends Failure` (ML Kit text recognition failed)
 *    - `class NonEnglishLanguageFailure extends Failure` (Rule 3: holds `final String detectedLanguage;`)
 *    - `class ObjectionPermissionFailure extends Failure` (Rule 4: only Note Owner can approve/reject)
 *    - `class NotePatchFailure extends Failure` (Rule 4: failed to patch note OCR text)
 *    - `class ValidationFailure extends Failure` (General form/input validation failure)
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Define `Either<L, R>`, `Left<L, R>`, and `Right<L, R>` with `.fold(...)` method.
 * - [ ] Define `Failure` base class extending `Equatable`.
 * - [ ] Implement all 11 domain-specific `Failure` subclasses for Rules 1–5.
 * ============================================================================
 */
