/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/pages/saved_notes_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Displays all bookmarked/saved lecture notes (`List<NoteEntity>`) for the
 * currently authenticated student so they can quickly reopen notes for offline
 * exam study or remove bookmarks.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/courses/presentation/cubit/saved_notes_cubit.dart`
 * - `lib/features/courses/presentation/cubit/saved_notes_state.dart`
 * - `lib/features/courses/presentation/widgets/lecture_note_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Constraint 1 & Rule 5: Reads per-user saved `NoteEntity` records from
 *   `SavedNotesCubit` (automatically reflecting any Student A <-> Student B
 *   Demo Account Switch).
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class SavedNotesPage extends StatefulWidget`:
 *    - In `initState()`, reads `currentUser.id` from `AuthCubit` and calls
 *      `context.read<SavedNotesCubit>().loadSavedNotes(userId: currentUser.id)`.
 * 2. UI Layout:
 *    - `RotaWaveHeader(title: 'Saved Lecture Notes', subtitle: 'Your offline bookmarked study library', showBackButton: true)`
 *    - `BlocBuilder<SavedNotesCubit, SavedNotesState>`:
 *      - Renders `LoadingStateView`, `ErrorStateView`, `EmptyStateView(icon: Icons.bookmarks_outlined, title: 'No Saved Notes Yet', message: 'Tap the bookmark icon on any lecture note to save it for quick offline study.')`, or `ListView.separated` of `LectureNoteCard` items.
 *      - Tapping a card navigates to `/courses/note/${note.id}`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `SavedNotesPage` using `SavedNotesCubit` and `LectureNoteCard`.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../domain/entities/note_entity.dart';
import '../cubit/saved_notes_cubit.dart';
import '../cubit/saved_notes_state.dart';
import '../widgets/lecture_note_card.dart';

class SavedNotesPage extends StatefulWidget {
  const SavedNotesPage({super.key});

  @override
  State<SavedNotesPage> createState() => _SavedNotesPageState();
}

class _SavedNotesPageState extends State<SavedNotesPage> {
  bool _isBusy = false;
  bool _reloadRequested = false;
  String? _loadedUserId;

  String? get _currentUserId => context.read<AuthCubit>().state.currentUser?.id;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadSavedNotes();
      }
    });
  }

  Future<void> _loadSavedNotes() async {
    if (!mounted) return;

    if (_isBusy) {
      _reloadRequested = true;
      return;
    }

    setState(() {
      _isBusy = true;
    });

    try {
      do {
        _reloadRequested = false;

        final userId = _currentUserId;

        if (userId == null) {
          _loadedUserId = null;
          break;
        }

        _loadedUserId = null;

        await context.read<SavedNotesCubit>().loadSavedNotes(userId: userId);

        if (!mounted) return;

        if (_currentUserId == userId) {
          _loadedUserId = userId;
        } else {
          _reloadRequested = true;
        }
      } while (_reloadRequested && mounted);
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });
      }
    }
  }

  Future<void> _removeBookmark(NoteEntity note) async {
    final userId = _currentUserId;
    final cubit = context.read<SavedNotesCubit>();

    if (_isBusy ||
        userId == null ||
        _loadedUserId != userId ||
        cubit.state.status != SavedNotesStatus.loaded ||
        !cubit.state.savedNotes.any((item) => item.id == note.id)) {
      return;
    }

    setState(() {
      _isBusy = true;
    });

    try {
      await cubit.toggleSave(userId: userId, noteId: note.id);

      if (!mounted || _currentUserId != userId) return;

      if (cubit.state.status == SavedNotesStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              cubit.state.errorMessage ?? 'Unable to remove bookmark.',
            ),
          ),
        );
      } else if (!cubit.state.savedNotes.any((item) => item.id == note.id)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bookmark removed successfully.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isBusy = false;
        });

        if (_reloadRequested || _currentUserId != userId) {
          await _loadSavedNotes();
        }
      }
    }
  }

  Future<void> _openNote(NoteEntity note) async {
    if (_isBusy || _loadedUserId != _currentUserId) return;

    await context.push(RouteNames.noteReader(note.id));

    if (mounted) {
      await _loadSavedNotes();
    }
  }

  Future<void> _reportOcrIssue(NoteEntity note) async {
    final userId = _currentUserId;

    if (_isBusy ||
        userId == null ||
        _loadedUserId != userId ||
        note.isOwnedBy(userId)) {
      return;
    }

    await context.push(RouteNames.submitObjection(note.id));

    if (mounted) {
      await _loadSavedNotes();
    }
  }

  Widget _buildContent(SavedNotesState state, String? userId) {
    if (userId == null) {
      return const EmptyStateView(
        icon: Icons.person_outline,
        title: 'Authentication Required',
        message: 'Please sign in to access your saved lecture notes.',
      );
    }

    if (_loadedUserId != userId ||
        state.status == SavedNotesStatus.initial ||
        state.status == SavedNotesStatus.loading) {
      return const LoadingStateView(message: 'Loading saved lecture notes...');
    }

    if (state.status == SavedNotesStatus.error) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Unable to load saved lecture notes.',
        onRetry: _loadSavedNotes,
      );
    }

    final notes = state.savedNotes;

    if (notes.isEmpty) {
      return const EmptyStateView(
        icon: Icons.bookmarks_outlined,
        title: 'No Saved Notes Yet',
        message:
            'Tap the bookmark icon on any lecture note '
            'to save it for quick offline study.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isBusy) const LinearProgressIndicator(),

        Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceMD),
          child: Text(
            '${notes.length} Saved '
            '${notes.length == 1 ? 'Note' : 'Notes'}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primaryNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        Expanded(
          child: AbsorbPointer(
            absorbing: _isBusy,
            child: RefreshIndicator(
              onRefresh: _loadSavedNotes,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spaceMD,
                  0,
                  AppDimensions.spaceMD,
                  AppDimensions.spaceMD,
                ),
                itemCount: notes.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppDimensions.spaceMD),
                itemBuilder: (context, index) {
                  final note = notes[index];
                  final isOwner = note.isOwnedBy(userId);

                  return LectureNoteCard(
                    key: ValueKey('$userId-${note.id}'),
                    note: note,
                    isSaved: true,
                    isCurrentUserOwner: isOwner,
                    onTap: () => _openNote(note),
                    onToggleSave: () => _removeBookmark(note),
                    onReportOcrIssue: isOwner
                        ? null
                        : () => _reportOcrIssue(note),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.currentUser?.id != current.currentUser?.id,
      listener: (context, state) {
        setState(() {
          _loadedUserId = null;
        });

        _loadSavedNotes();
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Column(
            children: [
              const RotaWaveHeader(
                title: 'Saved Lecture Notes',
                subtitle: 'Your offline bookmarked study library',
                showBackButton: true,
              ),
              Expanded(
                child: BlocBuilder<SavedNotesCubit, SavedNotesState>(
                  builder: (context, state) {
                    final userId = context
                        .watch<AuthCubit>()
                        .state
                        .currentUser
                        ?.id;

                    return _buildContent(state, userId);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
