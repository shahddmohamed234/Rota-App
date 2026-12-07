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
import '../widgets/course_discussion_thread.dart';
import '../widgets/course_info_header.dart';
import '../widgets/course_summary_view.dart';
import '../widgets/course_tab_selector.dart';
import '../widgets/lecture_note_card.dart';

class CourseDetailPage extends StatefulWidget {
  final String courseId;

  const CourseDetailPage({super.key, required this.courseId});

  @override
  State<CourseDetailPage> createState() => _CourseDetailPageState();
}

class _CourseDetailPageState extends State<CourseDetailPage> {
  final TextEditingController _searchController = TextEditingController();

  List<NoteEntity> _allVerifiedNotes = [];

  bool _isLoading = false;
  bool _isSearching = false;
  bool _isSaving = false;
  bool _isPosting = false;
  bool _isNavigating = false;
  bool _reloadRequested = false;
  bool _searchRequested = false;

  String? _loadedUserId;
  String? _loadedCourseId;
  String? _loadError;

  String? get _currentUserId => context.read<AuthCubit>().state.currentUser?.id;

  bool get _isBusy =>
      _isLoading || _isSearching || _isSaving || _isPosting || _isNavigating;

  bool get _hasCurrentData =>
      _currentUserId != null &&
      _loadedUserId == _currentUserId &&
      _loadedCourseId == widget.courseId;

