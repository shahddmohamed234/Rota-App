import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:rota_app/core/constants/app_colors.dart';
import 'package:rota_app/core/theme/app_theme.dart';
import 'package:rota_app/features/auth/domain/entities/user_entity.dart';
import 'package:rota_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:rota_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:rota_app/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:rota_app/features/auth/presentation/pages/login_page.dart';
import 'package:rota_app/features/courses/domain/entities/course_entity.dart';
import 'package:rota_app/features/note_upload/presentation/cubit/note_upload_cubit.dart';
import 'package:rota_app/features/note_upload/presentation/cubit/note_upload_state.dart';
import 'package:rota_app/features/note_upload/presentation/pages/upload_note_page.dart';
import 'package:rota_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:rota_app/features/profile/presentation/cubit/profile_state.dart';
import 'package:rota_app/features/profile/presentation/pages/edit_profile_page.dart';

class MockProfileCubit extends Mock implements ProfileCubit {}

class MockNoteUploadCubit extends Mock implements NoteUploadCubit {}

class MockAuthCubit extends Mock implements AuthCubit {}

void main() {
  testWidgets('a themed dropdown renders its floating label', (tester) async {
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    final dropdownKey = GlobalKey<FormFieldState<int>>();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: DropdownButtonFormField<int>(
            key: dropdownKey,
            focusNode: focusNode,
            initialValue: 3,
            decoration: const InputDecoration(labelText: 'Semester'),
            items: const [
              DropdownMenuItem(value: 3, child: Text('Semester 3')),
            ],
            onChanged: (_) {},
            validator: (_) => 'Invalid semester',
          ),
        ),
      ),
    );

    final label = find.text('Semester');
    Color? labelColor() =>
        DefaultTextStyle.of(tester.element(label)).style.color;

    expect(tester.takeException(), isNull);
    expect(find.text('Semester 3'), findsOneWidget);
    expect(labelColor(), AppColors.textSecondary);

    focusNode.requestFocus();
    await tester.pumpAndSettle();
    expect(labelColor(), AppColors.primaryNavy);

    expect(dropdownKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Invalid semester'), findsOneWidget);
    expect(
      labelColor(),
      AppTheme.lightTheme.inputDecorationTheme.errorStyle!.color,
    );
    expect(tester.takeException(), isNull);
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    AuthState authState = const AuthState(),
  }) async {
    final authCubit = MockAuthCubit();
    when(() => authCubit.state).thenReturn(authState);
    when(() => authCubit.stream)
        .thenAnswer((_) => const Stream<AuthState>.empty());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: BlocProvider<AuthCubit>.value(value: authCubit, child: page),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('login renders and validates the form', (tester) async {
    await pumpPage(tester, const LoginPage());

    final submit = find.text('Sign In');
    expect(find.byType(TextFormField), findsNWidgets(2));
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Email is required.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('password reset renders and validates the email form', (
    tester,
  ) async {
    await pumpPage(tester, const ForgotPasswordPage());

    final submit = find.text('Send 6-Digit Mock OTP');
    expect(find.byType(TextFormField), findsOneWidget);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Email is required.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  final studentSession = AuthState(
    status: AuthStatus.authenticated,
    currentUser: UserEntity(
      id: 'student',
      fullName: 'Test Student',
      email: 'student@rota.edu.tr',
      university: 'ROTA University',
      department: 'Computer Engineering',
      semester: 3,
      studentNumber: '12345',
      createdAt: DateTime(2026),
    ),
  );

  testWidgets('edit profile renders the selected semester', (tester) async {
    final profileCubit = MockProfileCubit();
    when(() => profileCubit.state).thenReturn(const ProfileState());
    when(() => profileCubit.stream)
        .thenAnswer((_) => const Stream<ProfileState>.empty());

    await pumpPage(
      tester,
      BlocProvider<ProfileCubit>.value(
        value: profileCubit,
        child: const EditProfilePage(),
      ),
      authState: studentSession,
    );

    expect(find.text('Current Semester'), findsOneWidget);
    expect(find.text('Semester 3'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('note upload renders the selected course', (tester) async {
    final course = CourseEntity(
      id: 'course',
      code: 'COMP101',
      title: 'Introduction to Computing',
      department: 'Computer Engineering',
      instructorName: 'Instructor',
      semester: 3,
      summaryDescription: '',
      keyTopics: const [],
      notesCount: 0,
      discussionsCount: 0,
      updatedAt: DateTime(2026),
    );
    final uploadCubit = MockNoteUploadCubit();
    when(() => uploadCubit.state).thenReturn(
      NoteUploadState(availableCourses: [course], selectedCourse: course),
    );
    when(() => uploadCubit.stream)
        .thenAnswer((_) => const Stream<NoteUploadState>.empty());
    when(() => uploadCubit.initUploadForm()).thenAnswer((_) async {});

    await pumpPage(
      tester,
      BlocProvider<NoteUploadCubit>.value(
        value: uploadCubit,
        child: const UploadNotePage(),
      ),
      authState: studentSession,
    );

    expect(find.text('Select University Course'), findsOneWidget);
    expect(find.text('COMP101 - Introduction to Computing'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
