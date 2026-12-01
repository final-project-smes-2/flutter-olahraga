import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maxrep_app/data/app_state.dart';
import 'package:maxrep_app/main.dart';
import 'package:maxrep_app/models/workout_model.dart';
import 'package:maxrep_app/widgets/yearly_progress_grid.dart';

void main() {
  test('yearly progress seeds 365 days and submission updates a date', () {
    final state = MaxRepState();
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    final seededCount = state.dailyProgress.length;

    expect(state.getProgressForDate(today), isNotNull);
    expect(state.activeDaysThisYear, seededCount);
    expect(
      state.dailyProgress.every(
        (entry) =>
            !entry.date.isBefore(
              normalizedToday.subtract(const Duration(days: 364)),
            ) &&
            !entry.date.isAfter(normalizedToday),
      ),
      isTrue,
    );

    state.dailyProgress.clear();
    for (var daysAgo = 2; daysAgo >= 0; daysAgo--) {
      state.submitDailyProgress(
        date: normalizedToday
            .subtract(Duration(days: daysAgo))
            .add(const Duration(hours: 15)),
        intensityLevel: daysAgo == 2 ? 0 : 3,
        bodyWeightKg: 70,
        volumeKg: 3200,
        focusLabel: 'Push Day',
        note: 'Target tercapai',
      );
    }

    expect(state.dailyProgress, hasLength(3));
    expect(state.activeDaysThisYear, 2);
    expect(state.currentStreakDays, 2);
    expect(state.longestStreakDays, 2);

    state.submitDailyProgress(
      date: normalizedToday.add(const Duration(hours: 23)),
      intensityLevel: 4,
      bodyWeightKg: 71,
      volumeKg: 4500,
      focusLabel: 'PR day',
      note: 'Berat diperbarui',
    );
    final updated = state.getProgressForDate(today);
    expect(state.dailyProgress, hasLength(3));
    expect(updated?.date, normalizedToday);
    expect(updated?.intensityLevel, 4);
    expect(updated?.focusLabel, 'PR day');
    expect(state.profile.weightKg, 71);
    state.dispose();
  });

  test('demo authentication starts logged out and supports guest login', () {
    final state = MaxRepState();
    expect(state.isLoggedIn, isFalse);
    expect(
      state.login(email: MaxRepState.demoEmail, password: 'wrong-password'),
      isFalse,
    );
    expect(
      state.login(
        email: MaxRepState.demoEmail,
        password: MaxRepState.demoPassword,
      ),
      isTrue,
    );
    expect(state.isLoggedIn, isTrue);
    state.setNutritionTargets(calories: 2500, protein: 145);
    state.logout();
    expect(state.isLoggedIn, isFalse);
    expect(
      state.login(
        email: MaxRepState.demoEmail,
        password: MaxRepState.demoPassword,
      ),
      isTrue,
    );
    expect(state.calorieTarget, 2500);
    state.logout();
    expect(
      state.login(email: 'neo.user@example.com', password: 'pass123'),
      isTrue,
    );
    expect(state.profile.name, 'Neo User');
    state.logout();
    expect(
      state.login(email: 'neo.user@example.com', password: 'incorrect'),
      isFalse,
    );
    expect(
      state.login(email: 'neo.user@example.com', password: 'pass123'),
      isTrue,
    );
    state.logout();
    state.dispose();
  });

  test(
    'nutrition and workout state update logs, targets, history, and PRs',
    () {
      final state = MaxRepState();
      expect(state.menus, hasLength(14));
      expect(
        state.menus.every(
          (menu) =>
              menu.servingSize.isNotEmpty &&
              menu.mealTime.isNotEmpty &&
              menu.description.isNotEmpty,
        ),
        isTrue,
      );
      final originalCalories = state.caloriesConsumed;
      final bulkingTarget = state.calorieTarget;
      state.setMode(NutritionMode.diet);
      expect(state.profile.goal, 'Diet');
      expect(state.calorieTarget, lessThan(bulkingTarget));

      final menu = state.menus.first;
      state.addFoodToLog(menu);
      expect(state.caloriesConsumed, originalCalories + menu.calories);
      final addedFood = state.foodLog.first;
      state.toggleFood(addedFood, false);
      expect(state.caloriesConsumed, originalCalories);
      state.toggleFood(addedFood, true);
      expect(state.caloriesConsumed, originalCalories + menu.calories);
      state.removeFood(addedFood);
      expect(state.caloriesConsumed, originalCalories);

      state.addHistory(
        WorkoutHistory(
          routineName: 'Bench test',
          category: 'Custom',
          date: DateTime.now(),
          durationMinutes: 10,
          exercises: [
            ExerciseItem(
              name: 'Barbell Bench Press',
              muscleGroup: 'Dada',
              sets: [SetItem(weightKg: 60, reps: 5, isCompleted: true)],
            ),
          ],
        ),
      );
      expect(
        state.records
            .firstWhere((record) => record.exerciseName == 'Bench Press')
            .weightKg,
        60,
      );
      final savedSession = state.history.first;
      state.removeHistory(savedSession);
      expect(state.history, isNot(contains(savedSession)));
      state.dispose();
    },
  );

  testWidgets('MaxRep dashboard shows training programs and live stats', (
    tester,
  ) async {
    _useDemoViewport(tester);
    await _signInAsGuest(tester);

    expect(find.text('MaxRep'), findsOneWidget);
    expect(find.text('Push Day'), findsOneWidget);
    expect(find.text('Ringkasan minggu ini'), findsOneWidget);
    expect(find.text('Nutrisi'), findsOneWidget);
  });

  testWidgets('daily progress sheet submits a selected intensity', (
    tester,
  ) async {
    _useDemoViewport(tester);
    final state = MaxRepState();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SubmitDailyProgressButton(state: state)),
      ),
    );

    await tester.tap(find.text('Submit Progres Harian'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 · Target'));
    final saveButton = find.text('Simpan Progres Harian');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(state.getProgressForDate(DateTime.now())?.intensityLevel, 3);
    state.dispose();
  });

  testWidgets(
    'a completed session starts the rest timer and saves to history',
    (tester) async {
      _useDemoViewport(tester);
      await _signInAsGuest(tester);
      await tester.tap(find.text('Mulai Sesi').first);
      await tester.pumpAndSettle();

      expect(find.textContaining('sesi berjalan'), findsOneWidget);
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      expect(find.text('Rest timer'), findsOneWidget);
      await tester.tap(find.text('Skip'));
      await tester.pump();

      await tester.tap(find.text('Selesai').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan sesi'));
      await tester.pumpAndSettle();

      expect(find.text('Riwayat'), findsNWidgets(2));
      expect(find.text('Push Day'), findsOneWidget);
    },
  );

  testWidgets('nutrition recommendation adds its macros to today log', (
    tester,
  ) async {
    _useDemoViewport(tester);
    await _signInAsGuest(tester);
    await tester.tap(find.text('Nutrisi').last);
    await tester.pumpAndSettle();

    expect(
      find.text('Rekomendasi Terbaik untuk Mode Bulking Kamu'),
      findsOneWidget,
    );
    final addButton = find.text('+ Tambah ke Log Hari Ini').first;
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, 1000));
    await tester.pumpAndSettle();

    final calorieLabels = tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data)
        .whereType<String>()
        .where((text) => text.contains('kkal'))
        .toList();
    expect(calorieLabels, contains('1360 / 2479 kkal'));
    expect(find.text('104 / 106 g'), findsOneWidget);

    await tester.tap(find.text('Diet / Lean Cut'));
    await tester.pumpAndSettle();
    expect(
      find.text('Rekomendasi Terbaik untuk Mode Cutting Kamu'),
      findsOneWidget,
    );
    final proteinFilter = find.text('Sumber Protein').first;
    await tester.ensureVisible(proteinFilter);
    await tester.tap(proteinFilter);
    await tester.pumpAndSettle();
    expect(find.text('Dada Ayam Tanpa Kulit (Matang)'), findsOneWidget);
    expect(
      find.text('Beef Teriyaki Bowl + Nasi Hangat + Edamame'),
      findsNothing,
    );
  });

  testWidgets('registration saves profile and logout returns to login', (
    tester,
  ) async {
    _useDemoViewport(tester);
    await tester.pumpWidget(const IronLogApp());
    final registerButton = find.text('Daftar Akun Baru');
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextFormField),
    );
    for (final entry in [
      (0, 'Alex Morgan'),
      (1, 'alex.morgan@example.com'),
      (2, 'alex123'),
      (3, '172'),
      (4, '68'),
    ]) {
      final field = fields.at(entry.$1);
      await tester.ensureVisible(field);
      await tester.enterText(field, entry.$2);
    }
    final submitRegistration = find.text('Daftar & Mulai');
    await tester.ensureVisible(submitRegistration);
    await tester.tap(submitRegistration);
    await tester.pumpAndSettle();

    expect(find.text('Hai Alex Morgan, siap tambah kuat?'), findsOneWidget);
    await tester.tap(find.text('Akun').last);
    await tester.pumpAndSettle();
    expect(find.text('Alex Morgan'), findsOneWidget);

    await tester.tap(find.text('Keluar Akun (Logout)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke akunmu'), findsOneWidget);
    expect(find.text('MaxRep'), findsOneWidget);
  });
}

Future<void> _signInAsGuest(WidgetTester tester) async {
  await tester.pumpWidget(const IronLogApp());
  expect(find.text('Masuk ke akunmu'), findsOneWidget);
  final guestButton = find.text('Masuk sebagai Tamu (1-Klik)');
  await tester.ensureVisible(guestButton);
  await tester.tap(guestButton);
  await tester.pumpAndSettle();
}

void _useDemoViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
