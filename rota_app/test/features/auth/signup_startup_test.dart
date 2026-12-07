import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rota_app/app.dart';
import 'package:rota_app/core/constants/hive_boxes.dart';
import 'package:rota_app/core/di/injection_container.dart';
import 'package:rota_app/core/services/hive_init_service.dart';
import 'package:rota_app/features/auth/presentation/pages/login_page.dart';
import 'package:rota_app/features/auth/presentation/pages/signup_page.dart';
import 'package:rota_app/main.dart' as app;

void main() {
  testWidgets('app startup routes to signup and the entire form works', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('rota-startup-');
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(pathProvider, (call) async {
      expect(call.method, 'getApplicationDocumentsDirectory');
      return directory.path;
    });
    SharedPreferences.setMockInitialValues({AppPrefKeys.isOnBoarded: true});
    addTearDown(() async {
      await sl<HiveInitService>().closeAllBoxes();
      await sl.reset();
      messenger.setMockMethodCallHandler(pathProvider, null);
      directory.deleteSync(recursive: true);
    });

    await tester.runAsync(app.main);
    await tester.pumpAndSettle();
    expect(find.byType(RotaApp), findsOneWidget);
    expect(find.byType(LoginPage), findsOneWidget);

    final signUp = find.text('Sign Up');
    await tester.ensureVisible(signUp);
    await tester.tap(signUp);
    await tester.pumpAndSettle();

    expect(find.byType(SignupPage), findsOneWidget);
    final dropdown = find.byType(DropdownButtonFormField<int>);
    expect(find.text('Semester 3'), findsOneWidget);
    await tester.ensureVisible(dropdown);
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Semester 5').last);
    await tester.pumpAndSettle();
    expect(tester.state<FormFieldState<int>>(dropdown).value, 5);

    final submit = find.text('Create .edu Account');
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    const errors = [
      'Student name is required.',
      'Email is required.',
      'This field is required.',
      'Password is required.',
      'Please confirm your password.',
    ];
    for (final error in errors) {
      expect(find.text(error), findsWidgets);
    }
    const termsError = 'Please accept the academic integrity policy.';
    expect(find.text(termsError), findsOneWidget);

    const inputs = [
      'Test Student',
      'student@rota.edu.tr',
      'ROTA University',
      'Computer Engineering',
      'ExamplePass123',
      'ExamplePass123',
    ];
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(inputs.length));
    for (final (index, value) in inputs.indexed) {
      final field = fields.at(index);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
      await tester.pumpAndSettle();
      final editor = find.descendant(
        of: field,
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(editor).focusNode.hasFocus, isTrue);
      expect(tester.widget<TextFormField>(field).controller!.text, value);
    }

    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    for (final error in errors) {
      expect(find.text(error), findsNothing);
    }
    expect(find.text(termsError), findsOneWidget);
    expect(tester.state<FormFieldState<int>>(dropdown).value, 5);

    final terms = find.byType(Checkbox);
    await tester.ensureVisible(terms);
    await tester.tap(terms);
    await tester.pumpAndSettle();
    expect(tester.widget<Checkbox>(terms).value, isTrue);
    expect(find.text(termsError), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
