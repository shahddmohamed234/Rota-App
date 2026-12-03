/*
 * ============================================================================
 * FILE: lib/features/courses/presentation/pages/courses_catalog_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Main Tab 1 screen (`Courses`) displaying the searchable, sortable university
 * course catalog with quick access to `SavedNotesPage` and individual
 * `CourseDetailPage` routes.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/enums/course_sort_option.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/courses/presentation/cubit/courses_cubit.dart`
 * - `lib/features/courses/presentation/cubit/courses_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - UI Identity & Navigation Constraint: Serves as Tab 1 (`Courses`) inside
 *   `MainScaffoldShell`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class CoursesCatalogPage extends StatefulWidget`:
 *    - In `initState()`, calls `context.read<CoursesCubit>().loadCourses()`.
 * 2. UI Sections:
 *    - `RotaWaveHeader` with title `'University Courses'`, subtitle `'Browse verified English lecture notes by course'`, and trailing `"Saved Notes"` bookmark button navigating to `RouteNames.savedNotesPath`.
 *    - Search & Sort Bar:
 *      - `TextField` calling `coursesCubit.updateSearchQuery(value)`.
 *      - `PopupMenuButton<CourseSortOption>` calling `coursesCubit.updateSortOption(option)`.
 *    - `BlocBuilder<CoursesCubit, CoursesState>`:
 *      - `loading` -> `LoadingStateView()`
 *      - `error` -> `ErrorStateView(message: state.errorMessage!, onRetry: coursesCubit.loadCourses)`
 *      - `loaded`: if `state.courses.isEmpty`, renders `EmptyStateView`; otherwise renders `ListView.separated` of rounded course cards showing `course.code`, `course.title`, `course.instructorName`, `"${course.notesCount} Notes"`, and `"${course.discussionsCount} Discussions"`.
 *      - Tapping a course card navigates to `/courses/detail/${course.id}`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `CoursesCatalogPage` with search bar, `CourseSortOption` menu, and course list.
 * - [ ] Wire navigation to `CourseDetailPage` and `SavedNotesPage`.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/enums/course_sort_option.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../domain/entities/course_entity.dart';
import '../cubit/courses_cubit.dart';
import '../cubit/courses_state.dart';

class CoursesCatalogPage extends StatefulWidget {
  const CoursesCatalogPage({super.key});

  @override
  State<CoursesCatalogPage> createState() => _CoursesCatalogPageState();
}

class _CoursesCatalogPageState extends State<CoursesCatalogPage> {
  final _searchController = TextEditingController();

  final Set<String> _departments = {};

  bool _isUpdating = false;

  @override
  void initState() {
    super.initState();

    final cubit = context.read<CoursesCubit>();
    _searchController.text = cubit.state.searchQuery;

    _loadCourses();
  }

  Future<void> _runUpdate(Future<void> Function(CoursesCubit) action) async {
    if (_isUpdating || !mounted) return;

    setState(() {
      _isUpdating = true;
    });

    final cubit = context.read<CoursesCubit>();

    try {
      await action(cubit);

      if (!mounted) return;

      while (_searchController.text != cubit.state.searchQuery) {
        await cubit.updateSearchQuery(_searchController.text);

        if (!mounted) return;
      }

      if (cubit.state.status == CoursesStatus.loaded) {
        _departments.addAll(
          cubit.state.courses
              .map((course) => course.department)
              .where((department) => department.trim().isNotEmpty),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  Future<void> _loadCourses() {
    return _runUpdate((cubit) => cubit.loadCourses());
  }

  void _updateSearch(String query) {
    _runUpdate((cubit) => cubit.updateSearchQuery(query));
  }

  void _clearSearch() {
    _searchController.clear();
    _updateSearch('');
  }

  Widget _buildSearchAndSortBar(CoursesState state) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: _updateSearch,
            decoration: InputDecoration(
              hintText: 'Search courses...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.clear),
                onPressed: _clearSearch,
              ),
              filled: true,
              fillColor: AppColors.cardSurface,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        PopupMenuButton<CourseSortOption>(
          tooltip: 'Sort courses',
          enabled: !_isUpdating,
          initialValue: state.sortOption,
          icon: const Icon(Icons.sort, color: AppColors.primaryNavy),
          onSelected: (option) {
            _runUpdate((cubit) => cubit.updateSortOption(option));
          },
          itemBuilder: (context) {
            return CourseSortOption.values.map((option) {
              return PopupMenuItem<CourseSortOption>(
                value: option,
                child: Text(option.displayLabel),
              );
            }).toList();
          },
        ),
      ],
    );
  }

  Widget _buildDepartmentFilter(CoursesState state) {
    final departments = {
      ..._departments,
      if (state.selectedDepartment != null) state.selectedDepartment!,
    }.toList()..sort();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: const Text('All Departments'),
            selected: state.selectedDepartment == null,
            onSelected: _isUpdating
                ? null
                : (_) {
                    _runUpdate((cubit) => cubit.filterByDepartment(null));
                  },
          ),
          for (final department in departments)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: ChoiceChip(
                label: Text(department),
                selected: state.selectedDepartment == department,
                onSelected: _isUpdating
                    ? null
                    : (selected) {
                        _runUpdate(
                          (cubit) => cubit.filterByDepartment(
                            selected ? department : null,
                          ),
                        );
                      },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCourseCard(CourseEntity course) {
    return Card(
      color: AppColors.cardSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await context.push(RouteNames.courseDetail(course.id));

          if (mounted) {
            await _loadCourses();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentTurquoiseSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        course.code,
                        style: const TextStyle(
                          color: AppColors.primaryNavy,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                course.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                course.instructorName,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                course.department,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.description_outlined, size: 18),
                    label: Text('${course.notesCount} Notes'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.forum_outlined, size: 18),
                    label: Text('${course.discussionsCount} Discussions'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseList(CoursesState state) {
    if (_isUpdating ||
        state.status == CoursesStatus.initial ||
        state.status == CoursesStatus.loading) {
      return const LoadingStateView(message: 'Loading university courses...');
    }

    if (state.status == CoursesStatus.error) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Unable to load courses.',
        onRetry: _loadCourses,
      );
    }

    if (state.courses.isEmpty) {
      return EmptyStateView(
        icon: Icons.search_off,
        title: 'No Courses Found',
        message: 'Try another course name, code or department.',
        actionLabel: 'Clear Filters',
        onActionPressed: () {
          _searchController.clear();

          _runUpdate((cubit) async {
            await cubit.updateSearchQuery('');
            if (!mounted) return;
            await cubit.filterByDepartment(null);
          });
        },
      );
    }

    return RefreshIndicator(
      color: AppColors.accentTurquoise,
      onRefresh: _loadCourses,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: state.courses.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _buildCourseCard(state.courses[index]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: BlocBuilder<CoursesCubit, CoursesState>(
          builder: (context, state) {
            return Column(
              children: [
                RotaWaveHeader(
                  title: 'University Courses',
                  subtitle: 'Browse verified English lecture notes by course',
                  trailing: IconButton(
                    tooltip: 'Saved Notes',
                    icon: const Icon(
                      Icons.bookmark_outline,
                      color: AppColors.textOnNavy,
                    ),
                    onPressed: () => context.push(RouteNames.savedNotesPath),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSearchAndSortBar(state),
                      const SizedBox(height: 12),
                      _buildDepartmentFilter(state),
                      const SizedBox(height: 12),
                      Text(
                        'Sort: ${state.sortOption.displayLabel}',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      if (!_isUpdating && state.status == CoursesStatus.loaded)
                        Text(
                          '${state.courses.length} Courses',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryNavy,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(child: _buildCourseList(state)),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
