/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/pages/note_detail_reader_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Full-featured lecture note reader screen wrapping `NoteSplitReaderView` so
 * students can read the original Handwritten Image / PDF alongside the
 * searchable English OCR text, bookmark the note, or launch `SubmitObjectionPage`
 * to report an OCR recognition error.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/courses/presentation/cubit/course_detail_cubit.dart`
 * - `lib/features/courses/presentation/cubit/course_detail_state.dart`
 * - `lib/features/courses/presentation/widgets/note_split_reader_view.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 2 & Rule 3: Displays the file format (`Handwritten Image` or `PDF`),
 *   size in MB, and `"English Verified"` badge.
 * - Rule 4 (Human-in-the-Loop OCR Objections):
 *   - Any student can tap `"Submit OCR Objection"` (passing any highlighted text
 *     snippet via `extra` or query parameter to `/objections/submit/${note.id}`).
 *   - Displays whether the current user is the **Note Owner** (`note.ownerId == currentUser.id`)
 *     and how many OCR patches have been approved on this note.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class NoteDetailReaderPage extends StatefulWidget`:
 *    - Property: `final String noteId;`
 *    - In `initState()`, calls `context.read<CourseDetailCubit>().loadNoteDetail(noteId: widget.noteId, currentUserId: currentUserId)`.
 * 2. UI Layout:
 *    - `AppBar`: displays `note.courseCode` + `note.weekLabel`, bookmark toggle `IconButton`, and `"Objections"` badge button.
 *    - Note Metadata Bar: displays `note.title`, `"Owner: ${note.ownerName}"` (with `"Note Owner (You)"` Turquoise badge if owned by current user), `note.fileType.label`, and `"${note.fileSizeMB.toStringAsFixed(2)} MB"`.
 *    - `Expanded(child: NoteSplitReaderView(note: note, onSubmitObjectionWithSnippet: (snippet) => context.push('/objections/submit/${note.id}', extra: snippet)))`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `NoteDetailReaderPage` loading `NoteEntity` via `CourseDetailCubit.loadNoteDetail`.
 * - [ ] Connect `NoteSplitReaderView` objection callback to `/objections/submit/:noteId`.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../domain/entities/note_entity.dart';
import '../cubit/course_detail_cubit.dart';
import '../cubit/course_detail_state.dart';
import '../widgets/note_split_reader_view.dart';

class NoteDetailReaderPage extends StatefulWidget {
  final String noteId;
  final String? highlightQuery;

  const NoteDetailReaderPage({
    super.key,
    required this.noteId,
    this.highlightQuery,
  });

  @override
  State<NoteDetailReaderPage> createState() => _NoteDetailReaderPageState();
}

class _NoteDetailReaderPageState extends State<NoteDetailReaderPage> {
  bool _isBusy = false;
  bool _reloadRequested = false;
  bool _isNavigating = false;

  String? _loadedUserId;
  String? _loadedNoteId;

  String? get _currentUserId => context.read<AuthCubit>().state.currentUser?.id;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadNote();
      }
    });
  }

  @override
  void didUpdateWidget(covariant NoteDetailReaderPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.noteId != widget.noteId) {
      _loadedNoteId = null;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadNote();
        }
      });
    }
  }

  Future<void> _loadNote() async {
    if (!mounted) return;

    if (_isBusy) {
      _reloadRequested = true;
      return;
    }

    setState(() => _isBusy = true);

    try {
      do {
        _reloadRequested = false;

        final userId = _currentUserId;
        final noteId = widget.noteId;

        if (userId == null) {
          _loadedUserId = null;
          _loadedNoteId = null;
          break;
        }

        final cubit = context.read<CourseDetailCubit>();

        await cubit.loadNoteDetail(noteId: noteId, currentUserId: userId);

        if (!mounted) return;

        if (_currentUserId == userId && widget.noteId == noteId) {
          _loadedUserId = userId;
          _loadedNoteId = noteId;
        } else {
          _reloadRequested = true;
        }
      } while (_reloadRequested && mounted);
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  bool _canAct(NoteEntity note) {
    final userId = _currentUserId;
    final state = context.read<CourseDetailCubit>().state;

    return userId != null &&
        !_isBusy &&
        !_isNavigating &&
        _loadedUserId == userId &&
        _loadedNoteId == widget.noteId &&
        note.id == widget.noteId &&
        state.selectedNote?.id == note.id &&
        state.status == CourseDetailStatus.loaded;
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggleBookmark(NoteEntity note) async {
    if (!_canAct(note)) return;

    final userId = _currentUserId!;
    final cubit = context.read<CourseDetailCubit>();

    setState(() => _isBusy = true);

    try {
      await cubit.toggleSaveNote(userId: userId, noteId: note.id);

      if (!mounted || _currentUserId != userId) {
        return;
      }

      final state = cubit.state;

      if (state.status == CourseDetailStatus.error) {
        _showMessage(state.errorMessage ?? 'Unable to update bookmark.');
      } else {
        _showMessage(
          state.isNoteSaved(note.id)
              ? 'Note saved successfully.'
              : 'Note removed from saved notes.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);

        if (_reloadRequested ||
            _currentUserId != userId ||
            widget.noteId != note.id) {
          await _loadNote();
        }
      }
    }
  }

  Future<void> _submitObjection(NoteEntity note, String? snippet) async {
    if (!_canAct(note)) return;

    if (note.isOwnedBy(_currentUserId!)) {
      _showMessage('You cannot submit an objection to your own note.');
      return;
    }

    final selectedSnippet = snippet == null || snippet.trim().isEmpty
        ? null
        : snippet;

    setState(() => _isNavigating = true);

    try {
      await context.push(
        RouteNames.submitObjection(note.id),
        extra: selectedSnippet,
      );
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
        await _loadNote();
      }
    }
  }

  Future<void> _openObjections(NoteEntity note) async {
    if (!_canAct(note)) return;

    setState(() => _isNavigating = true);

    try {
      await context.push(RouteNames.objectionsPath);
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
        await _loadNote();
      }
    }
  }

  static const Color _accentTeal = Color(0xFF007A91);
  static const Color _verifiedText = Color(0xFF065F46);

  Widget _metaTag(
    BuildContext context,
    String label,
    Color background, {
    required Color foreground,
    IconData? icon,
    bool bold = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              letterSpacing: bold ? 0.2 : 0.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataBar(BuildContext context, NoteEntity note, String userId) {
    final textTheme = Theme.of(context).textTheme;
    final isOwner = note.isOwnedBy(userId);
    final isEnglishVerified =
        note.languageStatus.isAllowedToPublish &&
        note.detectedLanguageCode == AppConfig.requiredLanguageCode;
    final patches = note.appliedObjectionPatchesCount;
    final fileMeta =
        '${note.fileType.label} • ${note.fileSizeMB.toStringAsFixed(2)} MB';

    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardSurface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: AppColors.dividerBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    note.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.28,
                      height: 1.24,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (isEnglishVerified) ...[
                  const SizedBox(width: 8),
                  _metaTag(
                    context,
                    'EN Verified',
                    AppColors.successSurface,
                    foreground: _verifiedText,
                    icon: Icons.verified_outlined,
                    bold: true,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Owner: ${note.ownerName}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isOwner)
                  _metaTag(
                    context,
                    'Note Owner (You)',
                    AppColors.accentTurquoiseSurface,
                    foreground: _accentTeal,
                    bold: true,
                  ),
                Text(
                  '•',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  fileMeta,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
                if (patches > 0) ...[
                  Text(
                    '•',
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    '$patches Owner-Approved ${patches == 1 ? 'Patch' : 'Patches'}',
                    style: textTheme.bodySmall?.copyWith(
                      color: _accentTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    CourseDetailState state,
    String? userId,
  ) {
    if (userId == null) {
      return const EmptyStateView(
        title: 'Sign In Required',
        message: 'Please sign in to read lecture notes.',
      );
    }

    if (_loadedUserId != userId ||
        _loadedNoteId != widget.noteId ||
        state.status == CourseDetailStatus.initial ||
        state.status == CourseDetailStatus.loading) {
      return const LoadingStateView(message: 'Loading lecture note...');
    }

    if (state.status == CourseDetailStatus.error) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Unable to load lecture note.',
        onRetry: _isBusy ? null : _loadNote,
      );
    }

    final note = state.selectedNote;

    if (note == null || note.id != widget.noteId) {
      return EmptyStateView(
        title: 'Note Not Available',
        message: 'The requested lecture note could not be loaded.',
        actionLabel: 'Retry',
        onActionPressed: _isBusy ? null : _loadNote,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spaceMD,
        AppDimensions.spaceXS,
        AppDimensions.spaceMD,
        AppDimensions.spaceXS,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isBusy) const LinearProgressIndicator(),
          _buildMetadataBar(context, note, userId),
          const SizedBox(height: AppDimensions.spaceXS),
          Expanded(
            child: AbsorbPointer(
              absorbing: _isBusy || _isNavigating,
              child: NoteSplitReaderView(
                key: ValueKey('$userId-${note.id}'),
                note: note,
                highlightQuery: widget.highlightQuery,
                canSubmitObjection: !note.isOwnedBy(userId),
                onSubmitObjectionWithSnippet: (snippet) {
                  _submitObjection(note, snippet);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final userId = context.watch<AuthCubit>().state.currentUser?.id;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.currentUser?.id != current.currentUser?.id,
      listener: (context, state) {
        _loadedUserId = null;
        _loadedNoteId = null;
        _loadNote();
      },
      child: BlocBuilder<CourseDetailCubit, CourseDetailState>(
        builder: (context, state) {
          final selectedNote = state.selectedNote;

          final note =
              userId != null &&
                  _loadedUserId == userId &&
                  _loadedNoteId == widget.noteId &&
                  selectedNote?.id == widget.noteId &&
                  state.status == CourseDetailStatus.loaded
              ? selectedNote
              : null;

          final isSaved = note != null && state.isNoteSaved(note.id);
          final isOwner =
              note != null && userId != null && note.isOwnedBy(userId);

          final canAct = note != null && !_isBusy && !_isNavigating;

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            appBar: AppBar(
              backgroundColor: AppColors.cardSurface,
              foregroundColor: AppColors.textPrimary,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              title: Text(
                note == null
                    ? 'Lecture Note'
                    : '${note.courseCode} - ${note.weekLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(height: 1, color: AppColors.dividerBorder),
              ),
              actions: [
                IconButton(
                  tooltip: isSaved ? 'Remove Bookmark' : 'Save Note',
                  icon: Icon(
                    isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: isSaved ? _accentTeal : AppColors.primaryNavy,
                  ),
                  onPressed: canAct ? () => _toggleBookmark(note) : null,
                ),
                if (!isOwner)
                  IconButton(
                    tooltip: 'Objections',
                    icon: Badge(
                      isLabelVisible:
                          (note?.appliedObjectionPatchesCount ?? 0) > 0,
                      backgroundColor: AppColors.primaryNavy,
                      textColor: AppColors.textOnNavy,
                      label: Text('${note?.appliedObjectionPatchesCount ?? 0}'),
                      child: const Icon(
                        Icons.report_outlined,
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    onPressed: canAct ? () => _openObjections(note) : null,
                  ),
              ],
            ),
            body: SafeArea(child: _buildContent(context, state, userId)),
          );
        },
      ),
    );
  }
}
