import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../courses/domain/entities/course_entity.dart';
import '../../../courses/presentation/cubit/courses_cubit.dart';
import '../../../courses/presentation/widgets/add_course_bottom_sheet.dart';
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
  final _scrollController = ScrollController();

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
        backgroundColor: isError ? AppColors.errorRed : AppColors.accentSky,
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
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
      _showMessage(
        'Please enter a Note Title and Lecture Week before selecting a file.',
        isError: true,
      );
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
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

  Widget _buildHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
        ),
        border: Border(bottom: BorderSide(color: AppColors.dividerBorder)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.pageHorizontalPadding,
          18,
          AppDimensions.pageHorizontalPadding,
          16,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.uploadHeader,
                style: textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.45,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'On-Device ML Kit OCR & English Filter Gate',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: 18, color: AppColors.accentSky),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddCourseSheet() async {
    if (_isBusy || _cubit.state.currentDraft != null) return;

    final CourseEntity? createdCourse =
        await showModalBottomSheet<CourseEntity>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => const AddCourseBottomSheet(),
        );

    if (!mounted || createdCourse == null) return;

    await _cubit.initUploadForm();
    if (!mounted) return;

    _cubit.selectCourse(createdCourse);

    try {
      await context.read<CoursesCubit>().loadCourses();
    } catch (_) {
      // CoursesCubit may not be mounted in isolated widget tests.
    }

    if (!mounted) return;
    _showMessage('${createdCourse.code} added and selected.');
  }

  Widget _buildMetadataFields(NoteUploadState state, bool locked) {
    CourseEntity? selectedCourse;

    for (final course in state.availableCourses) {
      if (course.id == state.selectedCourse?.id) {
        selectedCourse = course;
        break;
      }
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        color: AppColors.cardSurface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.dividerBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: locked ? null : _openAddCourseSheet,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.accentSky,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text(
                    'Add Course',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<CourseEntity>(
                key: ValueKey(selectedCourse?.id),
                initialValue: selectedCourse,
                isExpanded: true,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                decoration: const InputDecoration(
                  labelText: 'Select University Course',
                  labelStyle: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  prefixIcon: Icon(Icons.school_outlined, size: 20),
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
              const SizedBox(height: 14),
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
                  prefixIcon: Icon(Icons.title_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 14),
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
                  prefixIcon: Icon(Icons.calendar_today_outlined, size: 19),
                ),
              ),
              if (state.currentDraft != null) ...[
                const SizedBox(height: 12),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.scaffoldBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.dividerBorder),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.lock_outline_rounded,
                            size: 15,
                            color: AppColors.textMuted,
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'To edit the note details, select Change File first.',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDemoSamples(bool disabled) {
    final textTheme = Theme.of(context).textTheme;
    final sampleButtonStyle = OutlinedButton.styleFrom(
      alignment: Alignment.centerLeft,
      backgroundColor: AppColors.scaffoldBackground,
      foregroundColor: AppColors.primaryNavy,
      minimumSize: const Size(double.infinity, 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
      side: const BorderSide(color: AppColors.dividerBorder),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        color: AppColors.cardSurface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.dividerBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppColors.accentSkySurface,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(color: const Color(0xFFBAE6FD)),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.science_outlined,
                        size: 17,
                        color: AppColors.accentSky,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Offline Evaluation Samples',
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Test the English-valid and non-English-blocked '
                'flows using simulated OCR samples.',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: sampleButtonStyle,
                onPressed: disabled
                    ? null
                    : () => _selectDemoSample(
                        isEnglishSample: true,
                        isPdfSample: true,
                      ),
                icon: const Icon(
                  Icons.picture_as_pdf_outlined,
                  size: 18,
                  color: Color(0xFF065F46),
                ),
                label: const Text('Test Sample 1: Valid English Lecture PDF'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: sampleButtonStyle,
                onPressed: disabled
                    ? null
                    : () => _selectDemoSample(
                        isEnglishSample: false,
                        isPdfSample: false,
                      ),
                icon: const Icon(
                  Icons.image_outlined,
                  size: 18,
                  color: Color(0xFF991B1B),
                ),
                label: const Text(
                  'Test Sample 2: Non-English (Turkish) Note '
                  '(Triggers Rule 3 Block)',
                ),
              ),
            ],
          ),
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
        padding: EdgeInsets.all(40),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.accentSky),
        ),
      );
    }

    if (user == null) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.pageHorizontalPadding),
        child: Card(
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          color: AppColors.cardSurface,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.dividerBorder),
          ),
          child: const Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Please sign in to upload lecture notes.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      );
    }

    if (state.availableCourses.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.pageHorizontalPadding),
        child: Card(
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          color: AppColors.cardSurface,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppColors.dividerBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  state.errorMessage ?? 'No university courses available.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                RotaPrimaryButton(
                  label: 'Retry',
                  onPressed: _isBusy ? null : _initializeForm,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final draft = state.currentDraft;

    if (draft != null && draft.ownerId != user.id) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.pageHorizontalPadding),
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

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.pageHorizontalPadding,
            18,
            AppDimensions.pageHorizontalPadding,
            28,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (busy) ...[
                  const ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      color: AppColors.accentSky,
                      backgroundColor: AppColors.elevatedSurface,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                _buildSectionTitle(
                  'Lecture Note Details',
                  Icons.tune_rounded,
                ),
                _buildMetadataFields(state, locked),
                const SizedBox(height: 20),
                _buildSectionTitle(
                  'Select File',
                  Icons.attach_file_rounded,
                ),
                AbsorbPointer(
                  absorbing: busy,
                  child: FileDropzonePicker(
                    selectedDraft: draft,
                    onPickCamera: () => _pickFile(FilePickSource.cameraImage),
                    onPickGallery: () =>
                        _pickFile(FilePickSource.galleryImage),
                    onPickDocument: () =>
                        _pickFile(FilePickSource.documentOrImageFile),
                    onClearSelection: busy ? null : _clearSelection,
                  ),
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.errorSurface,
                      border: Border.all(
                        color: AppColors.errorRed.withValues(alpha: 0.28),
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(13),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const ExcludeSemantics(
                            child: Icon(
                              Icons.error_outline_rounded,
                              size: 18,
                              color: Color(0xFF991B1B),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              state.errorMessage!,
                              style: const TextStyle(
                                color: Color(0xFF991B1B),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w500,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                _buildDemoSamples(busy || draft != null),
                const SizedBox(height: 22),
                RotaPrimaryButton(
                  label: 'Run On-Device OCR & Language Check',
                  icon: Icons.document_scanner_outlined,
                  onPressed: canStart ? _startOcrPipeline : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
      child: BlocConsumer<NoteUploadCubit, NoteUploadState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.currentDraft != current.currentDraft ||
            previous.noteTitle != current.noteTitle ||
            previous.weekLabel != current.weekLabel,
        listener: (context, state) {
          final latestState = _cubit.state;
          if (latestState.status == NoteUploadStepStatus.initial &&
              latestState.currentDraft == null) {
            if (_isNavigating || _isPicking) {
              setState(() {
                _isNavigating = false;
                _isPicking = false;
              });
            }
            _syncControllers(latestState);
          }
        },
        builder: (context, state) {
          return PopScope(
            canPop: !_isPicking && !_pipelineBusy(state),
            child: Scaffold(
              backgroundColor: AppColors.scaffoldBackground,
              body: SafeArea(
                child: Column(
                  children: [
                    _buildHeader(context),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        child: _buildContent(state),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}