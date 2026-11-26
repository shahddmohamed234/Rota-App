/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/pages/upload_note_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Main Tab 2 screen (`Upload`) where a student selects a university course,
 * enters the note title and lecture week, picks a Handwritten Image (`.jpg`,
 * `.jpeg`, `.png`) or `.pdf` file up to **20 MB** (or selects an offline
 * evaluation sample), and launches the On-Device OCR & English Filter pipeline.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/note_upload/domain/repositories/note_upload_repository.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_cubit.dart`
 * - `lib/features/note_upload/presentation/cubit/note_upload_state.dart`
 * - `lib/features/note_upload/presentation/widgets/file_dropzone_picker.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Validates file size (`<= 20 MB`) and
 *   format (`JPG, JPEG, PNG, PDF`) via `NoteUploadCubit`. Displays immediate
 *   error banner/SnackBar if a file > 20 MB or invalid format is chosen.
 * - Rule 3 (On-Device English Language Filter Gate): Includes quick demo sample
 *   presets ("Load Valid English PDF Sample" vs "Load Non-English Turkish Note
 *   Sample") so evaluators can test both the valid Split-View path and the
 *   blocked "Not Valid" path with 1 tap, alongside real device Camera/Gallery/PDF picking.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class UploadNotePage extends StatefulWidget`:
 *    - In `initState()`, calls `context.read<NoteUploadCubit>().initUploadForm()`.
 *    - Controllers: `_titleController`, `_weekController` (defaults to `'Week 5'`).
 * 2. UI Sections:
 *    - `RotaWaveHeader(title: AppStrings.uploadHeader, subtitle: 'On-Device ML Kit OCR & English Filter Gate')`
 *    - Course Selector Dropdown (`DropdownButtonFormField<CourseEntity>` bound to `state.availableCourses` and `cubit.selectCourse`).
 *    - Note Title & Week Label inputs (`TextFormField`).
 *    - `FileDropzonePicker` wired to `cubit.pickFile(source: FilePickSource.cameraImage / galleryImage / documentOrImageFile, ...)`.
 *    - Offline Evaluation Sample Presets Card:
 *      - Button 1: `"Test Sample 1: Valid English Lecture PDF (1.4 MB)"`
 *      - Button 2: `"Test Sample 2: Non-English (Turkish) Note (0.8 MB — Triggers Rule 3 Block)"`
 *    - Primary CTA: `RotaPrimaryButton(label: 'Run On-Device OCR & Language Check', onPressed: state.currentDraft != null ? _startOcrPipeline : null)` which navigates to `RouteNames.ocrProcessingPath`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `UploadNotePage` with course dropdown, metadata fields, `FileDropzonePicker`, and demo presets.
 * - [ ] Navigate to `RouteNames.ocrProcessingPath` when starting the OCR pipeline.
 * ============================================================================
 */
