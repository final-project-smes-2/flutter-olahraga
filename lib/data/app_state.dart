import 'package:flutter/foundation.dart';

import '../models/workout_model.dart';
import 'media_images.dart';

enum NutritionMode { bulking, diet }

class MaxRepState extends ChangeNotifier {
  static const String demoEmail = 'raihaan@maxrep.app';
  static const String demoPassword = 'maxrep123';
  static const UserProfile _defaultProfile = UserProfile(
    name: 'Raihaan',
    heightCm: 165,
    weightKg: 59,
    goal: 'Bulking',
    avatarUrl: MediaImages.profileAvatar,
  );

  final List<WorkoutRoutine> routines = _makeRoutines();
  final List<WorkoutHistory> history = _makeHistory();
  final List<PersonalRecord> records = _makeRecords();
<<<<<<< HEAD
  final List<MealMenuItem> menus = _makeMenus().toList();
=======
  final List<MealMenuItem> menus = _makeMenus();
  final List<ExploreMediaItem> exploreGallery = _makeExploreGallery();
>>>>>>> 8da6641a0212c3ebd5f9083d9abbdbe788716187
  final List<DailyProgressEntry> dailyProgress = [];
  final Map<String, String> _credentials = {demoEmail: demoPassword};
  final Map<String, UserProfile> _registeredProfiles = {
    demoEmail: const UserProfile(
      name: 'Raihaan',
      heightCm: 165,
      weightKg: 59,
      goal: 'Bulking',
      avatarUrl: MediaImages.profileAvatar,
    ),
  };
  final Map<String, (int?, int?)> _userNutritionTargets = {};
  final List<MealLogEntry> foodLog = [
    MealLogEntry(id: 'log-1', menu: _makeMenus()[0], consumed: true),
    MealLogEntry(id: 'log-2', menu: _makeMenus()[3]),
  ];

  UserProfile profile = _defaultProfile;
  NutritionMode mode = NutritionMode.bulking;
  int? manualCalories;
  int? manualProtein;
  int defaultRestSeconds = 90;
  int _nextId = 1;
  bool isLoggedIn = false;
  String? currentEmail;

  MaxRepState() {
    seedYearlyProgress();
  }

  String get modeLabel => mode == NutritionMode.bulking ? 'Bulking' : 'Cutting';
  int get calorieTarget => manualCalories ?? recommendedCalories;
  int get idealProteinGrams => (profile.weightKg * 1.8).round();
  int get proteinTarget => manualProtein ?? idealProteinGrams;
  int get carbTarget => mode == NutritionMode.bulking ? 300 : 210;
  int get fatTarget => mode == NutritionMode.bulking ? 70 : 60;
  int get caloriesConsumed => foodLog
      .where((entry) => entry.consumed)
      .fold(0, (total, entry) => total + entry.menu.calories);
  int get proteinConsumed => foodLog
      .where((entry) => entry.consumed)
      .fold(0, (total, entry) => total + entry.menu.protein.round());
  int get carbsConsumed => foodLog
      .where((entry) => entry.consumed)
      .fold(0, (total, entry) => total + entry.menu.carbs.round());
  int get fatConsumed => foodLog
      .where((entry) => entry.consumed)
      .fold(0, (total, entry) => total + entry.menu.fat.round());
  static String get demoAccountHint => '$demoEmail / $demoPassword';
  int get recommendedCalories {
    final bmr =
        10 * profile.weightKg + 6.25 * profile.heightCm - 5 * profile.age + 5;
    final maintenance = bmr * profile.activityFactor;
    return (maintenance + (mode == NutritionMode.bulking ? 250 : -350)).round();
  }

  double get weeklyVolume => history
      .where((entry) => DateTime.now().difference(entry.date).inDays < 7)
      .fold(0, (total, entry) => total + entry.totalVolume);
  int get weeklySessions => history
      .where((entry) => DateTime.now().difference(entry.date).inDays < 7)
      .length;
  MealMenuItem get featuredRecommendation => menus.firstWhere(
    (item) =>
        item.category ==
        (mode == NutritionMode.bulking ? 'Bulking' : 'Cutting'),
  );
  int get activeDaysThisYear {
    final today = _dateOnly(DateTime.now());
    final yearStart = today.subtract(const Duration(days: 364));
    return dailyProgress
        .where(
          (entry) =>
              entry.intensityLevel > 0 &&
              !entry.date.isBefore(yearStart) &&
              !entry.date.isAfter(today),
        )
        .length;
  }

