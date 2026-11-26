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
 * - [ ] Implement `ProfileInfoCard` displaying `UserEntity` details without Karma points.
 * ============================================================================
 */
