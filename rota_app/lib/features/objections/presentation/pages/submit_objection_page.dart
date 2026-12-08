import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/rota_primary_button.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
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
  bool _awaitingSubmitResult = false;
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
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.errorRed,
            content: Text(
              'Please check the erroneous snippet and proposed correction fields.',
            ),
          ),
        );
      return;
    }

    FocusScope.of(context).unfocus();

    final explanation = _explanationController.text.trim();

    setState(() {
      _isSubmitting = true;
      _awaitingSubmitResult = true;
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

      if (mounted && _awaitingSubmitResult) {
        _handleState(cubit.state);
      }
    } catch (_) {
      if (mounted) {
        _awaitingSubmitResult = false;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              backgroundColor: AppColors.errorRed,
              content: Text('Unable to submit the objection.'),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _handleState(ObjectionsState state) {
    if (!mounted ||
        !_awaitingSubmitResult ||
        _hasNavigated ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final user = context.read<AuthCubit>().state.currentUser;

    if (user == null || user.id != _submittingUserId) {
      _awaitingSubmitResult = false;
      return;
    }

    final objection = state.selectedObjection;

    if (state.status == ObjectionsCubitStatus.submitSuccess &&
        objection != null &&
        objection.noteId == widget.noteId &&
        objection.submitterId == user.id &&
        objection.status == ObjectionStatus.inReview) {
      _awaitingSubmitResult = false;
      _hasNavigated = true;

      context.pushReplacement(RouteNames.objectionConfirmationPath);
    } else if (state.status == ObjectionsCubitStatus.error) {
      _awaitingSubmitResult = false;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.errorRed,
            content: Text(
              state.errorMessage ?? 'Unable to submit the objection.',
            ),
          ),
        );
    }
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required IconData icon,
    required String title,
    Widget? trailing,
  }) {
    return Row(
      children: [
        ExcludeSemantics(
          child: Icon(icon, size: 17, color: AppColors.accentSky),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.25,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }

  Widget _buildFieldLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildReferenceNote(
    BuildContext context,
    NoteEntity note,
    bool disabled,
  ) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionHeader(
          context,
          icon: Icons.description_outlined,
          title: 'Reference Note',
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
            decoration: BoxDecoration(
              color: AppColors.accentSkySurface,
              borderRadius: const BorderRadius.all(Radius.circular(7)),
              border: Border.all(color: const Color(0xFFBAE6FD)),
            ),
            child: Text(
              note.courseCode,
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.accentSky,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(16)),
            boxShadow: AppColors.softCardShadows,
          ),
          child: Card(
            margin: EdgeInsets.zero,
            color: AppColors.cardSurface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              side: BorderSide(color: AppColors.dividerBorder),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Note Owner: ${note.ownerName}',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Divider(height: 16, color: AppColors.dividerBorder),
                  Text(
                    'Select the erroneous text below:',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 132),
                    child: Scrollbar(
                      child: SingleChildScrollView(
                        child: SelectableText(
                          note.ocrText,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 13.5,
                            color: AppColors.textPrimary,
                            height: 1.5,
                          ),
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
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildForm(BuildContext context, NoteEntity note, bool disabled) {
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildReferenceNote(context, note, disabled),
          const SizedBox(height: 14),
          _buildSectionHeader(
            context,
            icon: Icons.edit_note_rounded,
            title: 'Correction Details',
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              boxShadow: AppColors.softCardShadows,
            ),
            child: Card(
              margin: EdgeInsets.zero,
              color: AppColors.cardSurface,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                side: BorderSide(color: AppColors.dividerBorder),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildFieldLabel(context, 'Erroneous OCR Snippet'),
                    TextFormField(
                      controller: _erroneousController,
                      enabled: !disabled,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText:
                            'Select or paste the exact incorrect OCR text',
                        alignLabelWithHint: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                      ),
                      validator: (value) =>
                          Validators.validateErroneousSnippet(
                            value,
                            fullNoteOcrText: note.ocrText,
                          ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    _buildFieldLabel(context, 'Proposed Correction'),
                    TextFormField(
                      controller: _correctionController,
                      enabled: !disabled,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Enter the corrected text replacement',
                        alignLabelWithHint: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                      ),
                      validator: (value) =>
                          Validators.validateProposedCorrection(
                            value,
                            erroneousSnippet: _erroneousController.text,
                          ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 12),
                    _buildFieldLabel(context, 'Explanation (Optional)'),
                    TextFormField(
                      controller: _explanationController,
                      enabled: !disabled,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText:
                            'Briefly explain why this OCR text is wrong',
                        alignLabelWithHint: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextDiffPreviewBox(
            fullNoteOcrText: note.ocrText,
            erroneousSnippet: _erroneousController.text.trim(),
            proposedCorrection: _correctionController.text.trim(),
            isAlreadyPatched: false,
            matchingMode: TextDiffMatchingMode.exact,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: AppColors.accentSky,
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'The proposed correction requires approval from ${note.ownerName}, the Note Owner.',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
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

  Widget _buildContent(BuildContext context, ObjectionsState state) {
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
        message:
            'As the Note Owner, you cannot submit an OCR objection on your own note.',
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

    return _buildForm(context, note, disabled);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final navigator = Navigator.maybeOf(context);
    final canPop =
        ModalRoute.of(context)?.canPop ?? navigator?.canPop() ?? false;

    return BlocConsumer<ObjectionsCubit, ObjectionsState>(
      listener: (context, state) => _handleState(state),
      builder: (context, state) {
        final busy = _isSubmitting || _isActionInProgress(state);

        return PopScope(
          canPop: !busy,
          child: Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: Column(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
                      ),
                      border: Border(
                        bottom: BorderSide(color: AppColors.dividerBorder),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.pageHorizontalPadding,
                      vertical: AppDimensions.spaceSM,
                    ),
                    child: Row(
                      children: [
                        if (!busy) ...[
                          IconButton(
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            onPressed: canPop
                                ? () => navigator?.maybePop()
                                : null,
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.cardSurface,
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(
                                color: AppColors.dividerBorder,
                              ),
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(11),
                                ),
                              ),
                              minimumSize: const Size(40, 40),
                              tapTargetSize: MaterialTapTargetSize.padded,
                            ),
                            icon: const BackButtonIcon(),
                          ),
                          const SizedBox(width: AppDimensions.spaceSM),
                        ],
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'Submit OCR Objection',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.35,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                'Propose a correction for an OCR recognition error',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppDimensions.spaceMD,
                        12,
                        AppDimensions.spaceMD,
                        20,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 680),
                          child: _buildContent(context, state),
                        ),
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

  @override
  void dispose() {
    _erroneousController.dispose();
    _correctionController.dispose();
    _explanationController.dispose();
    super.dispose();
  }
}