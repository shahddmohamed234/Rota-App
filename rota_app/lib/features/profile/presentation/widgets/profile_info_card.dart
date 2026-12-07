import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../auth/domain/entities/user_entity.dart';

class ProfileInfoCard extends StatelessWidget {
  const ProfileInfoCard({
    super.key,
    required this.user,
    required this.onEditTap,
  });

  final UserEntity user;
  final VoidCallback onEditTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final name = user.fullName.trim();
    final email = user.email.trim();
    final initials = user.initials;
    final university = user.university.trim();
    final department = user.department.trim();
    final affiliation = [
      if (university.isNotEmpty) university,
      if (department.isNotEmpty) department,
    ].join(' • ');
    final semester = user.semester > 0 ? 'Semester ${user.semester}' : '';
    final academicDetails = switch ((affiliation.isEmpty, semester.isEmpty)) {
      (true, _) => semester,
      (_, true) => affiliation,
      _ => '$affiliation ($semester)',
    };
    final isVerifiedEdu = Validators.isValidEduEmail(email);

    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        boxShadow: AppColors.softCardShadows,
      ),
      child: Card(
        color: AppColors.cardSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(18)),
          side: BorderSide(color: AppColors.dividerBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(height: 4.5, color: AppColors.accentSky),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFF2F8FF), Color(0xFFFFFFFF)],
                ),
              ),
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.primaryNavy,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(16),
                        ),
                        border: Border.all(
                          color: AppColors.accentSky.withValues(alpha: 0.45),
                          width: 1.5,
                        ),
                      ),
                      child: initials.isEmpty
                          ? const Icon(
                              Icons.person_outline_rounded,
                              color: AppColors.accentTurquoiseLight,
                              size: 25,
                            )
                          : Padding(
                              padding: const EdgeInsets.all(6),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  initials,
                                  style: textTheme.titleMedium?.copyWith(
                                    color: AppColors.textOnNavy,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (name.isNotEmpty)
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleLarge?.copyWith(
                              fontSize: 18,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                              height: 1.2,
                            ),
                          ),
                        if (isVerifiedEdu) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3.5,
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
                                const ExcludeSemantics(
                                  child: Icon(
                                    Icons.verified_rounded,
                                    size: 13,
                                    color: AppColors.accentSky,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Academic email',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.accentSky,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceXS),
                  Tooltip(
                    message: 'Edit profile',
                    excludeFromSemantics: true,
                    child: IconButton(
                      color: AppColors.accentSky,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.cardSurface,
                        side: const BorderSide(color: AppColors.dividerBorder),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        minimumSize: const Size.square(40),
                        tapTargetSize: MaterialTapTargetSize.padded,
                        visualDensity: VisualDensity.standard,
                      ),
                      onPressed: onEditTap,
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 19,
                        semanticLabel: 'Edit profile',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (email.isNotEmpty || academicDetails.isNotEmpty) ...[
              const Divider(height: 1, color: AppColors.dividerBorder),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spaceMD,
                  12,
                  AppDimensions.spaceMD,
                  14,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (email.isNotEmpty)
                      Row(
                        children: [
                          ExcludeSemantics(
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: const BoxDecoration(
                                color: AppColors.accentSkySurface,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(7),
                                ),
                              ),
                              child: const Icon(
                                Icons.email_outlined,
                                size: 14,
                                color: AppColors.accentSky,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (academicDetails.isNotEmpty) ...[
                      if (email.isNotEmpty) const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExcludeSemantics(
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: const BoxDecoration(
                                color: AppColors.elevatedSurface,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(7),
                                ),
                              ),
                              child: const Icon(
                                Icons.school_outlined,
                                size: 14,
                                color: AppColors.primaryNavy,
                              ),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                academicDetails,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                  height: 1.38,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}