import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/app_state.dart';
import '../models/workout_model.dart';
import 'app_alert.dart';
import 'liquid_glass.dart';

class YearlyProgressGrid extends StatefulWidget {
  const YearlyProgressGrid({super.key, required this.state});

  final MaxRepState state;

  @override
  State<YearlyProgressGrid> createState() => _YearlyProgressGridState();
}

class _YearlyProgressGridState extends State<YearlyProgressGrid> {
  static const double _cellPitch = 15;
  final ScrollController _scrollController = ScrollController();
  late DateTime _selectedDate;
  bool _didScrollToLatest = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = _dateOnly(DateTime.now());
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToLatest());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToLatest() {
    if (_didScrollToLatest || !_scrollController.hasClients) return;
    _didScrollToLatest = true;
    _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
  }

  Future<void> _editSelectedDate() => SubmitDailyProgressSheet.show(
    context,
    state: widget.state,
    initialDate: _selectedDate,
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.state,
    builder: (context, _) {
      final today = _dateOnly(DateTime.now());
      final startDate = today.subtract(const Duration(days: 364));
      final dates = List<DateTime>.generate(
        365,
        (index) => startDate.add(Duration(days: index)),
      );
      final leadingBlanks = dates.first.weekday - 1;
      final weekCount = (leadingBlanks + dates.length + 6) ~/ 7;
      final selectedEntry = widget.state.getProgressForDate(_selectedDate);

      return GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Aktivitas & progres 365 hari',
              style: TextStyle(
                color: maxRepText,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            const FeatureInfoBanner(
              title: 'Simpan progres, lihat konsistensi',
              description:
                  'Submit progres mencatat aktivitas, berat badan, volume atau poin, fokus, dan catatan harian. Grid 365 hari membantu melihat pola aktif, streak saat ini, serta rekor konsistensi.',
              icon: Icons.calendar_month_rounded,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _YearStat(
                    label: 'Hari aktif',
                    value: '${widget.state.activeDaysThisYear}',
                    icon: Icons.bolt_rounded,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: _YearStat(
                    label: 'Streak aktif',
                    value: '${widget.state.currentStreakDays} hari',
                    icon: Icons.local_fire_department_rounded,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: _YearStat(
                    label: 'Rekor streak',
                    value: '${widget.state.longestStreakDays} hari',
                    icon: Icons.emoji_events_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 25,
                  child: Column(
                    children: List.generate(7, (row) {
                      final label = switch (row) {
                        0 => 'S',
                        2 => 'R',
                        4 => 'J',
                        _ => '',
                      };
                      return SizedBox(
                        width: 25,
                        height: _cellPitch,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            label,
                            style: const TextStyle(
                              color: maxRepMuted,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(weekCount, (weekIndex) {
                        return Column(
                          children: List.generate(7, (weekdayIndex) {
                            final dateIndex =
                                weekIndex * 7 + weekdayIndex - leadingBlanks;
                            if (dateIndex < 0 || dateIndex >= dates.length) {
                              return const SizedBox(
                                width: _cellPitch,
                                height: _cellPitch,
                              );
                            }
                            final date = dates[dateIndex];
                            final entry = widget.state.getProgressForDate(date);
                            final selected = _sameDate(date, _selectedDate);
                            return SizedBox(
                              width: _cellPitch,
                              height: _cellPitch,
                              child: Tooltip(
                                message:
                                    '${DateFormat('d MMM yyyy').format(date)} · ${entry == null ? 'Belum ada log' : _levelLabel(entry.intensityLevel)}',
                                child: InkWell(
                                  onTap: () =>
                                      setState(() => _selectedDate = date),
                                  borderRadius: BorderRadius.circular(4),
                                  child: Container(
                                    margin: const EdgeInsets.all(1.5),
                                    decoration: _cellDecoration(
                                      entry?.intensityLevel ?? 0,
                                      selected: selected,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                const Text(
                  'Less',
                  style: TextStyle(color: maxRepMuted, fontSize: 9),
                ),
                const SizedBox(width: 6),
                for (var level = 0; level <= 4; level++)
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: _cellDecoration(level),
                  ),
                const Text(
                  'More',
                  style: TextStyle(color: maxRepMuted, fontSize: 9),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${DateFormat('MMM yyyy').format(startDate)} – ${DateFormat('MMM yyyy').format(today)}',
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: maxRepMuted, fontSize: 9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _DailyProgressDetail(
              date: _selectedDate,
              entry: selectedEntry,
              onEdit: _editSelectedDate,
            ),
            const SizedBox(height: 9),
            SizedBox(
              width: double.infinity,
              child: SubmitDailyProgressButton(state: widget.state),
            ),
          ],
        ),
      );
    },
  );
}

class _YearStat extends StatelessWidget {
  const _YearStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.045),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: maxRepRose),
        const SizedBox(height: 5),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: maxRepText,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: maxRepMuted, fontSize: 8),
        ),
      ],
    ),
  );
}

class _DailyProgressDetail extends StatelessWidget {
  const _DailyProgressDetail({
    required this.date,
    required this.entry,
    required this.onEdit,
  });

  final DateTime date;
  final DailyProgressEntry? entry;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.045),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                DateFormat('EEEE, d MMMM yyyy').format(date),
                style: const TextStyle(
                  color: maxRepText,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (entry != null)
              GlassBadge(
                label: 'Level ${entry!.intensityLevel}',
                color: _levelColor(entry!.intensityLevel),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (entry == null)
          const Text(
            'Belum ada progres tersimpan untuk tanggal ini.',
            style: TextStyle(color: maxRepMuted, fontSize: 10),
          )
        else ...[
          Text(
            'Fokus: ${entry!.focusLabel}',
            style: const TextStyle(
              color: maxRepRose,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${_levelLabel(entry!.intensityLevel)} · ${entry!.volumeKg.toStringAsFixed(0)} kg volume/poin'
            '${entry!.bodyWeightKg == null ? '' : ' · ${entry!.bodyWeightKg!.toStringAsFixed(1)} kg berat badan'}',
            style: const TextStyle(color: maxRepMuted, fontSize: 10),
          ),
          if (entry!.note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              entry!.note,
              style: const TextStyle(
                color: maxRepText,
                fontSize: 10,
                height: 1.35,
              ),
            ),
          ],
        ],
        const SizedBox(height: 7),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_calendar_rounded, size: 16),
            label: const Text('Edit / Submit Tanggal Ini'),
            style: TextButton.styleFrom(
              foregroundColor: maxRepRose,
              textStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class SubmitDailyProgressButton extends StatelessWidget {
  const SubmitDailyProgressButton({
    super.key,
    required this.state,
    this.initialDate,
    this.label = 'Submit Progres Harian',
  });

  final MaxRepState state;
  final DateTime? initialDate;
  final String label;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: () {
      SubmitDailyProgressSheet.show(
        context,
        state: state,
        initialDate: initialDate,
      );
    },
    icon: const Icon(Icons.add_task_rounded, size: 18),
    label: Text(label),
    style: FilledButton.styleFrom(
      backgroundColor: maxRepRed,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 15),
      textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
    ),
  );
}

class SubmitDailyProgressSheet extends StatefulWidget {
  const SubmitDailyProgressSheet({
    super.key,
    required this.state,
    required this.initialDate,
  });

  final MaxRepState state;
  final DateTime initialDate;

  static Future<void> show(
    BuildContext context, {
    required MaxRepState state,
    DateTime? initialDate,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => SubmitDailyProgressSheet(
      state: state,
      initialDate: initialDate ?? DateTime.now(),
    ),
  );

  @override
  State<SubmitDailyProgressSheet> createState() =>
      _SubmitDailyProgressSheetState();
}

class _SubmitDailyProgressSheetState extends State<SubmitDailyProgressSheet> {
  late DateTime _date;
  late int _intensity;
  late String _focus;
  late final TextEditingController _focusController;
  late final TextEditingController _weightController;
  late final TextEditingController _volumeController;
  late final TextEditingController _noteController;

  static const _focusOptions = [
    'Push Day',
    'Pull Day',
    'Leg Day',
    'Bulking Surplus',
    'Cutting / Diet',
    'Rest & Recovery',
  ];

  @override
  void initState() {
    super.initState();
    _date = _dateOnly(widget.initialDate);
    final existing = widget.state.getProgressForDate(_date);
    _intensity = existing?.intensityLevel ?? 2;
    _focus =
        existing?.focusLabel ??
        (widget.state.mode == NutritionMode.bulking
            ? 'Bulking Surplus'
            : 'Cutting / Diet');
    _focusController = TextEditingController(text: _focus);
    _weightController = TextEditingController(
      text: _formatWeight(
        existing?.bodyWeightKg ?? widget.state.profile.weightKg,
      ),
    );
    _volumeController = TextEditingController(
      text: existing?.volumeKg.toStringAsFixed(0) ?? '0',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
  }

  @override
  void dispose() {
    _focusController.dispose();
    _weightController.dispose();
    _volumeController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final today = _dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: today.subtract(const Duration(days: 364)),
      lastDate: today,
      helpText: 'Pilih tanggal progres',
    );
    if (picked == null || !mounted) return;
    _loadDate(picked);
  }

  void _loadDate(DateTime date) {
    final normalizedDate = _dateOnly(date);
    final existing = widget.state.getProgressForDate(normalizedDate);
    setState(() {
      _date = normalizedDate;
      _intensity = existing?.intensityLevel ?? 2;
      _focus =
          existing?.focusLabel ??
          (widget.state.mode == NutritionMode.bulking
              ? 'Bulking Surplus'
              : 'Cutting / Diet');
      _focusController.text = _focus;
      _weightController.text = _formatWeight(
        existing?.bodyWeightKg ?? widget.state.profile.weightKg,
      );
      _volumeController.text = existing?.volumeKg.toStringAsFixed(0) ?? '0';
      _noteController.text = existing?.note ?? '';
    });
  }

  void _submit() {
    final weightText = _weightController.text.trim();
    final weight = weightText.isEmpty
        ? widget.state.profile.weightKg
        : double.tryParse(weightText);
    final volume = double.tryParse(_volumeController.text.trim());
    final focus = _focusController.text.trim();

    if ((weightText.isNotEmpty && (weight == null || weight <= 0)) ||
        volume == null ||
        volume < 0 ||
        focus.isEmpty) {
      AppAlert.show(
        context,
        'Periksa berat, volume, dan fokus progres harian.',
        isError: true,
      );
      return;
    }

    widget.state.submitDailyProgress(
      date: _date,
      intensityLevel: _intensity,
      bodyWeightKg: weight,
      volumeKg: volume,
      focusLabel: focus,
      note: _noteController.text,
    );
    AppAlert.show(context, 'Progres harian berhasil disimpan.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final today = _dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          14,
          10,
          14,
          14 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: GlassCard(
          active: true,
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Submit Progres Harian',
                  style: TextStyle(
                    color: maxRepText,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Simpan latihan, nutrisi, berat badan, dan catatan hari ini.',
                  style: TextStyle(color: maxRepMuted, fontSize: 10),
                ),
                const SizedBox(height: 13),
                Wrap(
                  spacing: 7,
                  children: [
                    _QuickDateChip(
                      label: 'Hari Ini',
                      selected: _sameDate(_date, today),
                      onTap: () => _loadDate(today),
                    ),
                    _QuickDateChip(
                      label: 'Kemarin',
                      selected: _sameDate(_date, yesterday),
                      onTap: () => _loadDate(yesterday),
                    ),
                    ActionChip(
                      avatar: const Icon(
                        Icons.calendar_month_rounded,
                        size: 15,
                        color: maxRepRose,
                      ),
                      label: Text(
                        DateFormat('d MMM yyyy').format(_date),
                        style: const TextStyle(color: maxRepText, fontSize: 10),
                      ),
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.15),
                      ),
                      onPressed: _selectDate,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Level progres / intensitas',
                  style: TextStyle(
                    color: maxRepText,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: List.generate(5, (level) {
                    return ChoiceChip(
                      label: Text('$level · ${_levelShortLabel(level)}'),
                      selected: _intensity == level,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _intensity = level),
                      selectedColor: _levelColor(level).withValues(alpha: 0.25),
                      backgroundColor: Colors.white.withValues(alpha: 0.04),
                      side: BorderSide(
                        color: _intensity == level
                            ? _levelColor(level)
                            : Colors.white.withValues(alpha: 0.14),
                      ),
                      labelStyle: TextStyle(
                        color: _intensity == level
                            ? _levelColor(level)
                            : maxRepMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Fokus hari ini',
                  style: TextStyle(
                    color: maxRepText,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 3,
                  children: _focusOptions.map((option) {
                    final selected = _focusController.text == option;
                    return ChoiceChip(
                      label: Text(option),
                      selected: selected,
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() {
                          _focus = option;
                          _focusController.text = option;
                        });
                      },
                      selectedColor: maxRepRed.withValues(alpha: 0.25),
                      backgroundColor: Colors.white.withValues(alpha: 0.04),
                      side: BorderSide(
                        color: selected
                            ? maxRepRose.withValues(alpha: 0.75)
                            : Colors.white.withValues(alpha: 0.12),
                      ),
                      labelStyle: TextStyle(
                        color: selected ? maxRepRose : maxRepMuted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 7),
                TextField(
                  controller: _focusController,
                  onChanged: (value) => setState(() => _focus = value),
                  style: const TextStyle(color: maxRepText, fontSize: 11),
                  decoration: const InputDecoration(
                    labelText: 'Atau tulis fokus sendiri',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(color: maxRepText, fontSize: 11),
                        decoration: const InputDecoration(
                          labelText: 'Berat badan (kg), opsional',
                          helperText: 'Kosong = berat profil saat ini',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: TextField(
                        controller: _volumeController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(color: maxRepText, fontSize: 11),
                        decoration: const InputDecoration(
                          labelText: 'Volume / poin (kg)',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                TextField(
                  controller: _noteController,
                  minLines: 2,
                  maxLines: 3,
                  style: const TextStyle(color: maxRepText, fontSize: 11),
                  decoration: const InputDecoration(
                    labelText: 'Catatan progres harian',
                    hintText: 'Contoh: Bench naik 2,5 kg, protein terpenuhi.',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 13),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.save_rounded, size: 17),
                    label: const Text('Simpan Progres Harian'),
                    style: FilledButton.styleFrom(
                      backgroundColor: maxRepRed,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickDateChip extends StatelessWidget {
  const _QuickDateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    onSelected: (_) => onTap(),
    backgroundColor: Colors.white.withValues(alpha: 0.04),
    selectedColor: maxRepRed.withValues(alpha: 0.28),
    side: BorderSide(
      color: selected
          ? maxRepRose.withValues(alpha: 0.75)
          : Colors.white.withValues(alpha: 0.14),
    ),
    labelStyle: TextStyle(
      color: selected ? maxRepRose : maxRepMuted,
      fontSize: 10,
      fontWeight: FontWeight.w700,
    ),
  );
}

BoxDecoration _cellDecoration(int level, {bool selected = false}) {
  final color = switch (level) {
    1 => const Color(0x55FF2A4B),
    2 => const Color(0x99FF2A4B),
    3 => const Color(0xCCFF2A4B),
    4 => maxRepRed,
    _ => Colors.white.withValues(alpha: 0.06),
  };
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(3),
    border: Border.all(
      color: selected
          ? Colors.white.withValues(alpha: 0.9)
          : level == 4
          ? const Color(0xFFFFB2BE)
          : Colors.white.withValues(alpha: level == 0 ? 0.06 : 0.12),
      width: selected || level == 4 ? 1 : 0.5,
    ),
    boxShadow: level == 4
        ? const [BoxShadow(color: Color(0x55FF2A4B), blurRadius: 6)]
        : null,
  );
}

Color _levelColor(int level) => switch (level) {
  1 => const Color(0xFFFB7185),
  2 => const Color(0xFFFF526D),
  3 => const Color(0xFFFF3B5E),
  4 => maxRepRed,
  _ => maxRepMuted,
};

String _levelLabel(int level) => switch (level) {
  0 => 'Istirahat / recovery',
  1 => 'Ringan / pemulihan',
  2 => 'Cukup baik',
  3 => 'Target tercapai',
  4 => 'Puncak performa / PR',
  _ => 'Belum ada progres',
};

String _levelShortLabel(int level) => switch (level) {
  0 => 'Istirahat',
  1 => 'Ringan',
  2 => 'Cukup',
  3 => 'Target',
  4 => 'Puncak / PR',
  _ => 'Kosong',
};

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _sameDate(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

String _formatWeight(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);
