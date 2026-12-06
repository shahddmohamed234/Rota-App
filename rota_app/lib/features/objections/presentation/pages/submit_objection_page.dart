/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/pages/submit_objection_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Form screen where a student selects or types an erroneous OCR snippet from a
 * published lecture note (`noteId`), enters the proposed text correction and an
 * optional explanation, previews the live before/after diff via
 * `TextDiffPreviewBox`, and submits the objection (`In Review`).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/utils/validators.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/objections/presentation/cubit/objections_cubit.dart`
 * - `lib/features/objections/presentation/cubit/objections_state.dart`
 * - `lib/features/objections/presentation/widgets/text_diff_previes_box.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections):
 *   - Verifies via `Validators.validateErroneousSnippet` that the flagged
 *     snippet actually exists inside `targetNote.ocrText`.
 *   - Verifies via `Validators.validateProposedCorrection` that the replacement
 *     text is non-empty and differs from the erroneous snippet.
 *   - Creates the objection with status `ObjectionStatus.inReview` awaiting
 *     approval by `targetNote.ownerName`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SubmitObjectionPage extends StatefulWidget`:
 *    - Properties:
 *      - `final String noteId;`
 *      - `final String? initialErroneousSnippet;` (passed when user highlights text in `NoteSplitReaderView`)
 *    - In `initState()`, calls `context.read<ObjectionsCubit>().loadNoteForNewObjection(widget.noteId)`.
 *    - Controllers: `_erroneousController`, `_correctionController`, `_explanationController`.
 * 2. UI Sections:
 *    - `RotaWaveHeader(title: 'Submit OCR Objection', subtitle: 'Propose a correction for an OCR recognition error', showBackButton: true)`
 *    - Reference Note Card: shows `targetNote.courseCode`, `targetNote.title`, `"Note Owner: ${targetNote.ownerName}"`, and a selectable box of `targetNote.ocrText` where tapping/selecting text populates `_erroneousController`.
 *    - Form Inputs:
 *      - Erroneous OCR Snippet (`TextFormField` validated with `Validators.validateErroneousSnippet(val, fullNoteOcrText: targetNote.ocrText)`).
 *      - Proposed Correction (`TextFormField` validated with `Validators.validateProposedCorrection(val, erroneousSnippet: _erroneousController.text)`).
 *      - Explanation (`TextFormField`, optional).
 *    - Live `TextDiffPreviewBox` updating as the student types.
 *    - `RotaPrimaryButton(label: 'Submit Objection (In Review)', onPressed: _onSubmit)` calling `objectionsCubit.submitObjection(...)`.
 * 3. `BlocListener<ObjectionsCubit, ObjectionsState>`:
 *    - When `state.status == ObjectionsCubitStatus.submitSuccess`, navigates to `RouteNames.objectionConfirmationPath`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `SubmitObjectionPage` with snippet validation against `targetNote.ocrText` and live `TextDiffPreviewBox`.
 * - [ ] Navigate to `RouteNames.objectionConfirmationPath` on `submitSuccess`.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../cubit/objections_cubit.dart';
import '../cubit/objections_state.dart';
import '../widgets/text_diff_previes_box.dart';

class SubmitObjectionPage extends StatefulWidget {
  final String noteId;
  final String? initialErroneousSnippet;

  const SubmitObjectionPage({
    super.key,
    required this.noteId,
    this.initialErroneousSnippet,
  });

  @override
  State<SubmitObjectionPage> createState() => _SubmitObjectionPageState();
}

class _SubmitObjectionPageState extends State<SubmitObjectionPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _erroneousController;
  final _correctionController = TextEditingController();
  final _explanationController = TextEditingController();

  bool _isLoading = false;
  bool _isSubmitting = false;
  bool _hasLoaded = false;
  bool _hasNavigated = false;

  String? _formUserId;
  String? _submittingUserId;

  @override
  void initState() {
    super.initState();

    _erroneousController = TextEditingController(
      text: widget.initialErroneousSnippet?.trim() ?? '',
    );

    _formUserId = context.read<AuthCubit>().state.currentUser?.id;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadTargetNote();
      }
    });
  }

  bool _isActionInProgress(ObjectionsState state) {
    return state.status == ObjectionsCubitStatus.submitting ||
        state.status == ObjectionsCubitStatus.reviewing;
  }

  Future<void> _loadTargetNote() async {
    if (!mounted || _isLoading || _isSubmitting) {
      return;
    }

    final cubit = context.read<ObjectionsCubit>();

    if (_isActionInProgress(cubit.state)) {
      return;
    }

    setState(() {
      _isLoading = true;
      _hasLoaded = false;
    });

    try {
      await cubit.loadNoteForNewObjection(widget.noteId);

      if (!mounted) return;

      _hasLoaded =
          cubit.state.status == ObjectionsCubitStatus.loaded &&
          cubit.state.targetNote?.id == widget.noteId;
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _onSubmit() async {
    if (!mounted ||
        _isSubmitting ||
        _isLoading ||
        !_hasLoaded ||
        _hasNavigated) {
      return;
    }

    final cubit = context.read<ObjectionsCubit>();
    final state = cubit.state;
    final note = state.targetNote;
    final user = context.read<AuthCubit>().state.currentUser;

    if (_isActionInProgress(state) ||
        state.status == ObjectionsCubitStatus.loading ||
        note == null ||
        note.id != widget.noteId ||
        user == null ||
        user.id != _formUserId ||
        note.isOwnedBy(user.id)) {
      return;
    }

    if (_formKey.currentState?.validate() != true) {
      return;
    }

    FocusScope.of(context).unfocus();

    final explanation = _explanationController.text.trim();

    setState(() {
      _isSubmitting = true;
      _submittingUserId = user.id;
    });

    try {
      await cubit.submitObjection(
        noteId: note.id,
        submitterId: user.id,
        submitterName: user.fullName,
        submitterEmail: user.email,
        erroneousSnippet: _erroneousController.text.trim(),
        proposedCorrection: _correctionController.text.trim(),
        explanation: explanation.isEmpty ? null : explanation,
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _handleState(ObjectionsState state) {
    if (!mounted ||
        !_isSubmitting ||
        _hasNavigated ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    if (user == null || user.id != _submittingUserId) {
      return;
    }

    final objection = state.selectedObjection;

    if (state.status == ObjectionsCubitStatus.submitSuccess &&
        objection != null &&
        objection.noteId == widget.noteId &&
        objection.submitterId == user.id &&
        objection.status == ObjectionStatus.inReview) {
      _hasNavigated = true;

      context.pushReplacement(RouteNames.objectionConfirmationPath);
    } else if (state.status == ObjectionsCubitStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.errorRed,
          content: Text(
            state.errorMessage ?? 'Unable to submit the objection.',
          ),
        ),
      );
    }
  }

  Widget _buildReferenceNote(NoteEntity note, bool disabled) {
    return Card(
      color: AppColors.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Reference Note',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 12),
            Text('${note.courseCode} - ${note.title}'),
            const SizedBox(height: 6),
            Text('Note Owner: ${note.ownerName}'),
            const SizedBox(height: 12),
            const Text(
              'Select the erroneous text below:',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.elevatedSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(
                note.ocrText,
                onSelectionChanged: (selection, cause) {
                  if (disabled || _isSubmitting || !mounted) {
                    return;
                  }

                  if (selection.isValid &&
                      !selection.isCollapsed &&
                      selection.start >= 0 &&
                      selection.end <= note.ocrText.length) {
                    final selectedText = note.ocrText
                        .substring(selection.start, selection.end)
                        .trim();

                    if (selectedText.isNotEmpty &&
                        selectedText != _erroneousController.text) {
                      setState(() {
                        _erroneousController.text = selectedText;
                      });
                    }
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(NoteEntity note, bool disabled) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildReferenceNote(note, disabled),
          const SizedBox(height: 16),
          Card(
            color: AppColors.cardSurface,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextFormField(
                    controller: _erroneousController,
                    enabled: !disabled,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Erroneous OCR Snippet',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => Validators.validateErroneousSnippet(
                      value,
                      fullNoteOcrText: note.ocrText,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _correctionController,
                    enabled: !disabled,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Proposed Correction',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => Validators.validateProposedCorrection(
                      value,
                      erroneousSnippet: _erroneousController.text,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _explanationController,
                    enabled: !disabled,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Explanation (Optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextDiffPreviewBox(
            fullNoteOcrText: note.ocrText,
            erroneousSnippet: _erroneousController.text.trim(),
            proposedCorrection: _correctionController.text.trim(),
            isAlreadyPatched: false,
            matchingMode: TextDiffMatchingMode.exact,
          ),
          const SizedBox(height: 16),
          Text(
            'The proposed correction requires approval '
            'from ${note.ownerName}, the Note Owner.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          RotaPrimaryButton(
            label: 'Submit Objection (In Review)',
            icon: Icons.send_outlined,
            isLoading: _isSubmitting,
            onPressed: disabled ? null : _onSubmit,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(ObjectionsState state) {
    final user = context.watch<AuthCubit>().state.currentUser;

    if (user == null || user.id != _formUserId) {
      return const EmptyStateView(
        icon: Icons.person_outline,
        title: 'Student Account Changed',
        message:
            'Please reopen the objection form using '
            'your active student account.',
      );
    }

    if (_isLoading ||
        state.status == ObjectionsCubitStatus.initial ||
        state.status == ObjectionsCubitStatus.loading) {
      return const LoadingStateView(message: 'Loading reference note...');
    }

    final note = state.targetNote;

    if (!_hasLoaded || note == null || note.id != widget.noteId) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Unable to load the reference note.',
        onRetry: _isActionInProgress(state) ? null : _loadTargetNote,
      );
    }

    if (note.isOwnedBy(user.id)) {
      return EmptyStateView(
        icon: Icons.lock_outline,
        title: 'Cannot Object to Your Own Note',
        message: 'As the Note Owner, you cannot submit an OCR objection on your own note.',
        actionLabel: 'Go Back',
        onActionPressed: () {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go(RouteNames.objectionsPath);
          }
        },
      );
    }
    final disabled =
        _isSubmitting || _hasNavigated || _isActionInProgress(state);

    return _buildForm(note, disabled);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ObjectionsCubit, ObjectionsState>(
      listener: (context, state) => _handleState(state),
      builder: (context, state) {
        final busy = _isSubmitting || _isActionInProgress(state);

        return PopScope(
          canPop: !busy,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    RotaWaveHeader(
                      title: 'Submit OCR Objection',
                      subtitle:
                          'Propose a correction for an OCR '
                          'recognition error',
                      showBackButton: !busy,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: _buildContent(state),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _erroneousController.dispose();
    _correctionController.dispose();
    _explanationController.dispose();
    super.dispose();
  }
}
