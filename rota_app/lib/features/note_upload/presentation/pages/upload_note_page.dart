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
 * - [x] Implement `UploadNotePage` with course dropdown, metadata fields, `FileDropzonePicker`, and demo presets.
 * - [x] Navigate to `RouteNames.ocrProcessingPath` when starting the OCR pipeline.
 * ============================================================================
 */

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../courses/domain/entities/course_entity.dart';
import '../../domain/repositories/note_upload_repository.dart';
import '../cubit/note_upload_cubit.dart';
import '../cubit/note_upload_state.dart';
import '../widgets/file_dropzone_picker.dart';

/// Main Tab 2 screen allowing students to select a course, enter metadata,
/// pick a handwritten image or PDF (<= 20 MB), and launch on-device OCR.
class UploadNotePage extends StatefulWidget {
  const UploadNotePage({super.key});

  @override
  State<UploadNotePage> createState() => _UploadNotePageState();
}

class _UploadNotePageState extends State<UploadNotePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _weekController = TextEditingController(
    text: 'Week 5',
  );

  @override
  void initState() {
    super.initState();
    final NoteUploadCubit cubit = context.read<NoteUploadCubit>();
    unawaited(cubit.initUploadForm());
    cubit.updateMetadata(weekLabel: _weekController.text);
  }

  Future<void> _pickFile(FilePickSource source) async {
    final UserEntity? user = context.read<AuthCubit>().state.currentUser;
    if (user == null) {
      return;
    }
    await context.read<NoteUploadCubit>().pickFile(
      source: source,
      ownerId: user.id,
      ownerName: user.fullName,
      ownerEmail: user.email,
    );
  }

  void _selectDemoSample({
    required bool isEnglishSample,
    required bool isPdfSample,
  }) {
    final UserEntity? user = context.read<AuthCubit>().state.currentUser;
    if (user == null) {
      return;
    }
    final NoteUploadCubit cubit = context.read<NoteUploadCubit>();
    cubit.selectDemoSampleFile(
      isEnglishSample: isEnglishSample,
      isPdfSample: isPdfSample,
      ownerId: user.id,
      ownerName: user.fullName,
      ownerEmail: user.email,
    );
    if (_titleController.text.trim().isEmpty &&
        cubit.state.noteTitle.trim().isNotEmpty) {
      _titleController.text = cubit.state.noteTitle;
    }
  }

  Future<void> _startOcrPipeline() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final NoteUploadCubit cubit = context.read<NoteUploadCubit>();
    unawaited(cubit.runOcrAndLanguageGate());
    await context.push(RouteNames.ocrProcessingPath);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _weekController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteUploadCubit, NoteUploadState>(
      listenWhen: (NoteUploadState previous, NoteUploadState current) =>
          current.status == NoteUploadStepStatus.error &&
          current.errorMessage != null &&
          current.errorMessage != previous.errorMessage,
      listener: (BuildContext context, NoteUploadState state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage!)),
        );
      },
      builder: (BuildContext context, NoteUploadState state) {
        final NoteUploadCubit cubit = context.read<NoteUploadCubit>();

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const RotaWaveHeader(
                    title: AppStrings.uploadHeader,
                    subtitle: 'On-Device ML Kit OCR & English Filter Gate',
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppDimensions.spaceMD),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          DropdownButtonFormField<CourseEntity>(
                            key: ValueKey<String?>(state.selectedCourse?.id),
                            initialValue:
                                state.availableCourses.contains(
                                  state.selectedCourse,
                                )
                                ? state.selectedCourse
                                : null,
                            decoration: const InputDecoration(
                              labelText: 'Course',
                              prefixIcon: Icon(Icons.menu_book_outlined),
                            ),
                            items: state.availableCourses
                                .map(
                                  (CourseEntity course) =>
                                      DropdownMenuItem<CourseEntity>(
                                        value: course,
                                        child: Text(
                                          '${course.code} — ${course.title}',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                )
                                .toList(),
                            onChanged: (CourseEntity? course) {
                              if (course != null) {
                                cubit.selectCourse(course);
                              }
                            },
                            validator: (CourseEntity? value) =>
                                value == null ? 'Please select a course.' : null,
                          ),
                          const SizedBox(height: AppDimensions.spaceSM),
                          TextFormField(
                            controller: _titleController,
                            decoration: const InputDecoration(
                              labelText: 'Note Title',
                              hintText: 'e.g., Lecture 5: Process Scheduling',
                              prefixIcon: Icon(Icons.title_rounded),
                            ),
                            onChanged: (String value) =>
                                cubit.updateMetadata(title: value),
                            validator: (String? value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Note title is required.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppDimensions.spaceSM),
                          TextFormField(
                            controller: _weekController,
                            decoration: const InputDecoration(
                              labelText: 'Week Label',
                              hintText: 'e.g., Week 5',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                            ),
                            onChanged: (String value) =>
                                cubit.updateMetadata(weekLabel: value),
                            validator: (String? value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Week label is required.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: AppDimensions.spaceMD),
                          FileDropzonePicker(
                            selectedDraft: state.currentDraft,
                            onPickCamera: () =>
                                _pickFile(FilePickSource.cameraImage),
                            onPickGallery: () =>
                                _pickFile(FilePickSource.galleryImage),
                            onPickDocument: () =>
                                _pickFile(FilePickSource.documentOrImageFile),
                            onClearSelection: cubit.changeFile,
                          ),
                          const SizedBox(height: AppDimensions.spaceMD),
                          Card(
                            color: AppColors.cardSurface,
                            margin: EdgeInsets.zero,
                            child: Padding(
                              padding: const EdgeInsets.all(
                                AppDimensions.spaceMD,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Text(
                                    'Offline Evaluation Sample Presets',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(
                                          color: AppColors.primaryNavy,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: AppDimensions.spaceXS),
                                  OutlinedButton(
                                    onPressed: () => _selectDemoSample(
                                      isEnglishSample: true,
                                      isPdfSample: true,
                                    ),
                                    child: const Text(
                                      'Test Sample 1: Valid English Lecture PDF (1.4 MB)',
                                    ),
                                  ),
                                  const SizedBox(height: AppDimensions.spaceXS),
                                  OutlinedButton(
                                    onPressed: () => _selectDemoSample(
                                      isEnglishSample: false,
                                      isPdfSample: false,
                                    ),
                                    child: const Text(
                                      'Test Sample 2: Non-English (Turkish) Note (0.8 MB — Triggers Rule 3 Block)',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppDimensions.spaceLG),
                          RotaPrimaryButton(
                            label: 'Run On-Device OCR & Language Check',
                            icon: Icons.document_scanner_outlined,
                            onPressed: state.currentDraft != null
                                ? _startOcrPipeline
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
