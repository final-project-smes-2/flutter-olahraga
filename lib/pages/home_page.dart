import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../models/workout_model.dart';
import '../widgets/app_alert.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/yearly_progress_grid.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.state,
    required this.onStartWorkout,
  });

  final MaxRepState state;
  final ValueChanged<WorkoutRoutine> onStartWorkout;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: state,
    builder: (context, _) => SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'MaxRep',
                  style: const TextStyle(
                    color: maxRepText,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.1,
                  ),
                ),
              ),
              GlassBadge(
                label: state.modeLabel,
                icon: Icons.local_fire_department_rounded,
                color: state.mode == NutritionMode.bulking
                    ? maxRepAmber
                    : maxRepRose,
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'Hai ${state.profile.name}, siap tambah kuat?',
            style: const TextStyle(color: maxRepMuted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          const FeatureInfoBanner(
            title: 'Mulai dari satu langkah kecil',
            description:
                'Pilih rutin, catat beban dan repetisi, atur nutrisi, lalu pantau progresmu. Set yang dicentang akan memicu rest timer otomatis.',
          ),
          const SizedBox(height: 22),
          const _SectionTitle(title: 'Ringkasan minggu ini'),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Sesi minggu ini',
                  value: '${state.weeklySessions}',
                  icon: Icons.fitness_center_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'Volume (kg)',
                  value: _formatVolume(state.weeklyVolume),
                  icon: Icons.stacked_bar_chart_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'Kalori hari ini',
                  value: '${state.caloriesConsumed}/${state.calorieTarget}',
                  icon: Icons.local_fire_department_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: _SectionTitle(title: 'Pilih program latihan'),
              ),
              Text(
                '${state.routines.length} program',
                style: const TextStyle(color: maxRepMuted, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _addCustomRoutine(context, state),
            icon: const Icon(Icons.playlist_add_rounded),
            label: const Text('Buat Program Custom'),
            style: OutlinedButton.styleFrom(
              foregroundColor: maxRepRose,
              side: BorderSide(color: maxRepRose.withValues(alpha: 0.55)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 11),
          ...state.routines.map(
            (routine) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RoutineCard(
                routine: routine,
                onStart: () => onStartWorkout(routine),
              ),
            ),
          ),
          const SizedBox(height: 2),
          OutlinedButton.icon(
            onPressed: () => onStartWorkout(
              WorkoutRoutine(
                id: 'free-${DateTime.now().millisecondsSinceEpoch}',
                name: 'Latihan Bebas',
                category: 'Custom',
                estimatedMinutes: 0,
                targetMuscles: 'Pilih gerakanmu sendiri',
                exercises: [],
              ),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('+ Latihan Bebas'),
            style: OutlinedButton.styleFrom(
              foregroundColor: maxRepRose,
              side: BorderSide(color: maxRepRose.withValues(alpha: 0.55)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 17),
          YearlyProgressGrid(state: state),
          const SizedBox(height: 14),
          Center(
            child: Text(
              'Catat Beban, Atur Diet & Bulking, Capai Performa Terbaikmu.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: maxRepRose,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color: maxRepText,
      fontSize: 17,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.all(11),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: maxRepRose),
        const SizedBox(height: 10),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: maxRepText,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 2,
          style: const TextStyle(color: maxRepMuted, fontSize: 9, height: 1.2),
        ),
      ],
    ),
  );
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({required this.routine, required this.onStart});
  final WorkoutRoutine routine;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) => GlassCard(
    active: routine.id == 'push',
    padding: const EdgeInsets.all(15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: maxRepRed.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_iconFor(routine.category), color: maxRepRose),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    routine.name,
                    style: const TextStyle(
                      color: maxRepText,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    routine.targetMuscles,
                    style: const TextStyle(color: maxRepMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
            GlassBadge(label: routine.category),
          ],
        ),
        const SizedBox(height: 13),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _RoutineInfo(
              icon: Icons.grid_view_rounded,
              label: '${routine.exercises.length} gerakan',
            ),
            _RoutineInfo(
              icon: Icons.schedule_rounded,
              label: '${routine.estimatedMinutes} menit',
            ),
            FilledButton(
              onPressed: onStart,
              style: FilledButton.styleFrom(
                backgroundColor: maxRepRed,
                foregroundColor: Colors.white,
                visualDensity: VisualDensity.compact,
              ),
              child: const Text(
                'Mulai Sesi',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _RoutineInfo extends StatelessWidget {
  const _RoutineInfo({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 13, color: maxRepMuted),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: maxRepMuted, fontSize: 10)),
    ],
  );
}

IconData _iconFor(String category) => switch (category) {
  'Push' => Icons.fitness_center_rounded,
  'Legs' => Icons.directions_run_rounded,
  'Pull' => Icons.cable_rounded,
  _ => Icons.bolt_rounded,
};

String _formatVolume(double value) => value >= 1000
    ? '${(value / 1000).toStringAsFixed(1)}k'
    : value.toStringAsFixed(0);

Future<void> _addCustomRoutine(
  BuildContext context,
  MaxRepState state,
) async {
  final routine = await showDialog<WorkoutRoutine>(
    context: context,
    builder: (_) => const _CustomRoutineDialog(),
  );
  if (routine != null && context.mounted) {
    state.addRoutine(routine);
    AppAlert.show(context, '${routine.name} berhasil disimpan.');
  }
}

class _CustomRoutineDialog extends StatefulWidget {
  const _CustomRoutineDialog();

  @override
  State<_CustomRoutineDialog> createState() => _CustomRoutineDialogState();
}

class _CustomRoutineDialogState extends State<_CustomRoutineDialog> {
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _targetMuscles;
  late final TextEditingController _estimatedMinutes;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _category = TextEditingController(text: 'Custom');
    _targetMuscles = TextEditingController();
    _estimatedMinutes = TextEditingController(text: '45');
  }

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _targetMuscles.dispose();
    _estimatedMinutes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
      backgroundColor: const Color(0xFF211318),
      title: const Text('Buat program latihan'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nama program'),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: _targetMuscles,
              decoration: const InputDecoration(
                labelText: 'Target otot',
                hintText: 'Contoh: dada, bahu, trisep',
              ),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: _estimatedMinutes,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Estimasi durasi (menit)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final minutes = int.tryParse(_estimatedMinutes.text);
            if (_name.text.trim().isEmpty ||
                _category.text.trim().isEmpty ||
                _targetMuscles.text.trim().isEmpty ||
                minutes == null ||
                minutes < 0) {
              AppAlert.show(
                context,
                'Lengkapi nama, target, kategori, dan durasi.',
                isError: true,
              );
              return;
            }
            Navigator.pop(
              context,
              WorkoutRoutine(
                id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
                name: _name.text.trim(),
                category: _category.text.trim(),
                targetMuscles: _targetMuscles.text.trim(),
                estimatedMinutes: minutes,
                exercises: [],
              ),
            );
          },
          style: FilledButton.styleFrom(backgroundColor: maxRepRed),
          child: const Text('Simpan Program'),
        ),
      ],
    );
}
