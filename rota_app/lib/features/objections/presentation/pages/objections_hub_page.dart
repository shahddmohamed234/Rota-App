/*
 * ============================================================================
 * FILE: lib/features/objections/presentation/pages/objections_hub_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Main Tab 3 screen (`Objections`) displaying all Human-in-the-Loop OCR
 * Objections across ROTA, with status filter chips (`All`, `In Review`,
 * `Resolved`, `Rejected`), role scope tabs (`All`, `On My Notes (Owner)`,
 * `Submitted By Me`), and `ObjectionListCard` items navigating to
 * `ObjectionReviewDetailPage`.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/enums/objection_status.dart`
 * - `lib/core/router/route_names.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/core/widgets/state_views/empty_state_view.dart`
 * - `lib/core/widgets/state_views/error_state_view.dart`
 * - `lib/core/widgets/state_views/loading_state_view.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/auth/presentation/cubit/auth_state.dart`
 * - `lib/features/objections/presentation/cubit/objections_cubit.dart`
 * - `lib/features/objections/presentation/cubit/objections_state.dart`
 * - `lib/features/objections/presentation/widgets/objection_list_card.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 4 (Human-in-the-Loop OCR Objections & Note Owner Approval):
 *   - Displays active student identity badge (`"Viewing as: ${user.fullName}"`).
 *   - Highlights objections awaiting the current Note Owner's approval under
 *     `On My Notes (Owner)`.
 *   - Automatically refreshes when the user switches between Student A and
 *     Student B via the Profile Demo Account Switcher.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ObjectionsHubPage extends StatefulWidget`:
 *    - In `initState()`, calls `context.read<ObjectionsCubit>().loadObjections(currentUserId: currentUserId)`.
 *    - Includes a `BlocListener<AuthCubit, AuthState>` so switching demo accounts immediately reloads and re-evaluates Note Owner permissions.
 * 2. UI Sections:
 *    - `RotaWaveHeader(title: 'OCR Objections Hub', subtitle: 'Human-in-the-Loop OCR quality control & owner approvals')`
 *    - Role Scope Selector Bar (`All Objections`, `On My Notes (Owner)`, `Submitted By Me`) calling `cubit.setScopeFilter(...)`.
 *    - Status Filter Chips Row (`All`, `In Review`, `Resolved`, `Rejected`) calling `cubit.setStatusFilter(...)`.
 *    - `BlocBuilder<ObjectionsCubit, ObjectionsState>`:
 *      - Renders `LoadingStateView`, `ErrorStateView`, `EmptyStateView`, or `ListView.separated` of `ObjectionListCard` items.
 *      - Tapping an `ObjectionListCard` navigates to `/objections/detail/${objection.id}`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ObjectionsHubPage` with role scope tabs, status filter chips, and `ObjectionListCard` list.
 * - [ ] Listen to `AuthCubit` changes so Demo Account switches immediately refresh owner badges.
 * ============================================================================
 */

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/widgets/rota_wave_header.dart';
import '../../../../core/widgets/state_views/empty_state_view.dart';
import '../../../../core/widgets/state_views/error_state_view.dart';
import '../../../../core/widgets/state_views/loading_state_view.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../../domain/entities/objection_entity.dart';
import '../cubit/objections_cubit.dart';
import '../cubit/objections_state.dart';
import '../widgets/objection_list_card.dart';

class ObjectionsHubPage extends StatefulWidget {
  const ObjectionsHubPage({super.key});

  @override
  State<ObjectionsHubPage> createState() => _ObjectionsHubPageState();
}

