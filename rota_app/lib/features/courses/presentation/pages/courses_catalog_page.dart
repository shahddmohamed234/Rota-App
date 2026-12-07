import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/course_sort_option.dart';
import '../../../../core/router/route_names.dart';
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

  _CoursePalette _paletteFor(CourseEntity course) {
    final String key = '${course.code} ${course.department}'.toUpperCase();
    if (key.contains('MATH')) {
      return const _CoursePalette(
        accent: Color(0xFFD97706),
        surface: Color(0xFFFEF3C7),
        border: Color(0xFFFDE68A),
      );
    }
    if (key.contains('AI') ||
        key.contains('COMP305') ||
        key.contains('MACHINE')) {
      return const _CoursePalette(
        accent: Color(0xFF059669),
        surface: Color(0xFFD1FAE5),
        border: Color(0xFFA7F3D0),
      );
    }
    if (key.contains('SOFTWARE') || key.contains('COMP301')) {
      return const _CoursePalette(
        accent: AppColors.accentSky,
        surface: AppColors.accentSkySurface,
        border: Color(0xFFBAE6FD),
      );
    }
    if (key.contains('COMP302') || key.contains('OPERATING')) {
      return const _CoursePalette(
        accent: Color(0xFF4F46E5),
        surface: Color(0xFFE0E7FF),
        border: Color(0xFFC7D2FE),
      );
    }

    const List<_CoursePalette> fallbackPalettes = <_CoursePalette>[
      _CoursePalette(
        accent: AppColors.accentSky,
        surface: AppColors.accentSkySurface,
        border: Color(0xFFBAE6FD),
      ),
      _CoursePalette(
        accent: Color(0xFF0F766E),
        surface: Color(0xFFCCFBF1),
        border: Color(0xFF99F6E4),
      ),
      _CoursePalette(
        accent: Color(0xFF4F46E5),
        surface: Color(0xFFE0E7FF),
        border: Color(0xFFC7D2FE),
      ),
      _CoursePalette(
        accent: Color(0xFFD97706),
        surface: Color(0xFFFEF3C7),
        border: Color(0xFFFDE68A),
      ),
    ];

    final int hash = course.code.codeUnits.fold<int>(0, (int a, int b) => a + b);
    return fallbackPalettes[hash % fallbackPalettes.length];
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
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.accentSky,
              ),
              suffixIcon: IconButton(
                tooltip: 'Clear search',
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: _searchController.text.isEmpty
                      ? AppColors.textMuted
                      : AppColors.textSecondary,
                ),
                onPressed: _clearSearch,
              ),
              filled: true,
              fillColor: AppColors.cardSurface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceMD,
                vertical: 13,
              ),
            ),
          ),
        ),
        const SizedBox(width: AppDimensions.spaceXS),
        Container(
          decoration: const BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.all(Radius.circular(13)),
            border: Border.fromBorderSide(
              BorderSide(color: AppColors.dividerBorder),
            ),
            boxShadow: AppColors.softCardShadows,
          ),
          child: PopupMenuButton<CourseSortOption>(
            tooltip: 'Sort courses',
            enabled: !_isUpdating,
            initialValue: state.sortOption,
            color: AppColors.cardSurface,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
              side: BorderSide(color: AppColors.dividerBorder),
            ),
            icon: const Icon(
              Icons.tune_rounded,
              color: AppColors.primaryNavy,
              size: 20,
            ),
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
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pageHorizontalPadding,
      ),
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
              padding: const EdgeInsets.only(left: AppDimensions.spaceXS),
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

  Widget _buildCourseCard(BuildContext context, CourseEntity course) {
    final textTheme = Theme.of(context).textTheme;
    final palette = _paletteFor(course);
    final inlineMetadata = [
      if (course.department.trim().isNotEmpty) course.department.trim(),
      if (course.semester > 0) 'Semester ${course.semester}',
    ].join(' • ');
    final noteLabel = course.notesCount == 1 ? 'English Note' : 'English Notes';
    final discussionLabel = course.discussionsCount == 1
        ? 'Discussion'
        : 'Discussions';

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        margin: EdgeInsets.zero,
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: InkWell(
          onTap: () async {
            await context.push(RouteNames.courseDetail(course.id));

            if (mounted) {
              await _loadCourses();
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 4, color: palette.accent),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: const BorderRadius.all(
                              Radius.circular(8),
                            ),
                            border: Border.all(color: palette.border),
                          ),
                          child: Text(
                            course.code,
                            style: textTheme.labelMedium?.copyWith(
                              color: palette.accent,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            inlineMetadata,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.spaceXS),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: palette.accent,
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Text(
                      course.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.25,
                        height: 1.25,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      course.instructorName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 11),
                    const Divider(height: 1, color: AppColors.dividerBorder),
                    const SizedBox(height: 9),
                    Wrap(
                      spacing: AppDimensions.spaceMD,
                      runSpacing: 6,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.description_outlined,
                              size: 15,
                              color: palette.accent,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${course.notesCount} $noteLabel',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.primaryNavy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.forum_outlined,
                              size: 15,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${course.discussionsCount} $discussionLabel',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseList(BuildContext context, CoursesState state) {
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
        icon: Icons.search_off_rounded,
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
      color: AppColors.accentSky,
      onRefresh: _loadCourses,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.pageHorizontalPadding,
          0,
          AppDimensions.pageHorizontalPadding,
          AppDimensions.spaceLG,
        ),
        itemCount: state.courses.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) =>
            _buildCourseCard(context, state.courses[index]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: BlocBuilder<CoursesCubit, CoursesState>(
          builder: (context, state) {
            return Column(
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
                  padding: const EdgeInsets.only(
                    top: AppDimensions.spaceMD,
                    bottom: AppDimensions.spaceSM,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.pageHorizontalPadding,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Text(
                                      'University Courses',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.headlineSmall?.copyWith(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.45,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Browse verified English lecture notes by course',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spaceSM),
                            IconButton(
                              tooltip: 'Saved Notes',
                              style: IconButton.styleFrom(
                                backgroundColor: AppColors.cardSurface,
                                foregroundColor: AppColors.accentSky,
                                side: const BorderSide(
                                  color: AppColors.dividerBorder,
                                ),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(12),
                                  ),
                                ),
                                minimumSize: const Size(42, 42),
                                tapTargetSize: MaterialTapTargetSize.padded,
                              ),
                              icon: const Icon(
                                Icons.bookmarks_outlined,
                                size: 20,
                              ),
                              onPressed: () =>
                                  context.push(RouteNames.savedNotesPath),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.pageHorizontalPadding,
                        ),
                        child: _buildSearchAndSortBar(state),
                      ),
                      const SizedBox(height: 10),
                      _buildDepartmentFilter(state),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.pageHorizontalPadding,
                    AppDimensions.spaceSM,
                    AppDimensions.pageHorizontalPadding,
                    10,
                  ),
                  child: Row(
                    children: [
                      if (!_isUpdating && state.status == CoursesStatus.loaded)
                        Text(
                          '${state.courses.length} '
                          '${state.courses.length == 1 ? 'Course' : 'Courses'}',
                          style: textTheme.labelLarge?.copyWith(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          'Sort: ${state.sortOption.displayLabel}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _buildCourseList(context, state)),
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

class _CoursePalette {
  const _CoursePalette({
    required this.accent,
    required this.surface,
    required this.border,
  });

  final Color accent;
  final Color surface;
  final Color border;
}