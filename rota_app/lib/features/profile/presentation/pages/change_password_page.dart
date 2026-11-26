/*
 * ============================================================================
 * FILE: lib/features/profile/presentation/pages/change_password_page.dart
 * OWNER: Developer 6 (Feature Screens & QA Lead)
 * PHASE: Phase 3 — Screens & App Wiring
 * ============================================================================
 *
 * PURPOSE:
 * Form screen allowing the authenticated student to update their password by
 * verifying their current password against its stored SHA-256 hash and saving
 * the new SHA-256 password hash in Hive.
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
 * - Rule 1 (Local SHA-256 Password Hashing): Validates current password,
 *   8+ character new password, and confirmation match before persisting the
 *   new SHA-256 hash via `ProfileCubit.changePassword`.
 *
 * DETAILED IMPLEMENTATION SPECIFICATION:
 * 1. Create `class ChangePasswordPage extends StatefulWidget`:
 *    - Controllers: `_currentPasswordController`, `_newPasswordController`, `_confirmPasswordController`.
 * 2. UI Layout:
 *    - `RotaWaveHeader(title: 'Change Password', subtitle: 'Protected locally with SHA-256 hashing', showBackButton: true)`
 *    - 3 password `AuthTextField` widgets (`isPassword: true`).
 *    - `RotaPrimaryButton(label: 'Update Password', onPressed: _submitPasswordChange)`.
 * 3. `BlocListener<ProfileCubit, ProfileState>`:
 *    - On `ProfileStatus.passwordChangeSuccess`, shows success `SnackBar` and pops the route.
 *    - On `ProfileStatus.error`, shows error `SnackBar`.
 *
 * IMPLEMENTATION CHECKLIST (TODO):
 * - [ ] Implement `ChangePasswordPage` wired to `ProfileCubit.changePassword`.
 * ============================================================================
 */
