/*
 * ============================================================================
 * FILE: lib/features/home/presentation/pages/home_dashboard_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Main Tab 0 screen (`Home`) presenting the student greeting header, full-text
 * OCR search bar, quick-action shortcuts, featured courses carousel, and
 * recently verified English lecture notes feed.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/auth/presentation/cubit/auth_state.dart`
 * - `lib/features/home/presentation/cubit/home_cubit.dart`
 * - `lib/features/home/presentation/cubit/home_state.dart`
 * - `lib/features/home/presentation/widgets/course_showcase_card.dart`
 * - `lib/features/home/presentation/widgets/home_greeting_header.dart`
 * - `lib/features/home/presentation/widgets/quick_actions_row.dart`
 * - `lib/features/home/presentation/widgets/recent_note_tile.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate): Listens to `AuthCubit` and displays the active
 *   `.edu` student profile (automatically refreshing when the Demo Account
 *   Switcher toggles between Student A and Student B).
 * - Rule 4 (Note Owner Approval Alert): Surfaces a direct banner when the
 *   current user has `In Review` OCR objections on their notes.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class HomeDashboardPage extends StatefulWidget`:
 *    - In `initState()`, loads dashboard for `authCubit.state.currentUser?.id`.
 *    - Includes a `BlocListener<AuthCubit, AuthState>` that re-runs `homeCubit.loadDashboard(...)` whenever `currentUser?.id` changes (e.g., via Demo Account Switcher).
 * 2. UI Sections inside `RefreshIndicator` + `SingleChildScrollView`:
 *    - `HomeGreetingHeader` (tapping search bar navigates to `RouteNames.globalSearchPath`).
 *    - `QuickActionsRow` (navigating to Upload tab, Global Search, Saved Notes, and Objections tab).
 *    - `"Featured Courses"` section header + horizontal `ListView.separated` of `CourseShowcaseCard` items.
 *    - `"Recently Verified English Notes"` section header + vertical list of `RecentNoteTile` items (tapping opens `/courses/note/${note.id}`).
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `HomeDashboardPage` composing `HomeGreetingHeader`, `QuickActionsRow`, `CourseShowcaseCard`, and `RecentNoteTile`.
 * - [ ] Reload dashboard automatically when `AuthCubit` switches demo accounts.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../../courses/domain/entities/course_entity.dart';
import '../../../courses/domain/entities/note_entity.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/course_showcase_card.dart';
import '../widgets/home_greeting_header.dart';
import '../widgets/quick_actions_row.dart';
import '../widgets/recent_note_tile.dart';

class HomeDashboardPage extends StatefulWidget {
  const HomeDashboardPage({super.key});

  @override
  State<HomeDashboardPage> createState() => _HomeDashboardPageState();
}

class _HomeDashboardPageState extends State<HomeDashboardPage> {
  bool _isLoadingDashboard = false;
  bool _reloadRequested = false;
  String? _loadedUserId;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    if (_isLoadingDashboard) {
      _reloadRequested = true;
      return;
    }

    _isLoadingDashboard = true;

    try {
      do {
        _reloadRequested = false;

        if (!mounted) return;

        final user = context.read<AuthCubit>().state.currentUser;

        if (user == null) {
          _loadedUserId = null;
          return;
        }

        _loadedUserId = null;

        await context.read<HomeCubit>().loadDashboard(currentUserId: user.id);

        if (!mounted) return;

        final activeUser = context.read<AuthCubit>().state.currentUser;

        if (activeUser?.id == user.id) {
          setState(() {
            _loadedUserId = user.id;
          });
        } else {
          _reloadRequested = true;
        }
      } while (_reloadRequested && mounted);
    } finally {
      _isLoadingDashboard = false;
    }
  }

  Widget _buildGreetingHeader(UserEntity user, int pendingCount) {
    return HomeGreetingHeader(
      user: user,
      pendingOwnerObjectionsCount: pendingCount,
      onSearchBarTap: () => context.push(RouteNames.globalSearchPath),
      onPendingObjectionsTap: () => context.go(RouteNames.objectionsPath),
    );
  }

  Widget _buildQuickActions(int pendingCount) {
    return QuickActionsRow(
      onUploadTap: () => context.go(RouteNames.uploadPath),
      onSearchTap: () => context.push(RouteNames.globalSearchPath),
      onSavedNotesTap: () => context.push(RouteNames.savedNotesPath),
      onObjectionsTap: () => context.go(RouteNames.objectionsPath),
      pendingObjectionsCount: pendingCount,
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title, {
    int? count,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.pageHorizontalPadding,
        AppDimensions.spaceLG,
        AppDimensions.pageHorizontalPadding,
        AppDimensions.spaceSM,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: AppDimensions.spaceXS),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: const BoxDecoration(
                color: AppColors.elevatedSurface,
                borderRadius: BorderRadius.all(
                  Radius.circular(AppDimensions.radiusPill),
                ),
              ),
              child: Text(
                '$count',
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCourseCard(CourseEntity course) {
    return CourseShowcaseCard(
      course: course,
      onTap: () => context.push(RouteNames.courseDetail(course.id)),
    );
  }

  Widget _buildRecentNote(NoteEntity note) {
    return RecentNoteTile(
      note: note,
      onTap: () => context.push(RouteNames.noteReader(note.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.currentUser?.id != current.currentUser?.id,
      listener: (context, state) {
        _loadedUserId = null;
        _loadDashboard();
      },
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          final user = context.watch<AuthCubit>().state.currentUser;

          if (user == null) {
            return const Scaffold(
              body: EmptyStateView(
                icon: Icons.person_outline,
                title: 'No Active Session',
                message: 'Please sign in to continue.',
              ),
            );
          }

          final isCurrentUser = _loadedUserId == user.id;

          final isLoading =
              !isCurrentUser ||
              state.status == HomeStatus.initial ||
              state.status == HomeStatus.loading;

          final hasError = isCurrentUser && state.status == HomeStatus.error;

          final summary = !isLoading && !hasError ? state.summary : null;

          final pendingCount = summary?.pendingObjectionsOnMyNotesCount ?? 0;

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: RefreshIndicator(
                color: AppColors.accentTurquoise,
                onRefresh: _loadDashboard,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(
                        bottom: AppDimensions.spaceLG,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildGreetingHeader(user, pendingCount),
                          _buildSectionTitle(context, 'Quick Actions'),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppDimensions.pageHorizontalPadding,
                            ),
                            child: _buildQuickActions(pendingCount),
                          ),
                          if (isLoading)
                            const Padding(
                              padding: EdgeInsets.only(
                                top: AppDimensions.spaceMD,
                              ),
                              child: LoadingStateView(
                                message: 'Loading your dashboard...',
                              ),
                            )
                          else if (hasError)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppDimensions.spaceMD,
                              ),
                              child: ErrorStateView(
                                message:
                                    state.errorMessage ??
                                    'Unable to load dashboard.',
                                onRetry: _loadDashboard,
                              ),
                            )
                          else if (summary == null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppDimensions.spaceMD,
                              ),
                              child: EmptyStateView(
                                title: 'Dashboard Unavailable',
                                message: 'Refresh to load your dashboard.',
                                actionLabel: 'Refresh',
                                onActionPressed: _loadDashboard,
                              ),
                            )
                          else ...[
                            _buildSectionTitle(
                              context,
                              'Featured Courses',
                              count: summary.featuredCourses.length,
                            ),
                            if (summary.featuredCourses.isEmpty)
                              const EmptyStateView(
                                icon: Icons.school_outlined,
                                title: 'No Featured Courses',
                                message: 'Available courses will appear here.',
                              )
                            else
                              SizedBox(
                                height: 196,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal:
                                        AppDimensions.pageHorizontalPadding,
                                  ),
                                  itemCount: summary.featuredCourses.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(
                                        width: AppDimensions.spaceSM,
                                      ),
                                  itemBuilder: (context, index) =>
                                      _buildCourseCard(
                                        summary.featuredCourses[index],
                                      ),
                                ),
                              ),
                            _buildSectionTitle(
                              context,
                              'Recently Verified English Notes',
                              count: summary.recentNotes.length,
                            ),
                            if (summary.recentNotes.isEmpty)
                              const EmptyStateView(
                                icon: Icons.description_outlined,
                                title: 'No Recent Notes',
                                message:
                                    'Verified English notes will appear here.',
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal:
                                      AppDimensions.pageHorizontalPadding,
                                ),
                                child: Column(
                                  children: [
                                    for (final note in summary.recentNotes)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        child: _buildRecentNote(note),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
              ),
            ),
          );
        },
      ),
    );
  }
}