  int get currentStreakDays {
    final today = _dateOnly(DateTime.now());
    var cursor = today;
    if (!_hasActivity(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (_hasActivity(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get longestStreakDays {
    final activeDates =
        dailyProgress
            .where((entry) => entry.intensityLevel > 0)
            .map((entry) => entry.date)
            .toList()
          ..sort();
    var longest = 0;
    var current = 0;
    DateTime? previous;
    for (final date in activeDates) {
      if (previous != null && date.difference(previous).inDays == 1) {
        current++;
      } else {
        current = 1;
      }
      if (current > longest) longest = current;
      previous = date;
    }
    return longest;
  }

  void seedYearlyProgress() {
    dailyProgress.clear();
    final today = _dateOnly(DateTime.now());
    const weeklyTrainingDays = [
      [1, 3, 5, 6],
      [1, 2, 4, 6],
      [1, 3, 4, 6],
      [1, 3, 5],
    ];
    const focuses = [
      'Push Day',
      'Pull Day',
      'Leg Day',
      'Upper Body',
      'Bulking Surplus',
      'Cutting / Diet',
    ];
    const notes = [
      'Latihan konsisten, protein harian tercapai.',
      'Volume naik bertahap dengan teknik terjaga.',
      'Energi stabil dan target nutrisi terpenuhi.',
      'Sesi solid, pemulihan dan hidrasi dijaga.',
      'Progres beban tercatat, tidur cukup malam ini.',
    ];

    for (var offset = 364; offset >= 0; offset--) {
      final date = today.subtract(Duration(days: offset));
      final weekPattern = weeklyTrainingDays[(offset ~/ 7) % 4];
      if (!weekPattern.contains(date.weekday) && offset != 0) continue;

      final variation = (date.day + offset) % 10;
      final intensity = variation < 2
          ? 4
          : variation < 5
          ? 3
          : variation < 8
          ? 2
          : 1;
      final focusIndex = (date.day + offset ~/ 7) % focuses.length;
      final focus = offset == 0
          ? (mode == NutritionMode.bulking
                ? 'Bulking Surplus'
                : 'Cutting / Diet')
          : focuses[focusIndex];
      final baseVolume = switch (intensity) {
        1 => 900.0,
        2 => 2400.0,
        3 => 4300.0,
        _ => 6800.0,
      };
      final bodyWeight = (offset + date.day) % 4 == 0 || offset == 0
          ? profile.weightKg + (((offset + date.day) % 7) - 3) * 0.2
          : null;

      dailyProgress.add(
        DailyProgressEntry(
          id: 'year-${date.year}-${date.month}-${date.day}',
          date: date,
          intensityLevel: intensity,
          bodyWeightKg: bodyWeight,
          volumeKg: baseVolume + ((offset * 37) % 800),
          focusLabel: focus,
          note: notes[(offset + date.day) % notes.length],
        ),
      );
    }
  }

  void submitDailyProgress({
    required DateTime date,
    required int intensityLevel,
    double? bodyWeightKg,
    required double volumeKg,
    required String focusLabel,
    required String note,
  }) {
    if (intensityLevel < 0 ||
        intensityLevel > 4 ||
        volumeKg < 0 ||
        (bodyWeightKg != null && bodyWeightKg <= 0) ||
        focusLabel.trim().isEmpty) {
      return;
    }

    final normalizedDate = _dateOnly(date);
    final existingIndex = dailyProgress.indexWhere(
      (entry) => _sameDate(entry.date, normalizedDate),
    );
    final entry = DailyProgressEntry(
      id: existingIndex >= 0
          ? dailyProgress[existingIndex].id
          : _id('daily-progress'),
      date: normalizedDate,
      intensityLevel: intensityLevel,
      bodyWeightKg: bodyWeightKg,
      volumeKg: volumeKg,
      focusLabel: focusLabel.trim(),
      note: note.trim(),
    );
    if (existingIndex >= 0) {
      dailyProgress[existingIndex] = entry;
    } else {
      dailyProgress.add(entry);
    }

    if (_sameDate(normalizedDate, _dateOnly(DateTime.now())) &&
        bodyWeightKg != null) {
      profile = profile.copyWith(weightKg: bodyWeightKg);
      _persistCurrentProfile();
    }
    notifyListeners();
  }

  DailyProgressEntry? getProgressForDate(DateTime date) {
    final normalizedDate = _dateOnly(date);
    for (final entry in dailyProgress) {
      if (_sameDate(entry.date, normalizedDate)) return entry;
    }
    return null;
  }

  bool _hasActivity(DateTime date) {
    final entry = getProgressForDate(date);
    return entry != null && entry.intensityLevel > 0;
  }

  bool login({required String email, required String password}) {
    final normalizedEmail = email.trim().toLowerCase();
    if (!_isValidEmail(normalizedEmail) || password.trim().isEmpty) {
      return false;
    }

    final knownPassword = _credentials[normalizedEmail];
    if (knownPassword != null && knownPassword != password) {
      return false;
    }

    final savedProfile = _registeredProfiles[normalizedEmail];
    profile =
        savedProfile ??
        _defaultProfile.copyWith(name: _nameFromEmail(normalizedEmail));
    _syncModeToProfile(resetTargets: false);
    final targets = _userNutritionTargets[normalizedEmail];
    manualCalories = targets?.$1;
    manualProtein = targets?.$2;
    _credentials.putIfAbsent(normalizedEmail, () => password);
    _registeredProfiles[normalizedEmail] = profile;
    currentEmail = normalizedEmail;
    isLoggedIn = true;
    notifyListeners();
    return true;
  }

  bool registerDummyUser({
    required String name,
    required String email,
    required String password,
    required double heightCm,
    required double weightKg,
    required String goal,
    required int age,
    required double activityFactor,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedName = name.trim();
    if (normalizedName.isEmpty ||
        !_isValidEmail(normalizedEmail) ||
        password.trim().isEmpty ||
        heightCm <= 0 ||
        weightKg <= 0 ||
        age <= 0 ||
        age > 120 ||
        activityFactor < 1 ||
        activityFactor > 3 ||
        !['Bulking', 'Diet'].contains(goal) ||
        _credentials.containsKey(normalizedEmail)) {
      return false;
    }

    profile = UserProfile(
      name: normalizedName,
      heightCm: heightCm,
      weightKg: weightKg,
      goal: goal,
      age: age,
      activityFactor: activityFactor,
      avatarUrl: MediaImages.profileAvatar,
    );
    _credentials[normalizedEmail] = password;
    _registeredProfiles[normalizedEmail] = profile;
    _syncModeToProfile();
    currentEmail = normalizedEmail;
    _persistCurrentProfile();
    isLoggedIn = true;
    notifyListeners();
    return true;
  }

  void logout() {
    isLoggedIn = false;
    currentEmail = null;
    notifyListeners();
  }

  void _syncModeToProfile({bool resetTargets = true}) {
    mode = profile.goal == 'Diet' ? NutritionMode.diet : NutritionMode.bulking;
    if (resetTargets) {
      manualCalories = null;
      manualProtein = null;
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  }

  String _nameFromEmail(String email) {
    final localPart = email.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ');
    return localPart
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }

  void setMode(NutritionMode value) {
    mode = value;
    profile = profile.copyWith(
      goal: value == NutritionMode.bulking ? 'Bulking' : 'Diet',
    );
    manualCalories = null;
    manualProtein = null;
    _persistCurrentProfile();
    notifyListeners();
  }

  void setNutritionTargets({required int calories, required int protein}) {
    if (calories <= 0 || protein <= 0) return;
    manualCalories = calories;
    manualProtein = protein;
    _persistCurrentProfile();
    notifyListeners();
  }

  void resetNutritionTargets() {
    manualCalories = null;
    manualProtein = null;
    _persistCurrentProfile();
    notifyListeners();
  }

  void addFoodToLog(MealMenuItem menu, {bool consumed = true}) {
    foodLog.insert(
      0,
      MealLogEntry(id: _id('food'), menu: menu, consumed: consumed),
    );
    notifyListeners();
  }

  void addCustomMenu(MealMenuItem menu) {
    menus.insert(0, menu);
    addFoodToLog(menu);
  }

  void toggleFood(MealLogEntry entry, bool consumed) {
    entry.consumed = consumed;
    notifyListeners();
  }

  void removeFood(MealLogEntry entry) {
    foodLog.removeWhere((item) => item.id == entry.id);
    notifyListeners();
  }

  void addHistory(WorkoutHistory entry) {
    history.insert(
      0,
      WorkoutHistory(
        id: entry.id ?? _id('history'),
        routineName: entry.routineName,
        category: entry.category,
        date: entry.date,
        durationMinutes: entry.durationMinutes,
        exercises: entry.exercises.map((exercise) => exercise.copy()).toList(),
      ),
    );
    for (final exercise in entry.exercises) {
      final recordName = switch (exercise.name.toLowerCase()) {
        'barbell bench press' => 'Bench Press',
        'barbell squat' => 'Squat',
        'barbell deadlift' => 'Deadlift',
        _ => exercise.name,
      };
      final best = exercise.sets
          .where((set) => set.isCompleted)
          .fold<double>(
            0,
            (value, set) => value > set.weightKg ? value : set.weightKg,
          );
      if (best > 0) {
        final index = records.indexWhere(
          (record) =>
              record.exerciseName.toLowerCase() == recordName.toLowerCase(),
        );
        if (index < 0) {
          records.add(
            PersonalRecord(
              exerciseName: recordName,
              weightKg: best,
              achievedAt: DateTime.now(),
            ),
          );
        } else if (best > records[index].weightKg) {
          records[index] = records[index].copyWith(
            weightKg: best,
            achievedAt: DateTime.now(),
          );
        }
      }
    }
    notifyListeners();
  }

  void addRoutine(WorkoutRoutine routine) {
    routines.insert(0, routine);
    notifyListeners();
  }

  void removeHistory(WorkoutHistory entry) {
    if (entry.id == null) {
      history.removeWhere((item) => identical(item, entry));
    } else {
      history.removeWhere((item) => item.id == entry.id);
    }
    notifyListeners();
  }

  void updateProfile(UserProfile value) {
    profile = value;
    mode = value.goal == 'Diet' ? NutritionMode.diet : NutritionMode.bulking;
    manualCalories = null;
    manualProtein = null;
    _persistCurrentProfile();
    notifyListeners();
  }

  void _persistCurrentProfile() {
    final email = currentEmail;
    if (email != null) {
      _registeredProfiles[email] = profile;
      _userNutritionTargets[email] = (manualCalories, manualProtein);
    }
  }

  void updateRecord(String name, double value) {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty || value <= 0) return;
    final index = records.indexWhere(
      (record) =>
          record.exerciseName.toLowerCase() == normalizedName.toLowerCase(),
    );
    final updated = PersonalRecord(
      exerciseName: index >= 0 ? records[index].exerciseName : normalizedName,
      weightKg: value,
      achievedAt: DateTime.now(),
    );
    if (index < 0) {
      records.add(updated);
    } else {
      records[index] = updated;
    }
    notifyListeners();
  }

  void updateRestSeconds(int value) {
    if (![60, 90, 120].contains(value)) return;
    defaultRestSeconds = value;
    notifyListeners();
  }

  String _id(String prefix) => '$prefix-${_nextId++}';
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _sameDate(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

List<SetItem> _sets(double weight, int reps, {int count = 3}) =>
    List.generate(count, (_) => SetItem(weightKg: weight, reps: reps));

List<WorkoutRoutine> _makeRoutines() => [
  WorkoutRoutine(
    id: 'push',
    name: 'Push Day',
    category: 'Push',
    targetMuscles: 'Dada, bahu, trisep',
    estimatedMinutes: 55,
    imageUrl: MediaImages.workoutPush,
    exercises: [
      ExerciseItem(
        name: 'Barbell Bench Press',
        muscleGroup: 'Dada',
        imageUrl: MediaImages.workoutBench,
        sets: _sets(45, 8),
      ),
      ExerciseItem(
        name: 'Incline Dumbbell Press',
        muscleGroup: 'Dada atas',
        imageUrl: MediaImages.workoutPush,
        sets: _sets(16, 10),
      ),
      ExerciseItem(
        name: 'Cable Lateral Raise',
        muscleGroup: 'Bahu',
        imageUrl: MediaImages.workoutUpper,
        sets: _sets(7.5, 12),
      ),
      ExerciseItem(
        name: 'Triceps Pushdown',
        muscleGroup: 'Trisep',
        imageUrl: MediaImages.workoutGymHero,
        sets: _sets(20, 12),
      ),
    ],
  ),
  WorkoutRoutine(
    id: 'pull',
    name: 'Pull Day',
    category: 'Pull',
    targetMuscles: 'Punggung, bisep',
    estimatedMinutes: 60,
    imageUrl: MediaImages.workoutPull,
    exercises: [
      ExerciseItem(
        name: 'Lat Pulldown',
        muscleGroup: 'Punggung',
        imageUrl: MediaImages.workoutPull,
        sets: _sets(40, 10),
      ),
      ExerciseItem(
        name: 'Seated Cable Row',
        muscleGroup: 'Punggung',
        imageUrl: MediaImages.workoutGymHero,
        sets: _sets(35, 10),
      ),
      ExerciseItem(
        name: 'Face Pull',
        muscleGroup: 'Bahu belakang',
        imageUrl: MediaImages.workoutUpper,
        sets: _sets(15, 15),
      ),
      ExerciseItem(
        name: 'Dumbbell Curl',
        muscleGroup: 'Bisep',
        imageUrl: MediaImages.workoutBarbell,
        sets: _sets(10, 10),
      ),
    ],
  ),
  WorkoutRoutine(
    id: 'legs',
    name: 'Leg Day',
    category: 'Legs',
    targetMuscles: 'Paha, glute, core',
    estimatedMinutes: 65,
    imageUrl: MediaImages.workoutLegs,
    exercises: [
      ExerciseItem(
        name: 'Barbell Squat',
        muscleGroup: 'Paha depan',
        imageUrl: MediaImages.workoutLegs,
        sets: _sets(55, 8),
      ),
      ExerciseItem(
        name: 'Romanian Deadlift',
        muscleGroup: 'Hamstring',
        imageUrl: MediaImages.workoutBarbell,
        sets: _sets(45, 10),
      ),
      ExerciseItem(
        name: 'Leg Press',
        muscleGroup: 'Paha',
        imageUrl: MediaImages.workoutGymHero,
        sets: _sets(100, 12),
      ),
      ExerciseItem(
        name: 'Standing Calf Raise',
        muscleGroup: 'Betis',
        imageUrl: MediaImages.cardioRunning,
        sets: _sets(35, 15),
      ),
    ],
  ),
  WorkoutRoutine(
    id: 'upper',
    name: 'Upper Body Express',
    category: 'Custom',
    targetMuscles: 'Tubuh atas',
    estimatedMinutes: 35,
    imageUrl: MediaImages.workoutUpper,
    exercises: [
      ExerciseItem(
        name: 'Dumbbell Bench Press',
        muscleGroup: 'Dada',
        imageUrl: MediaImages.workoutBench,
        sets: _sets(18, 10),
      ),
      ExerciseItem(
        name: 'Cable Row',
        muscleGroup: 'Punggung',
        imageUrl: MediaImages.workoutPull,
        sets: _sets(30, 10),
      ),
      ExerciseItem(
        name: 'Shoulder Press',
        muscleGroup: 'Bahu',
        imageUrl: MediaImages.workoutUpper,
        sets: _sets(12, 10),
      ),
    ],
  ),
];

List<WorkoutHistory> _makeHistory() {
  final now = DateTime.now();
  final sample = _makeRoutines();
  return [
    _historyFrom(sample[1], now.subtract(const Duration(days: 1)), 58),
    _historyFrom(sample[0], now.subtract(const Duration(days: 3)), 52),
    _historyFrom(sample[2], now.subtract(const Duration(days: 5)), 64),
  ];
}

WorkoutHistory _historyFrom(
  WorkoutRoutine routine,
  DateTime date,
  int minutes,
) {
  final exercises = routine.exercises.map((exercise) {
    final copy = exercise.copy();
    for (final set in copy.sets) {
      set.isCompleted = true;
    }
    return copy;
  }).toList();
  return WorkoutHistory(
    id: 'seed-${routine.id}',
    routineName: routine.name,
    category: routine.category,
    date: date,
    durationMinutes: minutes,
    exercises: exercises,
  );
}

List<PersonalRecord> _makeRecords() => [
  PersonalRecord(
    exerciseName: 'Bench Press',
    weightKg: 55,
    achievedAt: DateTime.now().subtract(const Duration(days: 12)),
  ),
  PersonalRecord(
    exerciseName: 'Lat Pulldown',
    weightKg: 50,
    achievedAt: DateTime.now().subtract(const Duration(days: 9)),
  ),
  PersonalRecord(
    exerciseName: 'Squat',
    weightKg: 70,
    achievedAt: DateTime.now().subtract(const Duration(days: 7)),
  ),
  PersonalRecord(
    exerciseName: 'Deadlift',
    weightKg: 85,
    achievedAt: DateTime.now().subtract(const Duration(days: 3)),
  ),
  PersonalRecord(
    exerciseName: 'Shoulder Press',
    weightKg: 30,
    achievedAt: DateTime.now().subtract(const Duration(days: 5)),
  ),
];

List<MealMenuItem> _makeMenus() => const [
  MealMenuItem(
    id: 'bulk-1',
    name: 'Nasi Putih + Dada Ayam Panggang + Telur Mata Sapi',
    category: 'Bulking',
    servingSize: '1 piring (200 g nasi, 150 g ayam, 1 telur)',
    mealTime: 'Makan Utama',
    calories: 680,
    protein: 52,
    carbs: 78,
    fat: 16,
    imageUrl: MediaImages.bulkChickenRice,
    description:
        'Kombinasi karbohidrat cepat serap dan protein lengkap untuk pemulihan & surplus kalori harian.',
  ),
  MealMenuItem(
    id: 'bulk-2',
    name: 'Mass Gainer Shake Rumahan',
    category: 'Bulking',
    servingSize: '1 gelas (whey, oat, pisang, selai kacang)',
    mealTime: 'Pre/Post-Workout',
    calories: 620,
    protein: 42,
    carbs: 68,
    fat: 18,
    imageUrl: MediaImages.bulkMassGainer,
    description:
        'Praktis menambah kalori cair setelah latihan tanpa membuat perut terasa terlalu penuh.',
  ),
  MealMenuItem(
    id: 'bulk-3',
    name: 'Beef Teriyaki Bowl + Nasi Hangat + Edamame',
    category: 'Bulking',
    servingSize: '1 mangkuk (150 g daging, nasi, edamame)',
    mealTime: 'Makan Utama',
    calories: 720,
    protein: 46,
    carbs: 82,
    fat: 21,
    imageUrl: MediaImages.bulkBeefBowl,
    description:
        'Kaya protein hewani, zat besi, dan kreatin alami untuk mendukung kekuatan angkatan berat.',
  ),
  MealMenuItem(
    id: 'bulk-4',
    name: 'Roti Gandum + 4 Telur Orak-Arik + Alpukat',
    category: 'Bulking',
    servingSize: '2 lembar roti, 4 telur, 1/2 alpukat',
    mealTime: 'Sarapan',
    calories: 540,
    protein: 30,
    carbs: 42,
    fat: 26,
    imageUrl: MediaImages.bulkAvocadoEggs,
    description:
        'Sarapan padat nutrisi dengan lemak sehat dan protein berkualitas untuk energi pagi.',
  ),
  MealMenuItem(
    id: 'bulk-5',
    name: 'Tempe Bacem Panggang + Nasi Merah + Ayam Suwir',
    category: 'Bulking',
    servingSize: '1 piring (100 g tempe, nasi merah, 100 g ayam)',
    mealTime: 'Makan Utama',
    calories: 590,
    protein: 44,
    carbs: 66,
    fat: 15,
    imageUrl: MediaImages.bulkTempehRice,
    description:
        'Perpaduan protein nabati dan hewani yang ekonomis dan tinggi serat.',
  ),
  MealMenuItem(
    id: 'cut-1',
    name: 'Dada Ayam Rebus/Grill + Brokoli Kukus + Kentang Rebus',
    category: 'Cutting',
    servingSize: '150 g ayam, 150 g brokoli, 120 g kentang',
    mealTime: 'Makan Utama',
    calories: 390,
    protein: 46,
    carbs: 34,
    fat: 6,
    imageUrl: MediaImages.cutChickenBroccoli,
    description:
        'Rasio protein terhadap kalori sangat tinggi, mengenyangkan dengan lemak minimal.',
  ),
  MealMenuItem(
    id: 'cut-2',
    name: 'Putih Telur (5) + 1 Telur Utuh + Bayam Tumis',
    category: 'Cutting',
    servingSize: '5 putih telur, 1 telur utuh, 1 mangkuk bayam',
    mealTime: 'Sarapan',
    calories: 240,
    protein: 28,
    carbs: 5,
    fat: 9,
    imageUrl: MediaImages.cutEggSpinach,
    description:
        'Sumber protein rendah kalori untuk membantu menjaga massa otot saat defisit.',
  ),
  MealMenuItem(
    id: 'cut-3',
    name: 'Ikan Nila/Dori Bakar + Nasi Shirataki',
    category: 'Cutting',
    servingSize: '150 g ikan, 1 porsi nasi shirataki',
    mealTime: 'Makan Utama',
    calories: 350,
    protein: 38,
    carbs: 28,
    fat: 8,
    imageUrl: MediaImages.cutGrilledFish,
    description:
        'Protein tinggi yang mudah dicerna dengan kontrol kalori ketat.',
  ),
  MealMenuItem(
    id: 'cut-4',
    name: 'Greek Yogurt Plain + Stroberi & Chia Seed',
    category: 'Cutting',
    servingSize: '170 g yogurt, 80 g stroberi, 1 sdt chia',
    mealTime: 'Snack',
    calories: 210,
    protein: 20,
    carbs: 18,
    fat: 4,
    imageUrl: MediaImages.cutYogurtBerries,
    description:
        'Camilan tinggi protein untuk membantu menahan lapar di malam hari.',
  ),
  MealMenuItem(
    id: 'cut-5',
    name: 'Tahu Kukus + Edamame + Dada Ayam Suwir Pedas',
    category: 'Cutting',
    servingSize: '100 g tahu, 50 g edamame, 80 g ayam',
    mealTime: 'Makan Utama',
    calories: 320,
    protein: 36,
    carbs: 16,
    fat: 11,
    imageUrl: MediaImages.cutTofuEdamame,
    description:
        'Menu tinggi volume dan serat yang ramah kantong untuk fase cutting.',
  ),
  MealMenuItem(
    id: 'protein-1',
    name: 'Whey Protein Isolate + Air Dingin',
    category: 'Sumber Protein',
    servingSize: '1 scoop (sekitar 30 g) + air',
    mealTime: 'Post-Workout',
    calories: 120,
    protein: 25,
    carbs: 2,
    fat: 1,
    imageUrl: MediaImages.proteinWhey,
    description: 'Pilihan protein praktis dan cepat setelah latihan.',
  ),
  MealMenuItem(
    id: 'protein-2',
    name: 'Dada Ayam Tanpa Kulit (Matang)',
    category: 'Sumber Protein',
    servingSize: '100 g matang',
    mealTime: 'Makan Utama',
    calories: 165,
    protein: 31,
    carbs: 0,
    fat: 3.6,
    imageUrl: MediaImages.proteinChicken,
    description:
        'Standar protein rendah lemak untuk membangun dan mempertahankan otot.',
  ),
  MealMenuItem(
    id: 'protein-3',
    name: 'Telur Ayam Utuh Rebus',
    category: 'Sumber Protein',
    servingSize: '3 butir',
    mealTime: 'Sarapan',
    calories: 210,
    protein: 18,
    carbs: 1.5,
    fat: 15,
    imageUrl: MediaImages.proteinBoiledEggs,
    description:
        'Asam amino esensial lengkap dan mikronutrien untuk menu harian.',
  ),
  MealMenuItem(
    id: 'protein-4',
    name: 'Tempe Kedelai Panggang/Airfryer',
    category: 'Sumber Protein',
    servingSize: '150 g',
    mealTime: 'Snack',
    calories: 285,
    protein: 28,
    carbs: 14,
    fat: 14,
    imageUrl: MediaImages.proteinTempeh,
    description: 'Protein nabati lokal tinggi serat dan terjangkau.',
  ),
];

List<ExploreMediaItem> _makeExploreGallery() => const [
  ExploreMediaItem(
    id: 'exp-food-1',
    title: 'Meal Prep Tinggi Protein',
    category: 'Makanan',
    group: 'Makanan',
    subtitle: 'Dada ayam grill, nasi hangat & sayuran hijau',
    detail:
        'Siapkan 3–4 kotak meal prep sekaligus agar asupan protein harian 1,6–2,2 g/kg berat badan selalu terjaga tanpa repot memasak setiap hari.',
    tag: '52g Protein · Bulking',
    imageUrl: MediaImages.bulkChickenRice,
  ),
  ExploreMediaItem(
    id: 'exp-food-2',
    title: 'Bowl Cutting Rendah Lemak',
    category: 'Makanan',
    group: 'Makanan',
    subtitle: 'Tinggi serat, kenyang lebih lama saat defisit',
    detail:
        'Perbanyak sayuran hijau, brokoli, dan protein tanpa lemak agar volume makanan besar namun kalori tetap rendah selama fase cutting.',
    tag: '390 kkal · Cutting',
    imageUrl: MediaImages.cutChickenBroccoli,
  ),
  ExploreMediaItem(
    id: 'exp-food-3',
    title: 'Smoothie & Shake Post-Workout',
    category: 'Suplemen',
    group: 'Makanan',
    subtitle: 'Karbo cepat + protein untuk recovery otot',
    detail:
        'Konsumsi shake whey, pisang, dan oat dalam 30–60 menit setelah latihan berat untuk mempercepat pemulihan glikogen dan sintesis otot.',
    tag: '42g Protein · Cepat Serap',
    imageUrl: MediaImages.bulkMassGainer,
  ),
  ExploreMediaItem(
    id: 'exp-sport-1',
    title: 'Latihan Kekuatan Barbell',
    category: 'Olahraga',
    group: 'Olahraga',
    subtitle: 'Bench press & compound lift untuk massa otot',
    detail:
        'Fokus pada gerakan compound seperti bench press, squat, dan deadlift dengan progressive overload bertahap 2,5 kg saat repetisi target tercapai.',
    tag: 'Strength · Push/Pull',
    imageUrl: MediaImages.workoutBarbell,
  ),
  ExploreMediaItem(
    id: 'exp-sport-2',
    title: 'Leg Day & Kekuatan Kaki',
    category: 'Olahraga',
    group: 'Olahraga',
    subtitle: 'Squat, RDL & leg press bangun fondasi tubuh',
    detail:
        'Jangan lewatkan latihan kaki—otot paha dan glute merupakan kelompok otot terbesar yang mendukung stabilitas, hormon anabolik, dan performa angkatan.',
    tag: 'Lower Body · 65 mnt',
    imageUrl: MediaImages.workoutLegs,
  ),
  ExploreMediaItem(
    id: 'exp-other-1',
    title: 'Kardio & Daya Tahan',
    category: 'Kardio',
    group: 'Lainnya',
    subtitle: 'Lari ringan Zone 2 untuk kesehatan jantung',
    detail:
        'Tambahkan 20–30 menit kardio intensitas sedang 2–3× seminggu untuk meningkatkan kapasitas pemulihan antar set dan membakar kalori ekstra.',
    tag: 'Zone 2 · 25 mnt',
    imageUrl: MediaImages.cardioRunning,
  ),
  ExploreMediaItem(
    id: 'exp-other-2',
    title: 'Mobilitas & Stretching',
    category: 'Pemulihan',
    group: 'Lainnya',
    subtitle: 'Pemanasan dinamis & peregangan pasca latihan',
    detail:
        'Luangkan 5–10 menit pemanasan dinamis sebelum mengangkat beban dan stretching statis setelahnya agar sendi bahu, pinggul, dan lutut tetap aman.',
    tag: 'Mobility · Anti Cedera',
    imageUrl: MediaImages.recoveryStretching,
  ),
  ExploreMediaItem(
    id: 'exp-other-3',
    title: 'Hidrasi & Elektrolit Harian',
    category: 'Hidrasi',
    group: 'Lainnya',
    subtitle: 'Minimal 2,5–3,5 liter air setiap hari',
    detail:
        'Dehidrasi ringan sebesar 2% saja dapat menurunkan tenaga angkatan dan fokus. Minum air secara berkala sebelum, selama, dan setelah sesi latihan.',
    tag: '3L / Hari · Performa',
    imageUrl: MediaImages.hydrationWater,
  ),
];
