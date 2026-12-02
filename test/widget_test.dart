import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maxrep_app/data/app_state.dart';
import 'package:maxrep_app/main.dart';
import 'package:maxrep_app/models/workout_model.dart';
import 'package:maxrep_app/pages/nutrition_page.dart';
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
              menu.description.isNotEmpty &&
              menu.imageUrl.startsWith('https://'),
        ),
        isTrue,
      );
      expect(
        state.routines.every(
          (routine) =>
              routine.imageUrl.startsWith('https://') &&
              routine.exercises.every(
                (exercise) => exercise.imageUrl.startsWith('https://'),
              ),
        ),
        isTrue,
      );
      expect(state.exploreGallery, isNotEmpty);
      expect(
        state.exploreGallery.every(
          (item) => item.imageUrl.startsWith('https://'),
        ),
        isTrue,
      );
      expect(state.profile.avatarUrl, startsWith('https://'));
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
      state.updateRecord('Custom Row', 42.5);
      state.updateRecord('custom row', 45);
      expect(
        state.records
            .where((record) => record.exerciseName == 'Custom Row')
            .single
            .weightKg,
        45,
      );
      state.addRoutine(
        WorkoutRoutine(
          id: 'custom-test',
          name: 'Upper Body Custom',
          category: 'Custom',
          estimatedMinutes: 50,
          targetMuscles: 'Dada dan punggung',
          exercises: [],
        ),
      );
      expect(state.routines.first.name, 'Upper Body Custom');
      final savedSession = state.history.first;
      state.removeHistory(savedSession);
      expect(state.history, isNot(contains(savedSession)));
      state.dispose();
    },
  );

  testWidgets('nutrition save and delete show success notifications', (
    tester,
  ) async {
    _useDemoViewport(tester);
    final state = MaxRepState();
    final menu = state.menus.first;
    state.foodLog.clear();
    state.addFoodToLog(menu);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: NutritionPage(state: state)),
      ),
    );

    await tester.tap(find.text('Sesuaikan Target'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '2200');
    await tester.enterText(find.byType(TextField).at(1), '150');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(state.calorieTarget, 2200);
    expect(find.text('Target harian berhasil disimpan.'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byTooltip('Hapus item'),
      400,
      scrollable: _listScrollable(tester),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus item'));
    await tester.pumpAndSettle();

    expect(state.foodLog, isEmpty);
    expect(find.text('Log ${menu.name} berhasil dihapus.'), findsOneWidget);
    state.dispose();
  });

  testWidgets('custom nutrition menu saves to the catalog and today log', (
    tester,
  ) async {
    _useDemoViewport(tester);
    final state = MaxRepState();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: NutritionPage(state: state)),
      ),
    );

    await tester.scrollUntilVisible(
      find.text('Buat custom'),
      350,
      scrollable: _listScrollable(tester),
    );
    await tester.tap(find.text('Buat custom'));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    for (final entry in [
      (0, 'Oat Protein'),
      (1, '1 mangkuk'),
      (3, '350'),
      (4, '25'),
      (5, '45'),
      (6, '8'),
    ]) {
      await tester.enterText(fields.at(entry.$1), entry.$2);
    }

    await tester.tap(find.text('Simpan & log'));
    await tester.pumpAndSettle();

    expect(state.menus.first.name, 'Oat Protein');
    expect(state.foodLog.first.menu.name, 'Oat Protein');
    expect(find.text('Oat Protein berhasil disimpan.'), findsOneWidget);
    state.dispose();
  });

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

  testWidgets('welcome page appears before login and continues to sign in', (
    tester,
  ) async {
    _useDemoViewport(tester);
    await tester.pumpWidget(const IronLogApp());

    expect(find.text('Bangun versi\nterkuat dirimu.'), findsOneWidget);
    expect(find.text('Masuk ke akunmu'), findsNothing);
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke akunmu'), findsOneWidget);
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
    await tester.scrollUntilVisible(
      saveButton,
      200,
      scrollable: _bottomSheetScrollable(),
    );
    await tester.drag(_bottomSheetScrollable(), const Offset(0, -100));
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(state.getProgressForDate(DateTime.now())?.intensityLevel, 3);
    await tester.tap(find.text('Submit Progres Harian'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('0 · Istirahat'));
    final saveAgain = find.text('Simpan Progres Harian');
    await tester.scrollUntilVisible(
      saveAgain,
      200,
      scrollable: _bottomSheetScrollable(),
    );
    await tester.drag(_bottomSheetScrollable(), const Offset(0, -100));
    await tester.pumpAndSettle();
    await tester.tap(saveAgain);
    await tester.pumpAndSettle();
    expect(state.getProgressForDate(DateTime.now())?.intensityLevel, 0);
    state.dispose();
  });

  testWidgets('a custom program accepts user-entered routine details', (
    tester,
  ) async {
    _useDemoViewport(tester);
    await _signInAsGuest(tester);

    final createButton = find.text('Buat Program Custom');
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    final fields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    for (final entry in [
      (0, 'Upper Body Custom'),
      (1, 'Kekuatan'),
      (2, 'Dada dan punggung'),
      (3, '55'),
    ]) {
      await tester.enterText(fields.at(entry.$1), entry.$2);
    }
    await tester.tap(find.text('Simpan Program'));
    await tester.pumpAndSettle();

    expect(find.text('Upper Body Custom'), findsOneWidget);
    expect(find.text('Dada dan punggung'), findsOneWidget);
  });

  testWidgets(
    'a completed session starts the rest timer and saves to history',
    (tester) async {
      _useDemoViewport(tester);
      await _signInAsGuest(tester);
      await tester.tap(find.text('Mulai Sesi').first);
      await tester.pumpAndSettle();

      expect(find.textContaining('sesi berjalan'), findsOneWidget);
      final addExercise = find.text('Tambah Gerakan');
      await tester.scrollUntilVisible(
        addExercise,
        500,
        scrollable: _listScrollable(tester),
      );
      await tester.drag(_listScrollable(tester), const Offset(0, -200));
      await tester.pumpAndSettle();
      await tester.tap(addExercise);
      await tester.pumpAndSettle();
      final customExerciseFields = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      );
      await tester.enterText(
        customExerciseFields.at(0),
        'Single Arm Cable Row',
      );
      await tester.enterText(customExerciseFields.at(1), 'Punggung');
      await tester.enterText(
        customExerciseFields.at(2),
        'Tarik dengan kontrol',
      );
      await tester.tap(find.text('Simpan gerakan custom'));
      await tester.pumpAndSettle();
      expect(find.text('Single Arm Cable Row'), findsOneWidget);
      await tester.drag(_listScrollable(tester), const Offset(0, 2500));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox).first);
      await tester.pump();
      expect(find.text('Rest timer'), findsOneWidget);
      final skipButton = find.text('Skip');
      await tester.ensureVisible(skipButton);
      await tester.tap(skipButton);
      await tester.pump();

      await tester.tap(find.text('Selesai').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan sesi'));
      await tester.pumpAndSettle();

      expect(find.text('Riwayat'), findsNWidgets(2));
      await tester.scrollUntilVisible(
        find.text('Push Day'),
        500,
        scrollable: _listScrollable(tester),
      );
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

    final bulkingHeading = find.textContaining(
      'Rekomendasi Terbaik untuk Mode Bulking',
    );
    await tester.scrollUntilVisible(
      bulkingHeading,
      500,
      scrollable: _listScrollable(tester),
    );
    expect(bulkingHeading, findsOneWidget);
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
    final cuttingHeading = find.textContaining(
      'Rekomendasi Terbaik untuk Mode Cutting',
    );
    await tester.scrollUntilVisible(
      cuttingHeading,
      500,
      scrollable: _listScrollable(tester),
    );
    expect(cuttingHeading, findsOneWidget);
    final proteinFilter = find.widgetWithText(ChoiceChip, 'Sumber Protein');
    await tester.scrollUntilVisible(
      proteinFilter,
      200,
      scrollable: _listScrollable(tester),
    );
    await tester.ensureVisible(proteinFilter);
    await tester.pumpAndSettle();
    await tester.tap(proteinFilter);
    await tester.pumpAndSettle();
    final chickenMenu = find.text('Dada Ayam Tanpa Kulit (Matang)');
    await tester.scrollUntilVisible(
      chickenMenu,
      500,
      scrollable: _listScrollable(tester),
    );
    await tester.ensureVisible(chickenMenu);
    expect(chickenMenu, findsOneWidget);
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
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();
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

    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();
    final profileFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(profileFields.at(3), '34');
    await tester.enterText(profileFields.at(4), '1.7');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('34 tahun'), findsOneWidget);
    expect(find.text('1.7'), findsOneWidget);

    final addPrButton = find.byTooltip('Tambah personal record');
    await tester.scrollUntilVisible(
      addPrButton,
      500,
      scrollable: _listScrollable(tester),
    );
    await tester.tap(addPrButton);
    await tester.pumpAndSettle();
    final prFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(prFields.at(0), 'Custom Lift');
    await tester.enterText(prFields.at(1), '42.5');
    await tester.tap(find.text('Simpan PR'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Custom Lift'),
      500,
      scrollable: _listScrollable(tester),
    );
    expect(find.text('Custom Lift'), findsOneWidget);

    final logoutButton = find.text('Keluar Akun (Logout)');
    await tester.scrollUntilVisible(
      logoutButton,
      500,
      scrollable: _listScrollable(tester),
    );
    await tester.tap(logoutButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke akunmu'), findsOneWidget);
    expect(find.text('MaxRep'), findsOneWidget);
  });

  testWidgets(
    'network image showcase filters food, workout, and lifestyle examples',
    (tester) async {
      _useDemoViewport(tester);
      await _signInAsGuest(tester);

      final showcaseHeading = find.text('Contoh Makanan, Olahraga & Lainnya');
      await tester.scrollUntilVisible(
        showcaseHeading,
        400,
        scrollable: _listScrollable(tester),
      );
      await tester.pumpAndSettle();

      expect(showcaseHeading, findsOneWidget);
      expect(find.byType(Image), findsWidgets);

      final lainnyaChip = find.widgetWithText(ChoiceChip, 'Lainnya');
      await tester.ensureVisible(lainnyaChip);
      await tester.tap(lainnyaChip);
      await tester.pumpAndSettle();

      expect(find.text('Kardio & Daya Tahan'), findsOneWidget);
      await tester.tap(find.text('Kardio & Daya Tahan'));
      await tester.pumpAndSettle();

      expect(find.text('Zone 2 · 25 mnt'), findsWidgets);
      await tester.tap(find.text('Mengerti'));
      await tester.pumpAndSettle();
    },
  );
}

Future<void> _signInAsGuest(WidgetTester tester) async {
  await tester.pumpWidget(const IronLogApp());
  await tester.tap(find.text('Mulai Sekarang'));
  await tester.pumpAndSettle();
  expect(find.text('Masuk ke akunmu'), findsOneWidget);
  final guestButton = find.text('Masuk sebagai Tamu (1-Klik)');
  await tester.ensureVisible(guestButton);
  await tester.tap(guestButton);
  await tester.pumpAndSettle();
}

void _useDemoViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Finder _listScrollable(WidgetTester tester) => find
    .descendant(
      of: find.byType(ListView).first,
      matching: find.byType(Scrollable),
    )
    .first;

Finder _bottomSheetScrollable() => find
    .descendant(
      of: find.byType(BottomSheet).first,
      matching: find.byType(Scrollable),
    )
    .first;
