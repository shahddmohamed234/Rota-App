import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/date_time_helper.dart';
import '../../../auth/domain/entities/user_entity.dart';

class HomeGreetingHeader extends StatelessWidget {
  const HomeGreetingHeader({
    super.key,
    required this.user,
    required this.pendingOwnerObjectionsCount,
    required this.onSearchBarTap,
    this.onSearchSubmitted,
    required this.onPendingObjectionsTap,
  });

  final UserEntity user;
  final int pendingOwnerObjectionsCount;
  final VoidCallback onSearchBarTap;
  final ValueChanged<String>? onSearchSubmitted;
  final VoidCallback onPendingObjectionsTap;

  static const String _searchHint =
      'Search notes, courses, or inside OCR text...';
  static const Color _warningText = Color(0xFF92400E);

  String _initials(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'R';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final count = pendingOwnerObjectionsCount;
    final objections = count == 1 ? 'Objection' : 'Objections';
    final submitSearch = onSearchSubmitted;
    final greeting =
        '${DateTimeHelper.getTimeOfDayGreeting()}, ${user.fullName}';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFEAF4FC)],
        ),
        border: Border(bottom: BorderSide(color: AppColors.dividerBorder)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.pageHorizontalPadding,
        AppDimensions.spaceMD,
        AppDimensions.pageHorizontalPadding,
        AppDimensions.pageHorizontalPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSkySurface,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(AppDimensions.radiusPill),
                        ),
                        border: Border.all(
                          color: const Color(0xFFBAE6FD),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_rounded,
                            size: 14,
                            color: AppColors.accentSky,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              '${user.department} • ${user.email}',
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
                    ),
                    const SizedBox(height: 10),
                    Semantics(
                      header: true,
                      child: Text(
                        greeting,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.headlineMedium?.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          height: 1.18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSM),
              ExcludeSemantics(
                child: Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryNavy,
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                    border: Border.all(
                      color: AppColors.accentSky.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                    boxShadow: AppColors.softCardShadows,
                  ),
                  child: Text(
                    _initials(user.fullName),
                    style: textTheme.labelLarge?.copyWith(
                      color: AppColors.textOnNavy,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (count > 0) ...[
            const SizedBox(height: AppDimensions.spaceMD),
            Material(
              color: AppColors.warningSurface,
              shape: RoundedRectangleBorder(
                borderRadius: const BorderRadius.all(Radius.circular(14)),
                side: BorderSide(
                  color: AppColors.warningAmber.withValues(alpha: 0.45),
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPendingObjectionsTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceSM,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface.withValues(alpha: 0.8),
                          borderRadius: const BorderRadius.all(
                            Radius.circular(10),
                          ),
                        ),
                        child: const Icon(
                          Icons.rate_review_outlined,
                          size: 17,
                          color: _warningText,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '$count OCR $objections Awaiting Your Owner Approval',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelMedium?.copyWith(
                            color: _warningText,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceXS),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 13,
                        color: _warningText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AppDimensions.spaceMD),
          if (submitSearch == null)
            Semantics(
              button: true,
              label: _searchHint,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(14)),
                  boxShadow: AppColors.softCardShadows,
                ),
                child: Material(
                  color: AppColors.cardSurface,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(14)),
                    side: BorderSide(color: AppColors.dividerBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onSearchBarTap,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 50),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: AppDimensions.spaceSM,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: AppColors.accentSky,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _searchHint,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppDimensions.spaceXS),
                            ExcludeSemantics(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.accentSkySurface,
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(7),
                                  ),
                                ),
                                child: Text(
                                  'OCR',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.accentSky,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            TextField(
              textInputAction: TextInputAction.search,
              onSubmitted: (value) {
                final query = value.trim();
                if (query.isNotEmpty) {
                  submitSearch(query);
                }
              },
              decoration: const InputDecoration(
                labelText: 'Search the library',
                floatingLabelStyle: TextStyle(color: AppColors.accentSky),
                hintText: _searchHint,
                hintMaxLines: 2,
                filled: true,
                fillColor: AppColors.cardSurface,
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.accentSky,
                ),
              ),
            ),
        ],
      ),
    );
  }
}