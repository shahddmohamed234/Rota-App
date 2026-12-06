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
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_wave_header.dart';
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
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

  Widget _buildCourseTile(CourseEntity course) {
    return Card(
      color: AppColors.cardSurface,
      child: ListTile(
        leading: const Icon(
          Icons.school_outlined,
          color: AppColors.accentTurquoise,
        ),
        title: Text(course.title),
        subtitle: Text('${course.code} | ${course.department}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(RouteNames.courseDetail(course.id)),
      ),
    );
  }

  Widget _buildResults(HomeState state) {
    if (_searchQuery.isEmpty) {
      return const EmptyStateView(
        icon: Icons.manage_search,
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
        icon: Icons.search_off,
        title: 'No Matching Notes or Courses',
        message: 'No OCR text or course matched "$_searchQuery".',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle('Matched Courses (${result.matchedCourses.length})'),
        for (final course in result.matchedCourses) _buildCourseTile(course),
        _buildSectionTitle(
          'Matched inside Note Titles & OCR Text '
          '(${result.matchedNotes.length})',
        ),
        for (final item in result.matchedNotes)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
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
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            RotaWaveHeader(
              title: 'Global Search',
              showBackButton: true,
              bottomChild: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onChanged: _executeSearch,
                  onSubmitted: _submitSearch,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.cardSurface,
                    hintText: 'Search notes, courses or OCR text...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.clear),
                      onPressed: _clearSearch,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<HomeCubit, HomeState>(
                builder: (context, state) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _buildResults(state),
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
