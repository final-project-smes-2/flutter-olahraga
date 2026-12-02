class WorkoutRoutine {
  WorkoutRoutine({
    required this.id,
    required this.name,
    required this.category,
    required this.estimatedMinutes,
    required this.exercises,
    this.targetMuscles = '',
    this.imageUrl = '',
  });

  final String id;
  final String name;
  final String category;
  final int estimatedMinutes;
  final String targetMuscles;
  final String imageUrl;
  final List<ExerciseItem> exercises;

  WorkoutRoutine copyWith({List<ExerciseItem>? exercises, String? imageUrl}) =>
      WorkoutRoutine(
        id: id,
        name: name,
        category: category,
        estimatedMinutes: estimatedMinutes,
        targetMuscles: targetMuscles,
        imageUrl: imageUrl ?? this.imageUrl,
        exercises: exercises ?? this.exercises,
      );
}

class ExerciseItem {
  ExerciseItem({
    required this.name,
    required this.muscleGroup,
    required this.sets,
    this.note = 'Jaga tempo dan rentang gerak tetap terkontrol.',
    this.imageUrl = '',
  });

  final String name;
  final String muscleGroup;
  final String note;
  final String imageUrl;
  final List<SetItem> sets;

  ExerciseItem copy() => ExerciseItem(
    name: name,
    muscleGroup: muscleGroup,
    note: note,
    imageUrl: imageUrl,
    sets: sets.map((set) => set.copy()).toList(),
  );
}

class SetItem {
  SetItem({
    required this.weightKg,
    required this.reps,
    this.isCompleted = false,
  });

  double weightKg;
  int reps;
  bool isCompleted;

  SetItem copy() =>
      SetItem(weightKg: weightKg, reps: reps, isCompleted: isCompleted);
}

class WorkoutHistory {
  WorkoutHistory({
    required this.routineName,
    required this.category,
    required this.date,
    required this.durationMinutes,
    required this.exercises,
    this.id,
  });

  final String? id;
  final String routineName;
  final String category;
  final DateTime date;
  final int durationMinutes;
  final List<ExerciseItem> exercises;

  int get exerciseCount => exercises.length;
  int get completedSets => exercises.fold(
    0,
    (total, exercise) =>
        total + exercise.sets.where((set) => set.isCompleted).length,
  );
  double get totalVolume => exercises.fold<double>(
    0,
    (total, exercise) =>
        total +
        exercise.sets
            .where((set) => set.isCompleted)
            .fold<double>(0, (sum, set) => sum + set.weightKg * set.reps),
  );
}

class PersonalRecord {
  const PersonalRecord({
    required this.exerciseName,
    required this.weightKg,
    this.unit = 'kg',
    this.achievedAt,
  });

  final String exerciseName;
  final double weightKg;
  final String unit;
  final DateTime? achievedAt;

  PersonalRecord copyWith({double? weightKg, DateTime? achievedAt}) =>
      PersonalRecord(
        exerciseName: exerciseName,
        weightKg: weightKg ?? this.weightKg,
        unit: unit,
        achievedAt: achievedAt ?? this.achievedAt,
      );
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.heightCm,
    required this.weightKg,
    required this.goal,
    this.age = 28,
    this.activityFactor = 1.5,
    this.avatarUrl = '',
  });

  final String name;
  final double heightCm;
  final double weightKg;
  final String goal;
  final int age;
  final double activityFactor;
  final String avatarUrl;

  UserProfile copyWith({
    String? name,
    double? heightCm,
    double? weightKg,
    String? goal,
    int? age,
    double? activityFactor,
    String? avatarUrl,
  }) => UserProfile(
    name: name ?? this.name,
    heightCm: heightCm ?? this.heightCm,
    weightKg: weightKg ?? this.weightKg,
    goal: goal ?? this.goal,
    age: age ?? this.age,
    activityFactor: activityFactor ?? this.activityFactor,
    avatarUrl: avatarUrl ?? this.avatarUrl,
  );
}

class MealMenuItem {
  const MealMenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.description,
    required this.servingSize,
    required this.mealTime,
    this.imageUrl = '',
  });

  final String id;
  final String name;
  final String category;
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final String description;
  final String servingSize;
  final String mealTime;
  final String imageUrl;
}

class ExploreMediaItem {
  const ExploreMediaItem({
    required this.id,
    required this.title,
    required this.category,
    required this.group,
    required this.subtitle,
    required this.detail,
    required this.tag,
    required this.imageUrl,
  });

  final String id;
  final String title;
  final String category;
  final String group;
  final String subtitle;
  final String detail;
  final String tag;
  final String imageUrl;
}

class MealLogEntry {
  MealLogEntry({required this.id, required this.menu, this.consumed = false});

  final String id;
  final MealMenuItem menu;
  bool consumed;
}

class DailyProgressEntry {
  const DailyProgressEntry({
    required this.id,
    required this.date,
    required this.intensityLevel,
    required this.bodyWeightKg,
    required this.volumeKg,
    required this.focusLabel,
    required this.note,
  });

  final String id;
  final DateTime date;
  final int intensityLevel;
  final double? bodyWeightKg;
  final double volumeKg;
  final String focusLabel;
  final String note;
}
