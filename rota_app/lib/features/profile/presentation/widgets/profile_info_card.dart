/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/widgets/profile_info_card.dart
 * OWNER: Developer 2 (UI/UX & Design Lead)
 * PHASE: Phase 2 — Local Data Layer, Cubits, Feature Widgets
 * ============================================================================
 *
 * PURPOSE:
 * Renders the student's academic identity card at the top of `ProfilePage`,
 * displaying their avatar initials, full name, verified `.edu` email badge,
 * university, department, and current semester (with zero Karma points).
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/features/auth/domain/entities/user_entity.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate) & UI Identity Constraint: Displays the verified
 *   `.edu` / `.edu.tr` badge and academic metadata with strictly NO Karma points.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ProfileInfoCard extends StatelessWidget`:
 *    - Properties:
 *      - `final UserEntity user;`
 *      - `final VoidCallback onEditTap;`
 * 2. Layout:
 *    - Rounded white card with circular Navy/Turquoise avatar (`user.initials`),
 *      bold `user.fullName`, green/turquoise `"Verified .edu Student"` badge,
 *      `user.email`, `"${user.university} • ${user.department} (Semester ${user.semester})"`,
 *      and trailing `"Edit"` `IconButton(icon: Icon(Icons.edit_outlined), onPressed: onEditTap)`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [x] Implement `ProfileInfoCard` displaying `UserEntity` details without Karma points.
 * ============================================================================
 */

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
    final detailsStyle = textTheme.bodyMedium?.copyWith(
      color: AppColors.textSecondary,
    );

    return Card(
      color: AppColors.cardSurface,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceMD),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: AppDimensions.radiusLG,
                    backgroundColor: AppColors.primaryNavy,
                    foregroundColor: AppColors.accentTurquoiseLight,
                    child: initials.isEmpty
                        ? const Icon(Icons.person_outline)
                        : Padding(
                            padding: const EdgeInsets.all(
                              AppDimensions.spaceXS,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(initials),
                            ),
                          ),
                  ),
                ),
                Tooltip(
                  message: 'Edit profile',
                  excludeFromSemantics: true,
                  child: IconButton(
                    color: AppColors.primaryNavy,
                    style: IconButton.styleFrom(
                      minimumSize: const Size.square(kMinInteractiveDimension),
                      tapTargetSize: MaterialTapTargetSize.padded,
                      visualDensity: VisualDensity.standard,
                    ),
                    onPressed: onEditTap,
                    icon: const Icon(
                      Icons.edit_outlined,
                      semanticLabel: 'Edit profile',
                    ),
                  ),
                ),
              ],
            ),
            if (name.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spaceSM),
              Text(
                name,
                style: textTheme.titleLarge?.copyWith(
                  color: AppColors.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            if (Validators.isValidEduEmail(email)) ...[
              const SizedBox(height: AppDimensions.spaceXS),
              DecoratedBox(
                decoration: const ShapeDecoration(
                  color: AppColors.accentTurquoiseSurface,
                  shape: StadiumBorder(),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceSM,
                    vertical: AppDimensions.spaceXXS,
                  ),
                  child: Text(
                    'Academic email',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryNavy,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
            if (email.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spaceXS),
              Text(email, style: detailsStyle),
            ],
            if (academicDetails.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spaceXS),
              Text(academicDetails, style: detailsStyle),
            ],
          ],
        ),
      ),
    );
  }
}
