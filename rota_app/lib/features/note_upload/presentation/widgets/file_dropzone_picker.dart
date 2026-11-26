/*
 * ============================================================================
 * FILE: lib/features/note_upload/presentation/widgets/file_dropzone_picker.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the dashed/rounded file dropzone card on `UploadNotePage` offering
 * 3 input sources (`Camera Handwritten Photo`, `Gallery Image`, `Browse PDF / Image File`)
 * while displaying the strict **20 MB cap** and supported formats (`.jpg`, `.jpeg`, `.png`, `.pdf`),
 * plus a preview of the currently selected `UploadDraftEntity`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/constants/app_strings.dart`
 * - `lib/features/note_upload/domain/entities/upload_draft_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 (Dual File Format & 20 MB Cap): Clearly communicates the allowed
 *   formats (`JPG, JPEG, PNG, PDF`) and `20 MB` maximum limit, and displays the
 *   selected file's exact size in MB and `NoteFileType` badge.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class FileDropzonePicker extends StatelessWidget`:
 *    - Properties:
 *      - `final UploadDraftEntity? selectedDraft;`
 *      - `final VoidCallback onPickCamera;`
 *      - `final VoidCallback onPickGallery;`
 *      - `final VoidCallback onPickDocument;`
 *      - `final VoidCallback? onClearSelection;`
 * 2. Layout:
 *    - Rounded container (`AppDimensions.radiusLG`) with Turquoise border and
 *      `AppColors.accentTurquoiseSurface.withValues(alpha: 0.35)` background.
 *    - When `selectedDraft == null`:
 *      - Shows upload icon, `"Select Lecture Note Source"`, `AppStrings.dropzoneSubtitle` (`"Handwritten Images (.jpg, .png) or .pdf up to 20 MB"`), and 3 action buttons (`Camera`, `Gallery`, `PDF / File`).
 *    - When `selectedDraft != null`:
 *      - Shows selected file card with PDF/Image icon, `selectedDraft!.fileName`, `"${selectedDraft!.fileSizeMB.toStringAsFixed(2)} MB / 20.00 MB Max"`, green `"Size & Format Valid"` chip, and `"Change File"` button.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `FileDropzonePicker` supporting empty picker state and selected `UploadDraftEntity` state.
 * ============================================================================
 */
