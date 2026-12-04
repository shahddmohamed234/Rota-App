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

  Widget _buildMetadataBar(NoteEntity note, String userId) {
    final isOwner = note.isOwnedBy(userId);

    final isEnglishVerified =
        note.languageStatus.isAllowedToPublish &&
        note.detectedLanguageCode == AppConfig.requiredLanguageCode;

    return Card(
      margin: EdgeInsets.zero,
      color: AppColors.cardSurface,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceSM),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              note.title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryNavy,
              ),
            ),
            const SizedBox(height: 8),
            Text('Owner: ${note.ownerName}'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (isOwner)
                  const Chip(
                    backgroundColor: AppColors.accentTurquoiseSurface,
                    label: Text('Note Owner (You)'),
                  ),
                Chip(label: Text(note.fileType.label)),
                Chip(label: Text('${note.fileSizeMB.toStringAsFixed(2)} MB')),
                if (isEnglishVerified)
                  const Chip(
                    backgroundColor: AppColors.successSurface,
                    avatar: Icon(
                      Icons.verified_outlined,
                      color: AppColors.successGreen,
                    ),
                    label: Text('English Verified'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${note.appliedObjectionPatchesCount} '
              'Owner-Approved Patches',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(CourseDetailState state, String? userId) {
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
      padding: const EdgeInsets.all(AppDimensions.spaceSM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isBusy) const LinearProgressIndicator(),
          _buildMetadataBar(note, userId),
          const SizedBox(height: AppDimensions.spaceSM),
          Expanded(
            child: AbsorbPointer(
              absorbing: _isBusy || _isNavigating,
              child: NoteSplitReaderView(
                key: ValueKey('$userId-${note.id}'),
                note: note,
                highlightQuery: widget.highlightQuery,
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

          final canAct = note != null && !_isBusy && !_isNavigating;

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            appBar: AppBar(
              backgroundColor: AppColors.primaryNavy,
              foregroundColor: AppColors.textOnNavy,
              title: Text(
                note == null
                    ? 'Lecture Note'
                    : '${note.courseCode} - ${note.weekLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                IconButton(
                  tooltip: isSaved ? 'Remove Bookmark' : 'Save Note',
                  icon: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border),
                  onPressed: canAct
                      ? () => _toggleBookmark(note)
                      : null,
                ),
                IconButton(
                  tooltip: 'Objections',
                  icon: Badge(
                    isLabelVisible:
                        (note?.appliedObjectionPatchesCount ?? 0) > 0,
                    label: Text('${note?.appliedObjectionPatchesCount ?? 0}'),
                    child: const Icon(Icons.report_outlined),
                  ),
                  onPressed: canAct
                      ? () => _openObjections(note)
                      : null,
                ),
              ],
            ),
            body: SafeArea(child: _buildContent(state, userId)),
          );
        },
      ),
    );
  }
}
