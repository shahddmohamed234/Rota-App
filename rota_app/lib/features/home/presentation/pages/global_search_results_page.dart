/*
 * ============================================================================
 * FILE: lib/features/home/presentation/pages/global_search_results_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Dedicated full-text library search page where students type any academic
 * keyword or phrase to search simultaneously across course codes, note titles,
 * and the full extracted/patched English OCR text (`note.ocrText`) stored in Hive.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/home/presentation/cubit/home_cubit.dart`
 * - `lib/features/home/presentation/cubit/home_state.dart`
 * - `lib/features/home/presentation/widgets/recent_note_tile.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 3 & Rule 4: Searches over the live English `note.ocrText` in Hive so
 *   that any OCR text patched via Note Owner objection approval is immediately
 *   discoverable via full-text search.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class GlobalSearchResultsPage extends StatefulWidget`:
 *    - Optional `final String? initialQuery;`
 *    - `_searchController = TextEditingController()`
 * 2. UI Structure:
 *    - `RotaWaveHeader` with back button and autofocused search `TextField`
 *      calling `context.read<HomeCubit>().executeFullTextSearch(value)`.
 *    - `BlocBuilder<HomeCubit, HomeState>`:
 *      - If `searchQuery.trim().isEmpty`, shows prompt card (`"Search inside handwritten & PDF OCR lecture notes"`).
 *      - If `status == HomeStatus.searching`, shows `LoadingStateView`.
 *      - If `searchResult != null && searchResult!.isEmpty`, shows `EmptyStateView(title: 'No Matching Notes or Courses', message: 'No OCR text or course matched "${state.searchQuery}".')`.
 *      - Otherwise renders:
 *        - `"Matched Courses (${result.matchedCourses.length})"` section.
 *        - `"Matched inside Note Titles & OCR Text (${result.matchedNotes.length})"` section using `RecentNoteTile(note: item.note, matchedOcrSnippet: item.matchedSnippetPreview, onTap: () => context.push('/courses/note/${item.note.id}'))`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `GlobalSearchResultsPage` wired to `HomeCubit.executeFullTextSearch`.
 * - [ ] Display matched context snippets from `NoteOcrMatchItem.matchedSnippetPreview`.
 * ============================================================================
 */

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../courses/domain/entities/course_entity.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/recent_note_tile.dart';

class GlobalSearchResultsPage extends StatefulWidget {
  final String? initialQuery;

  const GlobalSearchResultsPage({super.key, this.initialQuery});

  @override
  State<GlobalSearchResultsPage> createState() =>
      _GlobalSearchResultsPageState();
}

class _GlobalSearchResultsPageState extends State<GlobalSearchResultsPage> {
  final _searchController = TextEditingController();

  Timer? _debounce;
  String _searchQuery = '';
  bool _isSearching = false;
  bool _searchRequested = false;

