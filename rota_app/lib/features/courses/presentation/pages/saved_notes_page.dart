import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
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
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.pageHorizontalPadding,
            AppDimensions.spaceMD,
            AppDimensions.pageHorizontalPadding,
            AppDimensions.spaceSM,
          ),
          child: Row(
            children: [
              Text(
                '${notes.length} Saved ${notes.length == 1 ? 'Note' : 'Notes'}',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentSkySurface,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppDimensions.radiusPill),
                  ),
                  border: Border.all(color: const Color(0xFFBAE6FD)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.offline_pin_outlined,
                        size: 13,
                        color: AppColors.accentSky,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Available offline',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.accentSky,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: AbsorbPointer(
            absorbing: _isBusy,
            child: RefreshIndicator(
              color: AppColors.accentSky,
              onRefresh: _loadSavedNotes,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.pageHorizontalPadding,
                  0,
                  AppDimensions.pageHorizontalPadding,
                  AppDimensions.spaceLG,
                ),
                itemCount: notes.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 10),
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
    final textTheme = Theme.of(context).textTheme;
    final navigator = Navigator.maybeOf(context);
    final canPop =
        ModalRoute.of(context)?.canPop ?? navigator?.canPop() ?? false;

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
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onPressed: canPop ? () => navigator?.maybePop() : null,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.cardSurface,
                        foregroundColor: AppColors.textPrimary,
                        side: const BorderSide(color: AppColors.dividerBorder),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(11)),
                        ),
                        minimumSize: const Size(40, 40),
                        tapTargetSize: MaterialTapTargetSize.padded,
                      ),
                      icon: const BackButtonIcon(),
                    ),
                    const SizedBox(width: AppDimensions.spaceSM),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              'Saved Lecture Notes',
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
                            'Your offline bookmarked study library',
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