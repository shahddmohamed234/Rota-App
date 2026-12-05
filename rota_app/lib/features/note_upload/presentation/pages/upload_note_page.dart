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

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../courses/domain/entities/course_entity.dart';
import '../../domain/entities/upload_draft_entity.dart';
import '../../domain/repositories/note_upload_repository.dart';
import '../cubit/note_upload_cubit.dart';
import '../cubit/note_upload_state.dart';
import '../widgets/file_dropzone_picker.dart';

class UploadNotePage extends StatefulWidget {
  const UploadNotePage({super.key});

  @override
  State<UploadNotePage> createState() => _UploadNotePageState();
}

class _UploadNotePageState extends State<UploadNotePage> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _weekController = TextEditingController(text: 'Week 5');

  bool _isLoading = true;
  bool _isPicking = false;
  bool _isNavigating = false;
  String? _formUserId;

  NoteUploadCubit get _cubit => context.read<NoteUploadCubit>();

  String? get _currentUserId => context.read<AuthCubit>().state.currentUser?.id;

  bool _pipelineBusy(NoteUploadState state) {
    return state.status == NoteUploadStepStatus.processingOcr ||
        state.status == NoteUploadStepStatus.publishing;
  }

  bool get _isBusy =>
      _isLoading ||
      _isPicking ||
      _isNavigating ||
      _pipelineBusy(_cubit.state) ||
      context.read<AuthCubit>().state.isLoading;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initializeForm();
      }
    });
  }

  void _syncControllers(NoteUploadState state) {
    if (_titleController.text != state.noteTitle) {
      _titleController.text = state.noteTitle;
    }

    if (_weekController.text != state.weekLabel) {
      _weekController.text = state.weekLabel;
    }
  }

  Future<void> _initializeForm() async {
    if (!mounted || _isPicking || _pipelineBusy(_cubit.state)) {
      return;
    }

    final cubit = _cubit;
    final userId = _currentUserId;

    setState(() {
      _isLoading = true;
    });

    try {
      final draft = cubit.state.currentDraft;

      if (draft != null && draft.ownerId != userId) {
        cubit.resetForAnotherNote();
      }

      if (cubit.state.status == NoteUploadStepStatus.publishSuccess) {
        cubit.resetForAnotherNote();
      }

      await cubit.initUploadForm();

      if (!mounted) return;

      if (_currentUserId != userId) {
        _formUserId = null;
        return;
      }

      _formUserId = userId;

      final currentDraft = cubit.state.currentDraft;

      if (currentDraft != null) {
        cubit.updateMetadata(
          title: currentDraft.title,
          weekLabel: currentDraft.weekLabel,
        );
      } else if (cubit.state.noteTitle.isEmpty &&
          cubit.state.weekLabel == 'Week 1') {
        cubit.updateMetadata(weekLabel: 'Week 5');
      }

      _syncControllers(cubit.state);
    } catch (_) {
      if (mounted) {
        _showMessage('Unable to load the upload form.', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        if (_currentUserId != userId) {
          await _initializeForm();
        }
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();

    messenger.showSnackBar(
      SnackBar(
        backgroundColor: isError
            ? AppColors.errorRed
            : AppColors.accentTurquoise,
        content: Text(
          message,
          style: TextStyle(
            color: isError ? Colors.white : AppColors.primaryNavy,
          ),
        ),
      ),
    );
  }

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }

    return null;
  }

  bool _prepareMetadata({bool isDemo = false}) {
    if (_isBusy ||
        _currentUserId == null ||
        _formUserId != _currentUserId ||
        _cubit.state.currentDraft != null) {
      return false;
    }

    final state = _cubit.state;

    if (state.selectedCourse == null ||
        !state.availableCourses.any(
          (course) => course.id == state.selectedCourse?.id,
        )) {
      _showMessage('Please select a course first.', isError: true);
      return false;
    }

    if (!isDemo && !(_formKey.currentState?.validate() ?? false)) {
      return false;
    }

    FocusScope.of(context).unfocus();

    _cubit.updateMetadata(
      title: _titleController.text.trim(),
      weekLabel: _weekController.text.trim(),
    );

    return true;
  }

  bool _isValidDraft(UploadDraftEntity draft) {
    return draft.fileSizeBytes > 0 &&
        Validators.isFileSizeValid(draft.fileSizeBytes) &&
        Validators.isFileExtensionValid(draft.fileName) &&
        draft.filePath.trim().isNotEmpty;
  }

  void _clearDraftPreservingMetadata() {
    final cubit = _cubit;
    final title = _titleController.text.trim();
    final week = _weekController.text.trim();

    // Temporary compatibility solution until Developer 5's
    // changeFile() method is merged into main.
    cubit.resetForAnotherNote();

    cubit.updateMetadata(title: title, weekLabel: week);
  }

  void _clearSelection() {
    if (_isBusy || _formUserId != _currentUserId) return;

    _clearDraftPreservingMetadata();
  }

  Future<void> _pickFile(FilePickSource source) async {
    if (!_prepareMetadata()) return;

    final user = context.read<AuthCubit>().state.currentUser;

    if (user == null) return;

    final cubit = _cubit;

    setState(() {
      _isPicking = true;
    });

    try {
      await cubit.pickFile(
        source: source,
        ownerId: user.id,
        ownerName: user.fullName,
        ownerEmail: user.email,
      );

      if (!mounted) return;

      if (_currentUserId != user.id) {
        cubit.resetForAnotherNote();
        return;
      }

      final state = cubit.state;

      if (state.errorMessage != null) {
        _showMessage(state.errorMessage!, isError: true);
        return;
      }

      final draft = state.currentDraft;

      if (draft != null) {
        if (!_isValidDraft(draft) || draft.ownerId != user.id) {
          _clearDraftPreservingMetadata();

          _showMessage('The selected file is invalid.', isError: true);

          return;
        }

        _syncControllers(state);
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Unable to select the file.', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPicking = false;
        });

        if (_formUserId != _currentUserId) {
          await _initializeForm();
        }
      }
    }
  }

  void _selectDemoSample({
    required bool isEnglishSample,
    required bool isPdfSample,
  }) {
    if (!_prepareMetadata(isDemo: true)) return;

    final user = context.read<AuthCubit>().state.currentUser;

    if (user == null) return;

    final cubit = _cubit;

    cubit.selectDemoSampleFile(
      isEnglishSample: isEnglishSample,
      isPdfSample: isPdfSample,
      ownerId: user.id,
      ownerName: user.fullName,
      ownerEmail: user.email,
    );

    final draft = cubit.state.currentDraft;

    if (draft == null || draft.ownerId != user.id || !_isValidDraft(draft)) {
      _clearDraftPreservingMetadata();

      _showMessage('Unable to load the evaluation sample.', isError: true);

      return;
    }

    cubit.updateMetadata(title: draft.title, weekLabel: draft.weekLabel);

    _syncControllers(cubit.state);
  }

  Future<void> _startOcrPipeline() async {
    if (_isBusy || _currentUserId == null || _formUserId != _currentUserId) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final cubit = _cubit;
    final state = cubit.state;
    final draft = state.currentDraft;
    final course = state.selectedCourse;

    if (draft == null || course == null) return;

    if (!_isValidDraft(draft) ||
        draft.ownerId != _currentUserId ||
        draft.courseId != course.id ||
        draft.courseCode != course.code ||
        draft.title != _titleController.text.trim() ||
        draft.weekLabel != _weekController.text.trim() ||
        draft.title != state.noteTitle.trim() ||
        draft.weekLabel != state.weekLabel.trim()) {
      _showMessage(
        'File details have changed. Please change the file and try again.',
        isError: true,
      );

      return;
    }

    if (state.status != NoteUploadStepStatus.fileSelected &&
        state.status != NoteUploadStepStatus.error) {
      _showMessage(
        'Please change the file before starting a new OCR check.',
        isError: true,
      );

      return;
    }

    if (state.pipelineResult != null) {
      _showMessage(
        'Please change the file to start a new OCR check.',
        isError: true,
      );

      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isNavigating = true;
    });

    try {
      await context.push(RouteNames.ocrProcessingPath);
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });

        if (_formUserId != _currentUserId) {
          await _initializeForm();
        } else {
          _syncControllers(cubit.state);
        }
      }
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.primaryNavy,
        ),
      ),
    );
  }

  Widget _buildMetadataFields(NoteUploadState state, bool locked) {
    CourseEntity? selectedCourse;

    for (final course in state.availableCourses) {
      if (course.id == state.selectedCourse?.id) {
        selectedCourse = course;
        break;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<CourseEntity>(
          key: ValueKey(selectedCourse?.id),
          initialValue: selectedCourse,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Select University Course',
            prefixIcon: Icon(Icons.school_outlined),
            border: OutlineInputBorder(),
          ),
          items: state.availableCourses.map((course) {
            return DropdownMenuItem<CourseEntity>(
              value: course,
              child: Text(
                '${course.code} - ${course.title}',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          validator: (value) =>
              value == null ? 'Please select a course.' : null,
          onChanged: locked
              ? null
              : (course) {
                  if (course != null && !_isBusy) {
                    _cubit.selectCourse(course);
                  }
                },
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _titleController,
          readOnly: locked,
          validator: _validateRequired,
          onChanged: (value) {
            if (!locked) {
              _cubit.updateMetadata(title: value);
            }
          },
          decoration: const InputDecoration(
            labelText: 'Note Title',
            prefixIcon: Icon(Icons.title),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _weekController,
          readOnly: locked,
          validator: _validateRequired,
          onChanged: (value) {
            if (!locked) {
              _cubit.updateMetadata(weekLabel: value);
            }
          },
          decoration: const InputDecoration(
            labelText: 'Lecture Week',
            prefixIcon: Icon(Icons.calendar_today_outlined),
            border: OutlineInputBorder(),
          ),
        ),
        if (state.currentDraft != null) ...[
          const SizedBox(height: 8),
          const Text(
            'To edit the note details, select Change File first.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _buildDemoSamples(bool disabled) {
    return Card(
      color: AppColors.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Offline Evaluation Samples',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Test the English-valid and non-English-blocked '
              'flows using simulated OCR samples.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: disabled
                  ? null
                  : () => _selectDemoSample(
                      isEnglishSample: true,
                      isPdfSample: true,
                    ),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: const Text('Test Sample 1: Valid English Lecture PDF'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: disabled
                  ? null
                  : () => _selectDemoSample(
                      isEnglishSample: false,
                      isPdfSample: false,
                    ),
              icon: const Icon(Icons.image_outlined),
              label: const Text(
                'Test Sample 2: Non-English (Turkish) Note '
                '(Triggers Rule 3 Block)',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(NoteUploadState state) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState.currentUser;

    if (_isLoading ||
        authState.isLoading ||
        (user != null && _formUserId != user.id)) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (user == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Please sign in to upload lecture notes.'),
      );
    }

    if (state.availableCourses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              state.errorMessage ?? 'No university courses available.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            RotaPrimaryButton(
              label: 'Retry',
              onPressed: _isBusy ? null : _initializeForm,
            ),
          ],
        ),
      );
    }

    final draft = state.currentDraft;

    if (draft != null && draft.ownerId != user.id) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: RotaPrimaryButton(
          label: 'Reset Upload Form',
          onPressed: _isBusy ? null : _initializeForm,
        ),
      );
    }

    final busy = _isBusy;
    final locked = busy || draft != null;

    final canStart =
        !busy &&
        draft != null &&
        _isValidDraft(draft) &&
        state.pipelineResult == null &&
        (state.status == NoteUploadStepStatus.fileSelected ||
            state.status == NoteUploadStepStatus.error);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (busy) const LinearProgressIndicator(),
            _buildSectionTitle('Lecture Note Details'),
            _buildMetadataFields(state, locked),
            _buildSectionTitle('Select File'),
            AbsorbPointer(
              absorbing: busy,
              child: FileDropzonePicker(
                selectedDraft: draft,
                onPickCamera: () => _pickFile(FilePickSource.cameraImage),
                onPickGallery: () => _pickFile(FilePickSource.galleryImage),
                onPickDocument: () =>
                    _pickFile(FilePickSource.documentOrImageFile),
                onClearSelection: busy ? null : _clearSelection,
              ),
            ),
            if (state.errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.errorRed),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  state.errorMessage!,
                  style: const TextStyle(color: AppColors.errorRed),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _buildDemoSamples(busy || draft != null),
            const SizedBox(height: 24),
            RotaPrimaryButton(
              label: 'Run On-Device OCR & Language Check',
              onPressed: canStart ? _startOcrPipeline : null,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _weekController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.currentUser?.id != current.currentUser?.id,
      listener: (context, state) {
        _formUserId = null;

        if (!_isPicking && !_isNavigating && !_isLoading) {
          _initializeForm();
        }
      },
      child: BlocBuilder<NoteUploadCubit, NoteUploadState>(
        builder: (context, state) {
          return PopScope(
            canPop: !_isPicking && !_pipelineBusy(state),
            child: Scaffold(
              backgroundColor: AppColors.scaffoldBackground,
              body: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const RotaWaveHeader(
                        title: AppStrings.uploadHeader,
                        subtitle: 'On-Device ML Kit OCR & English Filter Gate',
                      ),
                      _buildContent(state),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

