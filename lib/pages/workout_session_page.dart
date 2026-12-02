import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/media_images.dart';
import '../models/workout_model.dart';
import '../widgets/app_alert.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/network_media_image.dart';
import '../widgets/rest_timer_banner.dart';

class WorkoutSessionPage extends StatefulWidget {
  const WorkoutSessionPage({
    super.key,
    required this.routine,
    required this.defaultRestSeconds,
  });

  final WorkoutRoutine routine;
  final int defaultRestSeconds;

  @override
  State<WorkoutSessionPage> createState() => _WorkoutSessionPageState();
}

class _WorkoutSessionPageState extends State<WorkoutSessionPage> {
  late final List<ExerciseItem> _exercises;
  late final DateTime _startedAt;
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _clockTimer;
  String _elapsed = '00:00';
  bool _showRest = false;

  @override
  void initState() {
    super.initState();
    _exercises = widget.routine.exercises
        .map((exercise) => exercise.copy())
        .toList();
    _startedAt = DateTime.now();
    _stopwatch.start();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final duration = _stopwatch.elapsed;
      setState(
        () => _elapsed =
            '${duration.inMinutes.toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}',
      );
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  int get _completedSets => _exercises.fold(
    0,
    (total, exercise) =>
        total + exercise.sets.where((set) => set.isCompleted).length,
  );
  double get _totalVolume => _exercises.fold<double>(
    0,
    (total, exercise) =>
        total +
        exercise.sets
            .where((set) => set.isCompleted)
            .fold<double>(0, (sum, set) => sum + set.weightKg * set.reps),
  );

  Future<void> _finishWorkout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF211318),
        title: const Text('Selesaikan sesi?'),
        content: Text(
          '$_completedSets set selesai · ${_totalVolume.toStringAsFixed(0)} kg total volume · $_elapsed durasi. Sesi ini akan disimpan ke Riwayat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Lanjut latihan'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: maxRepRed),
            child: const Text('Simpan sesi'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    Navigator.pop(
      context,
      WorkoutHistory(
        routineName: widget.routine.name,
        category: widget.routine.category,
        date: _startedAt,
        durationMinutes: _stopwatch.elapsed.inMinutes,
        exercises: _exercises.map((exercise) => exercise.copy()).toList(),
      ),
    );
  }