class _ObjectionsHubPageState extends State<ObjectionsHubPage> {
  bool _isLoading = false;
  bool _reloadRequested = false;
  String? _loadedUserId;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadObjections();
      }
    });
  }

  bool _isActionInProgress(ObjectionsState state) {
    return state.status == ObjectionsCubitStatus.submitting ||
        state.status == ObjectionsCubitStatus.reviewing;
  }

  Future<void> _loadObjections() async {
    if (!mounted) return;

    if (_isLoading) {
      _reloadRequested = true;
      return;
    }

    final cubit = context.read<ObjectionsCubit>();

    if (_isActionInProgress(cubit.state)) {
      _reloadRequested = true;
      return;
    }

    setState(() => _isLoading = true);

    try {
      do {
        _reloadRequested = false;

        final user = context.read<AuthCubit>().state.currentUser;

        if (user == null) {
          _loadedUserId = null;
          break;
        }

        await cubit.loadObjections(currentUserId: user.id);

        if (!mounted) return;

        final activeUser = context.read<AuthCubit>().state.currentUser;

        if (activeUser?.id == user.id) {
          _loadedUserId = user.id;
        } else {
          _loadedUserId = null;
          _reloadRequested = true;
        }
      } while (_reloadRequested && mounted);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openObjection(ObjectionEntity objection) async {
    if (_isLoading ||
        _isActionInProgress(context.read<ObjectionsCubit>().state)) {
      return;
    }

    await context.push(RouteNames.objectionDetail(objection.id));

    if (mounted) {
      await _loadObjections();
    }
  }

  Color _statusColor(ObjectionStatus status) {
    return switch (status) {
      ObjectionStatus.inReview => AppColors.warningAmber,
      ObjectionStatus.resolved => AppColors.successGreen,
      ObjectionStatus.rejected => AppColors.errorRed,
    };
  }

  Widget _buildIdentityBadge(String userName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accentTurquoiseSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.person_outline, color: AppColors.primaryNavy),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Viewing as: $userName',
              style: const TextStyle(
                color: AppColors.primaryNavy,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScopeFilters(
    ObjectionsState state,
    String userId,
    bool disabled,
  ) {
    const scopes = {
      ObjectionScopeFilter.all: 'All Objections',
      ObjectionScopeFilter.onMyNotesToReview: 'On My Notes (Owner)',
      ObjectionScopeFilter.submittedByMe: 'Submitted By Me',
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: scopes.entries.map((entry) {
        return ChoiceChip(
          label: Text(entry.value),
          selected: state.scopeFilter == entry.key,
          selectedColor: AppColors.accentTurquoiseSurface,
          onSelected: disabled
              ? null
              : (_) {
                  context.read<ObjectionsCubit>().setScopeFilter(
                    entry.key,
                    currentUserId: userId,
                  );
                },
        );
      }).toList(),
    );
  }

  Widget _buildStatusFilters(
    ObjectionsState state,
    String userId,
    bool disabled,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('All'),
          selected: state.statusFilter == null,
          onSelected: disabled
              ? null
              : (_) {
                  context.read<ObjectionsCubit>().setStatusFilter(
                    null,
                    currentUserId: userId,
                  );
                },
        ),
        ...ObjectionStatus.values.map(
          (status) => ChoiceChip(
            label: Text(status.displayLabel),
            selected: state.statusFilter == status,
            selectedColor: _statusColor(status).withValues(alpha: 0.15),
            onSelected: disabled
                ? null
                : (_) {
                    context.read<ObjectionsCubit>().setStatusFilter(
                      status,
                      currentUserId: userId,
                    );
                  },
          ),
        ),
      ],
    );
  }

  void _clearFilters(String userId) {
    final cubit = context.read<ObjectionsCubit>();

    cubit.setScopeFilter(ObjectionScopeFilter.all, currentUserId: userId);

    cubit.setStatusFilter(null, currentUserId: userId);
  }

  Widget _buildObjectionsList(ObjectionsState state, String userId) {
    if (_isLoading ||
        _loadedUserId != userId ||
        state.status == ObjectionsCubitStatus.initial ||
        state.status == ObjectionsCubitStatus.loading ||
        _isActionInProgress(state)) {
      return const LoadingStateView(message: 'Loading OCR objections...');
    }

    if (state.status == ObjectionsCubitStatus.error) {
      return ErrorStateView(
        message: state.errorMessage ?? 'Unable to load OCR objections.',
        onRetry: _loadObjections,
      );
    }

    final objections = state.filteredObjections;

    if (objections.isEmpty) {
      final hasFilters =
          state.statusFilter != null ||
          state.scopeFilter != ObjectionScopeFilter.all;

      return EmptyStateView(
        icon: Icons.fact_check_outlined,
        title: hasFilters ? 'No Matching Objections' : 'No Objections Yet',
        message: hasFilters
            ? 'Try changing the role or status filters.'
            : 'Submitted OCR correction objections '
                  'will appear here.',
        actionLabel: hasFilters ? 'Clear Filters' : 'Refresh',
        onActionPressed: hasFilters
            ? () => _clearFilters(userId)
            : _loadObjections,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadObjections,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: objections.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final objection = objections[index];

          return ObjectionListCard(
            objection: objection,
            currentUserId: userId,
            onTap: () => _openObjection(objection),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (previous, current) =>
          previous.currentUser?.id != current.currentUser?.id,
      listener: (context, state) {
        setState(() => _loadedUserId = null);
        _loadObjections();
      },
      child: BlocConsumer<ObjectionsCubit, ObjectionsState>(
        listenWhen: (previous, current) =>
            _isActionInProgress(previous) && !_isActionInProgress(current),
        listener: (context, state) {
          if (_reloadRequested && ModalRoute.of(context)?.isCurrent == true) {
            _loadObjections();
          }
        },
        builder: (context, state) {
          final user = context.watch<AuthCubit>().state.currentUser;

          final filtersDisabled =
              _isLoading ||
              _loadedUserId != user?.id ||
              state.status == ObjectionsCubitStatus.initial ||
              state.status == ObjectionsCubitStatus.loading ||
              state.status == ObjectionsCubitStatus.error ||
              _isActionInProgress(state);

          return Scaffold(
            backgroundColor: AppColors.scaffoldBackground,
            body: SafeArea(
              child: Column(
                children: [
                  const RotaWaveHeader(
                    title: 'OCR Objections Hub',
                    subtitle:
                        'Human-in-the-Loop OCR quality '
                        'control & owner approvals',
                  ),
                  if (user == null)
                    const Expanded(
                      child: EmptyStateView(
                        icon: Icons.person_outline,
                        title: 'No Active Student',
                        message: 'Please sign in to view objections.',
                      ),
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildIdentityBadge(user.fullName),
                          const SizedBox(height: 16),
                          const Text(
                            'Role Scope',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildScopeFilters(state, user.id, filtersDisabled),
                          const SizedBox(height: 16),
                          const Text(
                            'Filter by Status',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryNavy,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildStatusFilters(state, user.id, filtersDisabled),
                          const SizedBox(height: 12),
                          if (!filtersDisabled)
                            Text(
                              '${state.filteredObjections.length} '
                              'Objection(s)',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(child: _buildObjectionsList(state, user.id)),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
