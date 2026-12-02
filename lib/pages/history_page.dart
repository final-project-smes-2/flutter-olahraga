import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/app_state.dart';
import '../data/media_images.dart';
import '../models/workout_model.dart';
import '../widgets/app_alert.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/network_media_image.dart';
import '../widgets/yearly_progress_grid.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.state});
  final MaxRepState state;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _filter = 'Semua';
  static const _filters = ['Semua', 'Push', 'Pull', 'Legs', 'Custom'];

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.state,
    builder: (context, _) {
      final entries =
          widget.state.history
              .where((entry) => _filter == 'Semua' || entry.category == _filter)
              .toList()
            ..sort((a, b) => b.date.compareTo(a.date));
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          children: [
            const Text(
              'Riwayat',
              style: TextStyle(
                color: maxRepText,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Konsistensi hari ini, progres untuk esok.',
              style: TextStyle(color: maxRepMuted, fontSize: 12),
            ),
            const SizedBox(height: 15),
            const FeatureInfoBanner(
              title: 'Rekam jejak latihanmu',
              description:
                  'Sesi yang disimpan membantu melihat konsistensi dan kenaikan volume. Volume adalah akumulasi beban × repetisi pada set yang selesai.',
              icon: Icons.insights_rounded,
            ),
            const SizedBox(height: 12),
            YearlyProgressGrid(state: widget.state),
            const SizedBox(height: 15),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  final selected = filter == _filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: ChoiceChip(
                      label: Text(filter),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _filter = filter),
                      backgroundColor: Colors.white.withValues(alpha: 0.05),
                      selectedColor: maxRepRed.withValues(alpha: 0.35),
                      side: BorderSide(
                        color: selected
                            ? maxRepRed.withValues(alpha: 0.7)
                            : Colors.white.withValues(alpha: 0.16),
                      ),
                      labelStyle: TextStyle(
                        color: selected ? maxRepRose : maxRepMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),
            if (entries.isEmpty)
              const GlassCard(
                child: Center(
                  child: Text(
                    'Belum ada sesi pada filter ini.',
                    style: TextStyle(color: maxRepMuted, fontSize: 12),
                  ),
                ),
              ),
            ...entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _HistoryCard(
                  entry: entry,
                  onTap: () => _showDetails(context, entry),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  void _showDetails(BuildContext context, WorkoutHistory entry) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF160B10),
      builder: (context) => _HistoryDetails(
        entry: entry,
        onDelete: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              backgroundColor: const Color(0xFF211318),
              title: const Text('Hapus sesi?'),
              content: const Text('Sesi ini akan dihapus dari riwayat.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  style: FilledButton.styleFrom(backgroundColor: maxRepRed),
                  child: const Text('Hapus'),
                ),
              ],
            ),
          );
          if (confirmed == true && mounted && context.mounted) {
            widget.state.removeHistory(entry);
            Navigator.pop(context);
            AppAlert.show(
              this.context,
              'Sesi ${entry.routineName} berhasil dihapus.',
            );
          }
        },
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry, required this.onTap});
  final WorkoutHistory entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GlassCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            NetworkMediaImage(
              imageUrl: MediaImages.forWorkoutCategory(entry.category),
              width: 46,
              height: 46,
              borderRadius: 12,
              fallbackIcon: Icons.fitness_center_rounded,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.routineName,
                    style: const TextStyle(
                      color: maxRepText,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    DateFormat('EEE, d MMM yyyy').format(entry.date),
                    style: const TextStyle(color: maxRepMuted, fontSize: 10),
                  ),
                ],
              ),
            ),
            GlassBadge(label: entry.category),
          ],
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            _Metric(
              icon: Icons.schedule_rounded,
              label: '${entry.durationMinutes} min',
            ),
            const SizedBox(width: 12),
            _Metric(
              icon: Icons.check_circle_outline_rounded,
              label: '${entry.completedSets} set',
            ),
            const Spacer(),
            Text(
              '${entry.totalVolume.toStringAsFixed(0)} kg',
              style: const TextStyle(
                color: maxRepRose,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 13, color: maxRepMuted),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: maxRepMuted, fontSize: 9)),
    ],
  );
}

class _HistoryDetails extends StatelessWidget {
  const _HistoryDetails({required this.entry, required this.onDelete});
  final WorkoutHistory entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: FractionallySizedBox(
      heightFactor: 0.86,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(19, 17, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.routineName,
                        style: const TextStyle(
                          color: maxRepText,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${DateFormat('d MMM yyyy').format(entry.date)} · ${entry.durationMinutes} menit · ${entry.category}',
                        style: const TextStyle(
                          color: maxRepMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded, color: maxRepMuted),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.white.withValues(alpha: 0.12)),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: entry.exercises
                  .map(
                    (exercise) => Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: GlassCard(
                        padding: const EdgeInsets.all(13),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                NetworkMediaImage(
                                  imageUrl: exercise.imageUrl.isNotEmpty
                                      ? exercise.imageUrl
                                      : MediaImages.forWorkoutCategory(
                                          entry.category,
                                        ),
                                  width: 38,
                                  height: 38,
                                  borderRadius: 10,
                                  fallbackIcon: Icons.fitness_center_rounded,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                        exercise.muscleGroup,
                                        style: const TextStyle(
                                          color: maxRepMuted,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 7),
                            ...exercise.sets.asMap().entries.map(
                              (set) => Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Row(
                                  children: [
                                    Text(
                                      'Set ${set.key + 1}',
                                      style: const TextStyle(
                                        color: maxRepMuted,
                                        fontSize: 10,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${_formatWeight(set.value.weightKg)} kg × ${set.value.reps} reps${set.value.isCompleted ? '  ✓' : ''}',
                                      style: const TextStyle(
                                        color: maxRepText,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 15),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Volume ${entry.totalVolume.toStringAsFixed(0)} kg',
                    style: const TextStyle(
                      color: maxRepRose,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 17),
                  label: const Text('Hapus sesi'),
                  style: TextButton.styleFrom(foregroundColor: maxRepRose),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

String _formatWeight(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : '$value';
