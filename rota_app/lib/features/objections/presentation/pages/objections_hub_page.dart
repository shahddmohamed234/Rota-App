import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/enums/objection_status.dart';
import '../../../../core/router/route_names.dart';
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

  Widget _buildIdentityBadge(BuildContext context, String userName) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
              Icons.person_outline_rounded,
              size: 14,
              color: AppColors.accentSky,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Viewing as: $userName',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.primaryNavy,
                fontWeight: FontWeight.w600,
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

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pageHorizontalPadding,
      ),
      child: Row(
        children: [
          for (var i = 0; i < scopes.length; i++)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
              child: ChoiceChip(
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                label: Text(scopes.values.elementAt(i)),
                selected: state.scopeFilter == scopes.keys.elementAt(i),
                selectedColor: AppColors.accentSkySurface,
                onSelected: disabled
                    ? null
                    : (_) {
                        context.read<ObjectionsCubit>().setScopeFilter(
                          scopes.keys.elementAt(i),
                          currentUserId: userId,
                        );
                      },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusFilters(
    ObjectionsState state,
    String userId,
    bool disabled,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.pageHorizontalPadding,
      ),
      child: Row(
        children: [
          ChoiceChip(
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            label: const Text('All'),
            selected: state.statusFilter == null,
            selectedColor: AppColors.accentSkySurface,
            onSelected: disabled
                ? null
                : (_) {
                    context.read<ObjectionsCubit>().setStatusFilter(
                      null,
                      currentUserId: userId,
                    );
                  },
          ),
          for (final status in ObjectionStatus.values)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: ChoiceChip(
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                label: Text(status.displayLabel),
                selected: state.statusFilter == status,
                selectedColor: _statusColor(status).withValues(alpha: 0.16),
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
      ),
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
      color: AppColors.accentSky,
      onRefresh: _loadObjections,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.pageHorizontalPadding,
          0,
          AppDimensions.pageHorizontalPadding,
          AppDimensions.spaceLG,
        ),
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
    final textTheme = Theme.of(context).textTheme;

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
                    padding: const EdgeInsets.only(top: 14, bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.pageHorizontalPadding,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'OCR Objections Hub',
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
                              const SizedBox(height: 2),
                              Text(
                                'Human-in-the-Loop OCR quality control & owner approvals',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (user != null) ...[
                                const SizedBox(height: 8),
                                _buildIdentityBadge(context, user.fullName),
                              ],
                            ],
                          ),
                        ),
                        if (user != null) ...[
                          const SizedBox(height: 12),
                          _buildScopeFilters(state, user.id, filtersDisabled),
                          const SizedBox(height: 6),
                          _buildStatusFilters(state, user.id, filtersDisabled),
                        ],
                      ],
                    ),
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
                    if (!filtersDisabled)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppDimensions.pageHorizontalPadding,
                          10,
                          AppDimensions.pageHorizontalPadding,
                          8,
                        ),
                        child: Row(
                          children: [
                            Text(
                              '${state.filteredObjections.length} '
                              '${state.filteredObjections.length == 1 ? 'Objection' : 'Objections'}',
                              style: textTheme.labelLarge?.copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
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