  bool get _canAct {
    final authState = context.read<AuthCubit>().state;

    return mounted &&
        _hasCurrentData &&
        !_isBusy &&
        !authState.isLoading &&
        _loadError == null;
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadCourse(resetTab: true);
      }
    });
  }

  @override
  void didUpdateWidget(covariant CourseDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.courseId != widget.courseId) {
      _loadedCourseId = null;
      _allVerifiedNotes = [];
      _searchController.clear();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadCourse(resetTab: true);
        }
      });
    }
  }

  List<NoteEntity> _verifiedNotes(List<NoteEntity> notes, String courseId) {
    return notes
        .where((note) {
          return note.courseId == courseId &&
              note.languageStatus.isAllowedToPublish &&
              note.detectedLanguageCode == AppConfig.requiredLanguageCode;
        })
        .toList(growable: false);
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: isError
              ? Colors.red.shade700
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

  Future<void> _loadCourse({bool resetTab = false}) async {
    if (!mounted) return;

    if (_isBusy) {
      _reloadRequested = true;
      return;
    }

    final cubit = context.read<CourseDetailCubit>();

    setState(() {
      _isLoading = true;
      _loadedUserId = null;
      _loadedCourseId = null;
      _loadError = null;
      _allVerifiedNotes = [];
    });

    try {
      do {
        _reloadRequested = false;

        final userId = _currentUserId;
        final courseId = widget.courseId;

        if (userId == null) break;

        await cubit.loadCourseDetail(courseId: courseId, currentUserId: userId);

        if (!mounted) return;

        if (_currentUserId != userId || widget.courseId != courseId) {
          _reloadRequested = true;
          continue;
        }

        if (cubit.state.status != CourseDetailStatus.loaded ||
            cubit.state.course?.id != courseId) {
          _loadError =
              cubit.state.errorMessage ?? 'Unable to load course details.';
          _loadedUserId = userId;
          _loadedCourseId = courseId;
          continue;
        }

        _allVerifiedNotes = _verifiedNotes(cubit.state.notes, courseId);

        _loadedUserId = userId;
        _loadedCourseId = courseId;
        _loadError = null;

        if (resetTab) {
          cubit.selectTab(CourseDetailTab.lectureNotes);
        }

        await cubit.searchNotesInCourse(
          courseId: courseId,
          query: _searchController.text.trim(),
        );

        if (!mounted) return;

        if (_currentUserId != userId || widget.courseId != courseId) {
          _reloadRequested = true;
        } else if (cubit.state.status == CourseDetailStatus.error) {
          _showMessage(
            cubit.state.errorMessage ?? 'Unable to search notes.',
            isError: true,
          );
        }
      } while (_reloadRequested);
    } catch (_) {
      if (mounted) {
        _loadError = 'Unable to load course details.';
        _loadedUserId = _currentUserId;
        _loadedCourseId = widget.courseId;
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _searchNotes() async {
    if (!mounted || !_hasCurrentData) return;

    if (_isSearching) {
      _searchRequested = true;
      return;
    }

    if (!_canAct) return;

    final cubit = context.read<CourseDetailCubit>();
    final userId = _currentUserId;
    final courseId = widget.courseId;

    setState(() => _isSearching = true);

    try {
      do {
        _searchRequested = false;
        final query = _searchController.text.trim();

        await cubit.searchNotesInCourse(courseId: courseId, query: query);

        if (!mounted) return;

        if (_currentUserId != userId || widget.courseId != courseId) {
          _reloadRequested = true;
          break;
        }

        if (cubit.state.status == CourseDetailStatus.error) {
          _showMessage(
            cubit.state.errorMessage ?? 'Unable to search notes.',
            isError: true,
          );
        }
      } while (_searchRequested);
    } catch (_) {
      _showMessage('Unable to search notes.', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);

        if (_reloadRequested) {
          await _loadCourse();
        }
      }
    }
  }

  Future<void> _toggleSave(NoteEntity note) async {
    if (!_canAct) return;

    final userId = _currentUserId;
    if (userId == null) return;

    final cubit = context.read<CourseDetailCubit>();

    setState(() => _isSaving = true);

    try {
      await cubit.toggleSaveNote(userId: userId, noteId: note.id);

      if (!mounted || _currentUserId != userId) return;

      if (cubit.state.status == CourseDetailStatus.error) {
        _showMessage(
          cubit.state.errorMessage ?? 'Unable to update bookmark.',
          isError: true,
        );
      } else {
        _showMessage(
          cubit.state.isNoteSaved(note.id)
              ? 'Note saved successfully.'
              : 'Bookmark removed.',
        );
      }
    } catch (_) {
      _showMessage('Unable to update bookmark.', isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);

        if (_reloadRequested) {
          await _loadCourse();
        }
      }
    }
  }

  Future<bool> _postDiscussion(String content) async {
    if (!_canAct || content.trim().isEmpty) return false;

    final user = context.read<AuthCubit>().state.currentUser;
    if (user == null) return false;

    final cubit = context.read<CourseDetailCubit>();
    final courseId = widget.courseId;

    final previousIds = cubit.state.discussions.map((post) => post.id).toSet();

    setState(() => _isPosting = true);

    try {
      await cubit.postDiscussion(
        courseId: courseId,
        authorId: user.id,
        authorName: user.fullName,
        authorEmail: user.email,
        content: content.trim(),
      );

      if (!mounted ||
          _currentUserId != user.id ||
          widget.courseId != courseId) {
        return false;
      }

      final success =
          cubit.state.status == CourseDetailStatus.loaded &&
          cubit.state.discussions.any(
            (post) =>
                !previousIds.contains(post.id) &&
                post.authorId == user.id &&
                post.courseId == courseId &&
                post.content.trim() == content.trim(),
          );

      if (success) {
        _showMessage('Discussion posted successfully.');
      } else {
        _showMessage(
          cubit.state.errorMessage ??
              'Discussion posting could not be confirmed.',
          isError: true,
        );
      }

      return success;
    } catch (_) {
      _showMessage('Unable to post discussion.', isError: true);
      return false;
    } finally {
      if (mounted) {
        setState(() => _isPosting = false);

        if (_reloadRequested) {
          await _loadCourse();
        }
      }
    }
  }

  Future<void> _openPage(String path) async {
    if (!_canAct) return;

    setState(() => _isNavigating = true);

    try {
      await context.push(path);
    } finally {
      if (mounted) {
        setState(() => _isNavigating = false);
        await _loadCourse();
      }
    }
  }

  void _openNote(NoteEntity note) {
    if (!_canAct) return;

    _openPage(RouteNames.noteReader(note.id));
  }

  void _reportOcrIssue(NoteEntity note) {
    final userId = _currentUserId;

    if (!_canAct || userId == null || note.isOwnedBy(userId)) {
      return;
    }

    _openPage(RouteNames.submitObjection(note.id));
  }

  void _selectTab(CourseDetailTab tab) {
    if (!_canAct) return;

    context.read<CourseDetailCubit>().selectTab(tab);
  }

  Widget _buildLectureNotes(CourseDetailState state) {
    final userId = _currentUserId;
    final notes = _verifiedNotes(state.notes, widget.courseId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _searchController,
          enabled: !_isLoading && !_isSaving && !_isPosting && !_isNavigating,
          onChanged: (_) => _searchNotes(),
          decoration: InputDecoration(
            hintText: 'Search note titles or OCR text...',
            filled: true,
            fillColor: AppColors.cardSurface,
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.accentSky,
            ),
            suffixIcon: IconButton(
              tooltip: 'Clear search',
              onPressed: () {
                _searchController.clear();
                _searchNotes();
              },
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: _searchController.text.isEmpty
                    ? AppColors.textMuted
                    : AppColors.textSecondary,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceMD,
              vertical: 13,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spaceSM),
        Expanded(
          child: _isSearching
              ? const LoadingStateView(message: 'Searching lecture notes...')
              : state.status == CourseDetailStatus.error
              ? ErrorStateView(
                  message:
                      state.errorMessage ?? 'Unable to load lecture notes.',
                  onRetry: _searchNotes,
                )
              : notes.isEmpty
              ? EmptyStateView(
                  icon: Icons.menu_book_outlined,
                  title: _searchController.text.trim().isEmpty
                      ? 'No Lecture Notes Yet'
                      : 'No Matching Lecture Notes',
                  message: _searchController.text.trim().isEmpty
                      ? 'No verified English notes are available.'
                      : 'Try another title or OCR search term.',
                )
              : AbsorbPointer(
                  absorbing: _isBusy,
                  child: RefreshIndicator(
                    color: AppColors.accentSky,
                    onRefresh: _loadCourse,
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(
                        bottom: AppDimensions.spaceMD,
                      ),
                      itemCount: notes.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final note = notes[index];
                        final isOwner =
                            userId != null && note.isOwnedBy(userId);

                        return LectureNoteCard(
                          key: ValueKey(note.id),
                          note: note,
                          isSaved: state.isNoteSaved(note.id),
                          isCurrentUserOwner: isOwner,
                          onTap: () => _openNote(note),
                          onToggleSave: () => _toggleSave(note),
                          onReportOcrIssue: isOwner || userId == null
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

  Widget _buildActiveTab(CourseDetailState state) {
    switch (state.activeTab) {
      case CourseDetailTab.lectureNotes:
        return _buildLectureNotes(state);

      case CourseDetailTab.summary:
        return RefreshIndicator(
          color: AppColors.accentSky,
          onRefresh: _loadCourse,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: CourseSummaryView(
              course: state.course!,
              notes: _allVerifiedNotes,
            ),
          ),
        );

      case CourseDetailTab.discussions:
        return CourseDiscussionThread(
          key: ValueKey('${widget.courseId}:$_loadedUserId'),
          discussions: state.discussions,
          isPosting:
              _isPosting ||
              state.status == CourseDetailStatus.postingDiscussion,
          onPostSubmitted: _postDiscussion,
        );
    }
  }

  Widget _buildContent(CourseDetailState state) {
    if (_currentUserId == null) {
      return const EmptyStateView(
        icon: Icons.person_outline,
        title: 'No Active Student',
        message: 'Please sign in to view course details.',
      );
    }

    if (_isLoading || !_hasCurrentData) {
      return const LoadingStateView(message: 'Loading course details...');
    }

    if (_loadError != null) {
      return ErrorStateView(message: _loadError!, onRetry: _loadCourse);
    }

    final course = state.course;

    if (course == null || course.id != widget.courseId) {
      return ErrorStateView(
        message: 'Course details are unavailable.',
        onRetry: _loadCourse,
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.pageHorizontalPadding,
        12,
        AppDimensions.pageHorizontalPadding,
        AppDimensions.spaceSM,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AbsorbPointer(
            absorbing: _isBusy,
            child: CourseInfoHeader(
              course: course,
              actualNotesCount: _allVerifiedNotes.length,
              onUploadNoteTap: () {
                if (_canAct) {
                  context.go(RouteNames.uploadPath);
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          AbsorbPointer(
            absorbing: _isBusy,
            child: CourseTabSelector(
              activeTab: state.activeTab,
              notesCount: _allVerifiedNotes.length,
              discussionsCount: state.discussions.length,
              onTabSelected: _selectTab,
            ),
          ),
          if (_isSaving) const LinearProgressIndicator(),
          const SizedBox(height: 10),
          Expanded(child: _buildActiveTab(state)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.currentUser?.id != current.currentUser?.id,
      listener: (context, state) {
        setState(() {
          _loadedUserId = null;
          _allVerifiedNotes = [];
          _searchController.clear();
        });

        _loadCourse(resetTab: true);
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          return BlocBuilder<CourseDetailCubit, CourseDetailState>(
            builder: (context, state) {
              return PopScope(
                canPop: !_isPosting && !_isSaving,
                child: Scaffold(
                  backgroundColor: AppColors.scaffoldBackground,
                  appBar: AppBar(
                    backgroundColor: Colors.transparent,
                    foregroundColor: AppColors.textPrimary,
                    surfaceTintColor: Colors.transparent,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    automaticallyImplyLeading: !_isPosting && !_isSaving,
                    flexibleSpace: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
                        ),
                      ),
                    ),
                    title: Text(
                      _hasCurrentData && state.course?.id == widget.courseId
                          ? state.course!.code
                          : 'Course Details',
                      style: textTheme.titleLarge?.copyWith(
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
                        tooltip: 'Saved Notes',
                        icon: const Icon(
                          Icons.bookmarks_outlined,
                          size: 21,
                          color: AppColors.accentSky,
                        ),
                        onPressed: _canAct
                            ? () => _openPage(RouteNames.savedNotesPath)
                            : null,
                      ),
                    ],
                  ),
                  body: SafeArea(child: _buildContent(state)),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}