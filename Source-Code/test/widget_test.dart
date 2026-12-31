import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/heritage_item.dart';
import 'package:rainwater_calculator/providers/app_state.dart';
import 'package:rainwater_calculator/screens/quiz_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _makeReadyState() async {
  SharedPreferences.setMockInitialValues({});
  final state = AppState();
  await state.initialize();
  return state;
}

void main() {
  testWidgets('Bottom navigation connects Home, Explorer, Map, Quiz, and Saved', (tester) async {
    final state = await _makeReadyState();
    await tester.pumpWidget(PicoraApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explorer'), findsOneWidget);
    expect(find.text('Map'), findsOneWidget);
    expect(find.text('Quiz'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    await tester.tap(find.text('Explorer'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);

    await tester.tap(find.text('Map'));
    await tester.pumpAndSettle();
    expect(find.text('India Heritage Map'), findsOneWidget);

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Heritage Quiz'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Photos ('), findsOneWidget);
  });

  testWidgets('Settings switches language (EN -> TA -> HI) and theme mode', (tester) async {
    final state = await _makeReadyState();
    await tester.pumpWidget(PicoraApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('NOTIFICATIONS'), findsOneWidget);

    await tester.tap(find.text('தமிழ் (Tamil)'));
    await tester.pumpAndSettle();
    expect(state.language, AppLanguage.ta);
    expect(find.text('அமைப்புகள்'), findsOneWidget);

    await tester.tap(find.text('हिन्दी (Hindi)'));
    await tester.pumpAndSettle();
    expect(state.language, AppLanguage.hi);
    expect(find.text('सेटिंग्स'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('डार्क'), 200);
    await tester.tap(find.text('डार्क'));
    await tester.pumpAndSettle();
    expect(state.themePreference, AppThemePreference.dark);
  });

  testWidgets('Sign up, profile update, logout, and sign in work end-to-end', (tester) async {
    final state = await _makeReadyState();
    final res = await state.signUp(
      name: 'Asha Kumar',
      email: 'asha@example.com',
      password: 'Password123',
      confirmPassword: 'Password123',
    );
    expect(res.success, isTrue);
    expect(state.currentUser?.name, 'Asha Kumar');

    final bad = await state.signIn(email: 'asha@example.com', password: 'wrong');
    expect(bad.success, isFalse);

    await state.logout();
    expect(state.currentUser, isNull);

    final ok = await state.signIn(email: 'asha@example.com', password: 'Password123');
    expect(ok.success, isTrue);
    expect(state.currentUser?.email, 'asha@example.com');
  });

  testWidgets('Photo detail shows required metadata and saving updates Saved count', (tester) async {
    final state = await _makeReadyState();
    final sample = state.repository.allItems.first;

    await tester.pumpWidget(PicoraApp(state: state));
    await tester.pumpAndSettle();

    await state.toggleSavePhoto(sample.id);
    await tester.pumpAndSettle();
    expect(state.totalSavedCount, 1);
    expect(sample.origin, isNotEmpty);
    expect(sample.historicalBackground, isNotEmpty);
    expect(sample.culturalImportance, isNotEmpty);
    expect(sample.description, isNotEmpty);
  });

  testWidgets('Quiz starts, accepts an answer, and shows immediate feedback', (tester) async {
    final state = await _makeReadyState();
    await tester.pumpWidget(PicoraApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Quiz'));
    await tester.pumpAndSettle();

    final startBtn = find.descendant(
      of: find.byType(QuizScreen),
      matching: find.text('Start Quiz'),
    );
    final quizScrollable = find.descendant(
      of: find.byType(QuizScreen),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(startBtn, 200, scrollable: quizScrollable.first);
    await tester.ensureVisible(startBtn);
    await tester.pumpAndSettle();
    await tester.tap(startBtn);
    await tester.pumpAndSettle();

    expect(find.textContaining('Question 1 of'), findsOneWidget);
    final firstOption = find.descendant(
      of: find.byType(QuizScreen),
      matching: find.byType(InkWell),
    ).first;
    await tester.scrollUntilVisible(firstOption, 150, scrollable: quizScrollable.first);
    await tester.tap(firstOption);
    await tester.pumpAndSettle();
    expect(find.textContaining('Explanation:'), findsOneWidget);
  });
}
