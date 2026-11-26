/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/pages/edit_profile_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Allows the authenticated student to edit their full name, university,
 * department, semester, and student number while keeping their verified `.edu`
 * email address read-only.
 *
 * DEPENDS ON (Must be ready before implementing):
 * - `lib/core/constants/app_colors.dart`
 * - `lib/core/constants/app_dimensions.dart`
 * - `lib/core/utils/validators.dart`
 * - `lib/core/widgets/rota_primary_button.dart`
 * - `lib/core/widgets/rota_wave_header.dart`
 * - `lib/features/auth/presentation/cubit/auth_cubit.dart`
 * - `lib/features/auth/presentation/widgets/auth_text_field.dart`
 * - `lib/features/profile/presentation/cubit/profile_cubit.dart`
 * - `lib/features/profile/presentation/cubit/profile_state.dart`
 *
 * BUSINESS RULES ENFORCED:
 * - Rule 1 (.edu Domain Gate): The verified `.edu` / `.edu.tr` email is shown
 *   as a read-only verified field so a user cannot change their email to a
 *   non-educational domain post-registration.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class EditProfilePage extends StatefulWidget`:
 *    - Pre-populates `_fullNameController`, `_emailController` (`readOnly: true`), `_universityController`, `_departmentController`, `_studentNumberController`, and `_selectedSemester` from `context.read<AuthCubit>().state.currentUser!`.
 * 2. Form & Submission:
 *    - Validates inputs and calls `context.read<ProfileCubit>().updateProfile(...)`.
 *    - `BlocListener<ProfileCubit, ProfileState>`: on `ProfileStatus.updateSuccess`, shows a green `SnackBar` and calls `context.pop()`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `EditProfilePage` with pre-populated controllers and `ProfileCubit.updateProfile` binding.
 * ============================================================================
 */