  @override
  void initState() {
    super.initState();

    _searchController.text = widget.initialQuery ?? '';
    _searchQuery = _searchController.text.trim();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _runSearch();
    });
  }

  void _executeSearch(String value) {
    _debounce?.cancel();

    setState(() {
      _searchQuery = value.trim();
    });

    if (_searchQuery.isEmpty) {
      _runSearch();
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 300), _runSearch);
  }

  Future<void> _runSearch() async {
    if (!mounted) return;

    if (_isSearching) {
      _searchRequested = true;
      return;
    }

    setState(() {
      _isSearching = true;
    });

    final cubit = context.read<HomeCubit>();

    try {
      do {
        _searchRequested = false;
        final query = _searchQuery;

        if (query.isEmpty) {
          cubit.clearSearch();
        } else {
          await cubit.executeFullTextSearch(query);
        }

        if (!mounted) return;

        if (query != _searchQuery) {
          _searchRequested = true;
        }
      } while (_searchRequested && mounted);
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  void _submitSearch(String value) {
    _debounce?.cancel();

    setState(() {
      _searchQuery = value.trim();
    });

    _runSearch();
  }

  void _clearSearch() {
    _searchController.clear();
    _submitSearch('');
  }

  static const Color _accentTeal = Color(0xFF007A91);

  Widget _buildSectionTitle(BuildContext context, String title) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.spaceMD,
        bottom: AppDimensions.spaceSM,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.25,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildCourseTile(BuildContext context, CourseEntity course) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: InkWell(
          onTap: () => context.push(RouteNames.courseDetail(course.id)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.accentTurquoiseSurface,
                    borderRadius: BorderRadius.all(Radius.circular(11)),
                  ),
                  child: const Icon(
                    Icons.school_outlined,
                    size: 20,
                    color: _accentTeal,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: const BoxDecoration(
                              color: AppColors.elevatedSurface,
                              borderRadius: BorderRadius.all(
                                Radius.circular(6),
                              ),
                            ),
                            child: Text(
                              course.code,
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.primaryNavy,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.25,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              course.department,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        course.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.15,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceXS),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptySectionHint(BuildContext context, String message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spaceXS),
      child: Text(
        message,
        style: Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
      ),
    );
  }

  Widget _buildResults(BuildContext context, HomeState state) {
    if (_searchQuery.isEmpty) {
      return const EmptyStateView(
        icon: Icons.manage_search_rounded,
        title: 'Search inside handwritten & PDF OCR lecture notes',
        message: 'Enter an academic keyword, course code or note title.',
      );
    }

    if (_isSearching ||
        state.status == HomeStatus.searching ||
        state.searchQuery.trim() != _searchQuery) {
      return const LoadingStateView(
        message: 'Searching your lecture library...',
      );
    }

    if (state.status == HomeStatus.error) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Unable to search the library.',
        onRetry: _runSearch,
      );
    }

    final result = state.searchResult;

    if (result == null || result.query.trim() != _searchQuery) {
      return const LoadingStateView(
        message: 'Searching your lecture library...',
      );
    }

    if (result.isEmpty) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'No Matching Notes or Courses',
        message: 'No OCR text or course matched "$_searchQuery".',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle(
          context,
          'Matched Courses (${result.matchedCourses.length})',
        ),
        if (result.matchedCourses.isEmpty)
          _buildEmptySectionHint(context, 'No courses matched "$_searchQuery".')
        else
          for (final course in result.matchedCourses)
            _buildCourseTile(context, course),
        _buildSectionTitle(
          context,
          'Matched inside Note Titles & OCR Text '
          '(${result.matchedNotes.length})',
        ),
        if (result.matchedNotes.isEmpty)
          _buildEmptySectionHint(context, 'No lecture notes matched "$_searchQuery".')
        else
          for (final item in result.matchedNotes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: RecentNoteTile(
                note: item.note,
                matchedOcrSnippet: item.matchedSnippetPreview,
                matchQuery: _searchQuery,
                onTap: () => context.push(
                  RouteNames.noteReader(item.note.id),
                  extra: _searchQuery,
                ),
              ),
            ),
      ],
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final navigator = Navigator.maybeOf(context);
    final canPop = ModalRoute.of(context)?.canPop ?? navigator?.canPop() ?? false;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: AppColors.cardSurface,
                border: Border(
                  bottom: BorderSide(color: AppColors.dividerBorder),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.pageHorizontalPadding,
                AppDimensions.spaceSM,
                AppDimensions.pageHorizontalPadding,
                AppDimensions.spaceMD,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).backButtonTooltip,
                        onPressed: canPop ? () => navigator?.maybePop() : null,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.scaffoldBackground,
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(
                            color: AppColors.dividerBorder,
                          ),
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
                        child: Semantics(
                          header: true,
                          child: Text(
                            'Global Search',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.35,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceXS),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: const BoxDecoration(
                          color: AppColors.accentTurquoiseSurface,
                          borderRadius: BorderRadius.all(
                            Radius.circular(AppDimensions.radiusPill),
                          ),
                        ),
                        child: Text(
                          'Full-Text OCR',
                          style: textTheme.labelSmall?.copyWith(
                            color: _accentTeal,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceSM),
                  TextField(
                    controller: _searchController,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: _executeSearch,
                    onSubmitted: _submitSearch,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.scaffoldBackground,
                      hintText: 'Search notes, courses or OCR text...',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.textSecondary,
                      ),
                      suffixIcon: IconButton(
                        tooltip: 'Clear search',
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: _searchQuery.isEmpty
                              ? AppColors.textMuted
                              : AppColors.textSecondary,
                        ),
                        onPressed: _clearSearch,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceMD,
                        vertical: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimensions.pageHorizontalPadding,
                      AppDimensions.spaceXS,
                      AppDimensions.pageHorizontalPadding,
                      AppDimensions.spaceLG,
                    ),
                    child: _buildResults(context, state),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