  Future<void> _addExercise() async {
    const choices = [
      ('Dumbbell Shoulder Press', 'Bahu', MediaImages.workoutUpper),
      ('Cable Row', 'Punggung', MediaImages.workoutPull),
      ('Leg Curl', 'Hamstring', MediaImages.workoutLegs),
      ('Dumbbell Fly', 'Dada', MediaImages.workoutPush),
      ('Barbell Deadlift', 'Punggung & kaki', MediaImages.workoutBarbell),
      ('Plank', 'Core', MediaImages.recoveryStretching),
    ];
    final selected = await showModalBottomSheet<ExerciseItem>(
      context: context,
      backgroundColor: const Color(0xFF1A0D12),
      isScrollControlled: true,
      builder: (context) => _ExercisePicker(choices: choices),
    );
    if (selected == null || !mounted) return;
    setState(() => _exercises.add(selected));
    AppAlert.show(context, '${selected.name} ditambahkan ke sesi.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF0C080A),
    appBar: AppBar(
      leading: IconButton(
        onPressed: () => Navigator.maybePop(context),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      titleSpacing: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.routine.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          Text(
            '$_elapsed  ·  sesi berjalan',
            style: const TextStyle(fontSize: 10, color: maxRepMuted),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Panduan sesi',
          onPressed: () => _showInfo(context),
          icon: const Icon(Icons.help_outline_rounded, color: maxRepRose),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: FilledButton(
            onPressed: _finishWorkout,
            style: FilledButton.styleFrom(
              backgroundColor: maxRepRed,
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text('Selesai', style: TextStyle(fontSize: 11)),
          ),
        ),
      ],
    ),
    body: SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(17, 7, 17, 24),
        children: [
          const FeatureInfoBanner(
            title: 'Cara mencatat set',
            description:
                'Masukkan beban (kg) dan reps, lalu centang setelah set selesai. Total volume = beban × reps; centang akan memulai jeda istirahat otomatis.',
            icon: Icons.fitness_center_rounded,
          ),
          const SizedBox(height: 12),
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.bolt_rounded, color: maxRepRose),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    '$_completedSets set selesai',
                    style: const TextStyle(
                      color: maxRepText,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  '${_totalVolume.toStringAsFixed(0)} kg volume',
                  style: const TextStyle(
                    color: maxRepRose,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          if (_showRest) ...[
            RestTimerBanner(
              initialSeconds: widget.defaultRestSeconds,
              onSkip: () => setState(() => _showRest = false),
            ),
            const SizedBox(height: 11),
          ],
          ..._exercises.asMap().entries.map(
            (entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _ExerciseCard(
                key: ValueKey(entry.value),
                index: entry.key,
                exercise: entry.value,
                onChanged: () => setState(() {}),
                onSetCompleted: () => setState(() => _showRest = true),
                onAddSet: () => setState(
                  () => entry.value.sets.add(
                    entry.value.sets.isEmpty
                          ? SetItem(weightKg: 0, reps: 10)
                          : entry.value.sets.last.copy()
                      ..isCompleted = false,
                  ),
                ),
                onRemoveSet: (set) =>
                    setState(() => entry.value.sets.remove(set)),
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: _addExercise,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Tambah Gerakan'),
            style: OutlinedButton.styleFrom(
              foregroundColor: maxRepRose,
              side: BorderSide(color: maxRepRose.withValues(alpha: 0.5)),
              padding: const EdgeInsets.symmetric(vertical: 13),
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: _finishWorkout,
            icon: const Icon(Icons.flag_rounded),
            label: const Text('Selesaikan sesi & simpan'),
            style: TextButton.styleFrom(foregroundColor: maxRepRose),
          ),
        ],
      ),
    ),
  );

  void _showInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF211318),
        title: const Text('Panduan sesi latihan'),
        content: const Text(
          'Catat berat dan repetisi aktual. Tandai set selesai untuk memulai rest timer. Volume yang ditampilkan menghitung set yang sudah selesai dan sesi tersimpan sebagai riwayat.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    super.key,
    required this.index,
    required this.exercise,
    required this.onChanged,
    required this.onSetCompleted,
    required this.onAddSet,
    required this.onRemoveSet,
  });

  final int index;
  final ExerciseItem exercise;
  final VoidCallback onChanged, onSetCompleted, onAddSet;
  final ValueChanged<SetItem> onRemoveSet;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.fromLTRB(13, 13, 11, 9),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            NetworkMediaImage(
              imageUrl: exercise.imageUrl.isNotEmpty
                  ? exercise.imageUrl
                  : MediaImages.workoutGymHero,
              width: 44,
              height: 44,
              borderRadius: 12,
              fallbackIcon: Icons.fitness_center_rounded,
              overlayGradient: true,
              overlayChild: Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: maxRepRed.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      '${index + 1}'.padLeft(2, '0'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 8,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      color: maxRepText,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${exercise.muscleGroup} · ${exercise.note}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: maxRepMuted, fontSize: 9),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        const Row(
          children: [
            SizedBox(width: 38, child: Text('SET', style: _headerStyle)),
            Expanded(
              child: Center(child: Text('BEBAN (KG)', style: _headerStyle)),
            ),
            SizedBox(width: 7),
            Expanded(
              child: Center(child: Text('REPS', style: _headerStyle)),
            ),
            SizedBox(width: 40),
          ],
        ),
        const SizedBox(height: 4),
        ...exercise.sets.asMap().entries.map(
          (entry) => _SetRow(
            key: ValueKey(entry.value),
            number: entry.key + 1,
            set: entry.value,
            onChanged: onChanged,
            onCompleted: onSetCompleted,
            onRemove: () => onRemoveSet(entry.value),
          ),
        ),
        TextButton.icon(
          onPressed: onAddSet,
          icon: const Icon(Icons.add_rounded, size: 17),
          label: const Text('Tambah Set'),
          style: TextButton.styleFrom(
            foregroundColor: maxRepRose,
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    ),
  );
}

const TextStyle _headerStyle = TextStyle(
  color: maxRepMuted,
  fontSize: 8,
  fontWeight: FontWeight.w800,
  letterSpacing: 0.6,
);

class _SetRow extends StatefulWidget {
  const _SetRow({
    super.key,
    required this.number,
    required this.set,
    required this.onChanged,
    required this.onCompleted,
    required this.onRemove,
  });
  final int number;
  final SetItem set;
  final VoidCallback onChanged, onCompleted, onRemove;
  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late final TextEditingController _weight;
  late final TextEditingController _reps;

  @override
  void initState() {
    super.initState();
    _weight = TextEditingController(text: _numberText(widget.set.weightKg));
    _reps = TextEditingController(text: '${widget.set.reps}');
  }

  @override
  void didUpdateWidget(covariant _SetRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.set != widget.set) {
      _weight.text = _numberText(widget.set.weightKg);
      _reps.text = '${widget.set.reps}';
    }
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 5),
    child: Row(
      children: [
        SizedBox(
          width: 38,
          child: Text(
            '${widget.number}'.padLeft(2, '0'),
            style: const TextStyle(
              color: maxRepText,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          child: _numberField(_weight, 'kg', (value) {
            widget.set.weightKg = double.tryParse(value) ?? 0;
            widget.onChanged();
          }),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: _numberField(_reps, 'x', (value) {
            widget.set.reps = int.tryParse(value) ?? 0;
            widget.onChanged();
          }, decimal: false),
        ),
        SizedBox(
          width: 40,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 26,
                height: 36,
                child: Checkbox(
                  value: widget.set.isCompleted,
                  onChanged: (value) {
                    widget.set.isCompleted = value ?? false;
                    widget.onChanged();
                    if (value == true) widget.onCompleted();
                  },
                  activeColor: maxRepGreen,
                  side: const BorderSide(color: maxRepMuted),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              GestureDetector(
                onTap: widget.onRemove,
                child: const Icon(
                  Icons.close_rounded,
                  size: 13,
                  color: maxRepMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _numberField(
    TextEditingController controller,
    String suffix,
    ValueChanged<String> onChanged, {
    bool decimal = true,
  }) => TextField(
    controller: controller,
    textAlign: TextAlign.center,
    keyboardType: TextInputType.numberWithOptions(decimal: decimal),
    inputFormatters: [
      FilteringTextInputFormatter.allow(
        decimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]'),
      ),
    ],
    style: const TextStyle(
      color: maxRepText,
      fontSize: 12,
      fontWeight: FontWeight.w700,
    ),
    decoration: InputDecoration(
      suffixText: suffix,
      suffixStyle: const TextStyle(color: maxRepMuted, fontSize: 9),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.06),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
      ),
    ),
    onChanged: onChanged,
  );
}

class _ExercisePicker extends StatefulWidget {
  const _ExercisePicker({required this.choices});
  final List<(String, String, String)> choices;
  @override
  State<_ExercisePicker> createState() => _ExercisePickerState();
}

class _ExercisePickerState extends State<_ExercisePicker> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _muscleGroup = TextEditingController();
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _muscleGroup.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        17,
        16,
        17,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tambah gerakan',
              style: TextStyle(
                color: maxRepText,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            ...widget.choices.map(
              (choice) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: NetworkMediaImage(
                  imageUrl: choice.$3,
                  width: 42,
                  height: 42,
                  borderRadius: 10,
                  fallbackIcon: Icons.fitness_center_rounded,
                ),
                title: Text(
                  choice.$1,
                  style: const TextStyle(color: maxRepText, fontSize: 13),
                ),
                subtitle: Text(
                  choice.$2,
                  style: const TextStyle(color: maxRepMuted, fontSize: 10),
                ),
                trailing: const Icon(
                  Icons.add_circle_outline_rounded,
                  color: maxRepRose,
                ),
                onTap: () => Navigator.pop(
                  context,
                  ExerciseItem(
                    name: choice.$1,
                    muscleGroup: choice.$2,
                    imageUrl: choice.$3,
                    sets: [SetItem(weightKg: 0, reps: 10)],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nama gerakan custom',
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _muscleGroup,
              decoration: const InputDecoration(
                labelText: 'Kelompok otot',
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              minLines: 1,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Catatan teknik (opsional)',
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  final name = _name.text.trim();
                  final muscleGroup = _muscleGroup.text.trim();
                  if (name.isEmpty || muscleGroup.isEmpty) {
                    AppAlert.show(
                      context,
                      'Isi nama gerakan dan kelompok otot.',
                      isError: true,
                    );
                    return;
                  }
                  Navigator.pop(
                    context,
                    ExerciseItem(
                      name: name,
                      muscleGroup: muscleGroup,
                      imageUrl: MediaImages.workoutGymHero,
                      note: _note.text.trim().isEmpty
                          ? 'Jaga tempo dan rentang gerak tetap terkontrol.'
                          : _note.text.trim(),
                      sets: [SetItem(weightKg: 0, reps: 10)],
                    ),
                  );
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('Simpan gerakan custom'),
                style: FilledButton.styleFrom(backgroundColor: maxRepRed),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

String _numberText(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : '$value';
