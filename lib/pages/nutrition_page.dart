import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../models/workout_model.dart';
import '../widgets/liquid_glass.dart';

class NutritionPage extends StatefulWidget {
  const NutritionPage({super.key, required this.state});
  final MaxRepState state;

  @override
  State<NutritionPage> createState() => _NutritionPageState();
}

class _NutritionPageState extends State<NutritionPage> {
  String _filter = 'Semua';
  String _mealTimeFilter = 'Semua Waktu';

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.state,
    builder: (context, _) {
      final foods = widget.state.menus
          .where(
            (item) =>
                (_filter == 'Semua' || item.category == _filter) &&
                _matchesMealTime(item.mealTime),
          )
          .toList();
      return SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
          children: [
            const _PageHeading(
              title: 'Nutrisi',
              subtitle: 'Fuel smart. Train hard. Recover better.',
            ),
            const SizedBox(height: 15),
            FeatureInfoBanner(
              title: 'Makan sesuai tujuan',
              description:
                  'Bulking memakai surplus kalori ringan dan protein 1,6–2,2 g/kg berat badan, disertai karbohidrat cukup untuk mendukung kenaikan massa dan tenaga. Cutting/Diet memakai defisit terkontrol dengan protein tinggi agar massa otot terjaga, latihan tetap bertenaga, dan kenyang lebih lama.',
              icon: Icons.restaurant_menu_rounded,
            ),
            const SizedBox(height: 18),
            const _SectionTitle('Pilih mode nutrisi'),
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: _ModeButton(
                    title: 'Bulking Surplus',
                    subtitle: 'Tambah massa & tenaga',
                    selected: widget.state.mode == NutritionMode.bulking,
                    color: maxRepAmber,
                    onTap: () => widget.state.setMode(NutritionMode.bulking),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: _ModeButton(
                    title: 'Diet / Lean Cut',
                    subtitle: 'Defisit terkontrol',
                    selected: widget.state.mode == NutritionMode.diet,
                    color: maxRepRose,
                    onTap: () => widget.state.setMode(NutritionMode.diet),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _DailyTargets(
              state: widget.state,
              onEdit: () => _editTargets(context),
            ),
            const SizedBox(height: 23),
            _SmartRecommendationCard(
              menu: widget.state.featuredRecommendation,
              modeLabel: widget.state.modeLabel,
              idealProteinGrams: widget.state.idealProteinGrams,
              weightKg: widget.state.profile.weightKg,
              onAdd: () =>
                  _addMenuToLog(context, widget.state.featuredRecommendation),
            ),
            const SizedBox(height: 19),
            Row(
              children: [
                const Expanded(
                  child: _SectionTitle('Rekomendasi menu & protein'),
                ),
                TextButton.icon(
                  onPressed: () => _addCustomMenu(context),
                  icon: const Icon(Icons.add_rounded, size: 17),
                  label: const Text('Buat custom'),
                  style: TextButton.styleFrom(
                    foregroundColor: maxRepRose,
                    textStyle: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _FilterRow(
              selected: _filter,
              onSelected: (filter) => setState(() => _filter = filter),
            ),
            const SizedBox(height: 7),
            _MealTimeFilter(
              selected: _mealTimeFilter,
              onSelected: (filter) => setState(() => _mealTimeFilter = filter),
            ),
            const SizedBox(height: 10),
            ...foods.map(
              (menu) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _MenuCard(
                  menu: menu,
                  onAdd: () => _addMenuToLog(context, menu),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const _SectionTitle('Log makanan hari ini'),
            const SizedBox(height: 4),
            const Text(
              'Centang porsi yang sudah dikonsumsi untuk menghitung asupan.',
              style: TextStyle(color: maxRepMuted, fontSize: 11),
            ),
            const SizedBox(height: 10),
            if (widget.state.foodLog.isEmpty)
              const GlassCard(
                child: Text(
                  'Belum ada makanan. Tambahkan menu dari katalog di atas.',
                  style: TextStyle(color: maxRepMuted, fontSize: 12),
                ),
              ),
            ...widget.state.foodLog.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _LogCard(
                  entry: entry,
                  onChanged: (value) => widget.state.toggleFood(entry, value),
                  onRemove: () => widget.state.removeFood(entry),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );

  bool _matchesMealTime(String mealTime) {
    if (_mealTimeFilter == 'Semua Waktu') return true;
    if (_mealTimeFilter == 'Post-Workout / Snack') {
      return mealTime.contains('Workout') || mealTime == 'Snack';
    }
    return mealTime == _mealTimeFilter;
  }

  void _addMenuToLog(BuildContext context, MealMenuItem menu) {
    widget.state.addFoodToLog(menu);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${menu.name} ditambahkan ke log hari ini.')),
    );
  }

  Future<void> _editTargets(BuildContext context) async {
    final calorie = TextEditingController(
      text: '${widget.state.calorieTarget}',
    );
    final protein = TextEditingController(
      text: '${widget.state.proteinTarget}',
    );
    final result = await showDialog<(int, int)>(
      context: context,
      builder: (context) => _InputDialog(
        title: 'Sesuaikan target harian',
        fields: [
          _DialogField(label: 'Kalori (kkal)', controller: calorie),
          _DialogField(label: 'Protein (g)', controller: protein),
        ],
      ),
    );
    calorie.dispose();
    protein.dispose();
    if (result != null) {
      widget.state.setNutritionTargets(calories: result.$1, protein: result.$2);
    }
  }

  Future<void> _addCustomMenu(BuildContext context) async {
    final name = TextEditingController();
    final calories = TextEditingController();
    final protein = TextEditingController();
    final carbs = TextEditingController();
    final fat = TextEditingController();
    final serving = TextEditingController(text: '1 porsi');
    String category = widget.state.modeLabel;
    String mealTime = 'Snack';
    final result = await showDialog<MealMenuItem>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF211318),
          title: const Text('Buat menu custom'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(name, 'Nama menu'),
                const SizedBox(height: 8),
                _field(serving, 'Takaran saji'),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: const [
                    DropdownMenuItem(value: 'Bulking', child: Text('Bulking')),
                    DropdownMenuItem(value: 'Cutting', child: Text('Cutting')),
                    DropdownMenuItem(
                      value: 'Sumber Protein',
                      child: Text('Sumber Protein'),
                    ),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => category = value ?? category),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: mealTime,
                  decoration: const InputDecoration(labelText: 'Waktu makan'),
                  items: const [
                    DropdownMenuItem(value: 'Sarapan', child: Text('Sarapan')),
                    DropdownMenuItem(
                      value: 'Makan Utama',
                      child: Text('Makan Utama'),
                    ),
                    DropdownMenuItem(
                      value: 'Pre-Workout',
                      child: Text('Pre-Workout'),
                    ),
                    DropdownMenuItem(
                      value: 'Post-Workout',
                      child: Text('Post-Workout'),
                    ),
                    DropdownMenuItem(value: 'Snack', child: Text('Snack')),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => mealTime = value ?? mealTime),
                ),
                const SizedBox(height: 8),
                _field(calories, 'Kalori (kkal)', numeric: true),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _field(protein, 'Protein (g)', numeric: true),
                    ),
                    const SizedBox(width: 7),
                    Expanded(child: _field(carbs, 'Karbo (g)', numeric: true)),
                    const SizedBox(width: 7),
                    Expanded(child: _field(fat, 'Lemak (g)', numeric: true)),
                  ],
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
                final kcal = int.tryParse(calories.text);
                final p = double.tryParse(protein.text);
                final c = double.tryParse(carbs.text);
                final f = double.tryParse(fat.text);
                if (name.text.trim().isEmpty ||
                    kcal == null ||
                    p == null ||
                    c == null ||
                    f == null ||
                    kcal <= 0 ||
                    serving.text.trim().isEmpty ||
                    p < 0 ||
                    c < 0 ||
                    f < 0) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Isi nama dan angka nutrisi yang valid.'),
                    ),
                  );
                  return;
                }
                Navigator.pop(
                  context,
                  MealMenuItem(
                    id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
                    name: name.text.trim(),
                    category: category,
                    servingSize: serving.text.trim(),
                    mealTime: mealTime,
                    calories: kcal,
                    protein: p,
                    carbs: c,
                    fat: f,
                    description: 'Menu tambahan buatanmu sendiri.',
                  ),
                );
              },
              style: FilledButton.styleFrom(backgroundColor: maxRepRed),
              child: const Text('Simpan & log'),
            ),
          ],
        ),
      ),
    );
    for (final controller in [name, calories, protein, carbs, fat, serving]) {
      controller.dispose();
    }
    if (result != null) widget.state.addCustomMenu(result);
  }
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: maxRepText,
          fontSize: 28,
          fontWeight: FontWeight.w800,
        ),
      ),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(color: maxRepMuted, fontSize: 12)),
    ],
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(
    title,
    style: const TextStyle(
      color: maxRepText,
      fontSize: 16,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.color,
    required this.onTap,
  });
  final String title, subtitle;
  final bool selected;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GlassCard(
    active: selected,
    onTap: onTap,
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          selected ? Icons.check_circle_rounded : Icons.circle_outlined,
          color: color,
          size: 18,
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(
            color: maxRepText,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(color: maxRepMuted, fontSize: 10),
        ),
      ],
    ),
  );
}

class _DailyTargets extends StatelessWidget {
  const _DailyTargets({required this.state, required this.onEdit});
  final MaxRepState state;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => GlassCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Target harian',
                style: TextStyle(
                  color: maxRepText,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
            TextButton(
              onPressed: onEdit,
              child: const Text(
                'Sesuaikan Target',
                style: TextStyle(color: maxRepRose, fontSize: 10),
              ),
            ),
          ],
        ),
        Text(
          '${state.caloriesConsumed} / ${state.calorieTarget} kkal',
          style: const TextStyle(
            color: maxRepText,
            fontWeight: FontWeight.w800,
            fontSize: 23,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(9),
          child: LinearProgressIndicator(
            value: (state.caloriesConsumed / state.calorieTarget).clamp(0, 1),
            minHeight: 8,
            backgroundColor: Colors.white.withValues(alpha: 0.10),
            valueColor: const AlwaysStoppedAnimation(maxRepRed),
          ),
        ),
        const SizedBox(height: 13),
        _MacroProgress(
          label: 'Protein',
          current: state.proteinConsumed,
          target: state.proteinTarget,
          unit: 'g',
          color: maxRepRose,
        ),
        const SizedBox(height: 10),
        _MacroProgress(
          label: 'Karbohidrat',
          current: state.carbsConsumed,
          target: state.carbTarget,
          unit: 'g',
          color: maxRepAmber,
        ),
        const SizedBox(height: 10),
        _MacroProgress(
          label: 'Lemak',
          current: state.fatConsumed,
          target: state.fatTarget,
          unit: 'g',
          color: maxRepGreen,
        ),
        const SizedBox(height: 8),
        Text(
          'Rekomendasi dari berat, tinggi, usia & aktivitas. Kalori rekomendasi: ${state.recommendedCalories} kkal.',
          style: const TextStyle(color: maxRepMuted, fontSize: 9),
        ),
      ],
    ),
  );
}

class _MacroProgress extends StatelessWidget {
  const _MacroProgress({
    required this.label,
    required this.current,
    required this.target,
    required this.unit,
    required this.color,
  });
  final String label, unit;
  final int current, target;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      SizedBox(
        width: 77,
        child: Text(
          label,
          style: const TextStyle(color: maxRepMuted, fontSize: 10),
        ),
      ),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: (current / target).clamp(0, 1),
            minHeight: 6,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ),
      SizedBox(
        width: 76,
        child: Text(
          '$current / $target $unit',
          textAlign: TextAlign.right,
          style: const TextStyle(
            color: maxRepText,
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: ['Semua', 'Bulking', 'Cutting', 'Sumber Protein'].map((filter) {
        final active = selected == filter;
        return Padding(
          padding: const EdgeInsets.only(right: 7),
          child: ChoiceChip(
            label: Text(filter),
            selected: active,
            showCheckmark: false,
            onSelected: (_) => onSelected(filter),
            backgroundColor: Colors.white.withValues(alpha: 0.05),
            selectedColor: maxRepRed.withValues(alpha: 0.35),
            side: BorderSide(
              color: active
                  ? maxRepRed.withValues(alpha: 0.7)
                  : Colors.white.withValues(alpha: 0.15),
            ),
            labelStyle: TextStyle(
              color: active ? maxRepRose : maxRepMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      }).toList(),
    ),
  );
}

class _MealTimeFilter extends StatelessWidget {
  const _MealTimeFilter({required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children:
          ['Semua Waktu', 'Sarapan', 'Makan Utama', 'Post-Workout / Snack'].map(
            (filter) {
              final active = selected == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 7),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: active,
                  showCheckmark: false,
                  onSelected: (_) => onSelected(filter),
                  backgroundColor: Colors.white.withValues(alpha: 0.04),
                  selectedColor: maxRepRed.withValues(alpha: 0.28),
                  side: BorderSide(
                    color: active
                        ? maxRepRose.withValues(alpha: 0.65)
                        : Colors.white.withValues(alpha: 0.12),
                  ),
                  labelStyle: TextStyle(
                    color: active ? maxRepRose : maxRepMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ).toList(),
    ),
  );
}

class _SmartRecommendationCard extends StatelessWidget {
  const _SmartRecommendationCard({
    required this.menu,
    required this.modeLabel,
    required this.idealProteinGrams,
    required this.weightKg,
    required this.onAdd,
  });

  final MealMenuItem menu;
  final String modeLabel;
  final int idealProteinGrams;
  final double weightKg;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => GlassCard(
    active: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.auto_awesome_rounded, color: maxRepRose, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Rekomendasi Terbaik untuk Mode $modeLabel Kamu',
                style: const TextStyle(
                  color: maxRepText,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        Text(
          menu.name,
          style: const TextStyle(
            color: maxRepText,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Takaran: ${menu.servingSize} · ${menu.mealTime}',
          style: const TextStyle(color: maxRepMuted, fontSize: 10),
        ),
        const SizedBox(height: 7),
        Text(
          'Kebutuhan protein ideal: ${_fmt(weightKg)} kg × 1,8 g = $idealProteinGrams g/hari.',
          style: const TextStyle(
            color: maxRepRose,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          menu.description,
          style: const TextStyle(color: maxRepMuted, fontSize: 10, height: 1.4),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _NutrientMetric(
                label: 'KALORI',
                value: '${menu.calories}',
                unit: 'kkal',
              ),
            ),
            Expanded(
              child: _NutrientMetric(
                label: 'PROTEIN',
                value: _fmt(menu.protein),
                unit: 'g',
              ),
            ),
            Expanded(
              child: _NutrientMetric(
                label: 'KARBO',
                value: _fmt(menu.carbs),
                unit: 'g',
              ),
            ),
            Expanded(
              child: _NutrientMetric(
                label: 'LEMAK',
                value: _fmt(menu.fat),
                unit: 'g',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 17),
            label: const Text('+ Tambah ke Log Hari Ini'),
            style: FilledButton.styleFrom(
              backgroundColor: maxRepRed,
              foregroundColor: Colors.white,
              textStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.menu, required this.onAdd});
  final MealMenuItem menu;
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.all(13),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                menu.name,
                style: const TextStyle(
                  color: maxRepText,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            GlassBadge(
              label: menu.category,
              color: _categoryColor(menu.category),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            const Icon(Icons.restaurant_rounded, size: 13, color: maxRepRose),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                menu.servingSize,
                style: const TextStyle(color: maxRepMuted, fontSize: 10),
              ),
            ),
            GlassBadge(
              label: menu.mealTime,
              color: maxRepRose,
              icon: Icons.schedule_rounded,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          menu.description,
          style: const TextStyle(color: maxRepMuted, fontSize: 10, height: 1.4),
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            Expanded(
              child: _NutrientMetric(
                label: 'KALORI',
                value: '${menu.calories}',
                unit: 'kkal',
              ),
            ),
            Expanded(
              child: _NutrientMetric(
                label: 'PROTEIN',
                value: _fmt(menu.protein),
                unit: 'g',
              ),
            ),
            Expanded(
              child: _NutrientMetric(
                label: 'KARBO',
                value: _fmt(menu.carbs),
                unit: 'g',
              ),
            ),
            Expanded(
              child: _NutrientMetric(
                label: 'LEMAK',
                value: _fmt(menu.fat),
                unit: 'g',
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 17),
            label: const Text('+ Tambah ke Log Hari Ini'),
            style: OutlinedButton.styleFrom(
              foregroundColor: maxRepRose,
              side: BorderSide(color: maxRepRose.withValues(alpha: 0.45)),
              textStyle: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _NutrientMetric extends StatelessWidget {
  const _NutrientMetric({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: maxRepMuted,
            fontSize: 8,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '$value $unit',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: maxRepText,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

Color _categoryColor(String category) => switch (category) {
  'Bulking' => maxRepAmber,
  'Cutting' => maxRepGreen,
  _ => maxRepRose,
};

class _LogCard extends StatelessWidget {
  const _LogCard({
    required this.entry,
    required this.onChanged,
    required this.onRemove,
  });
  final MealLogEntry entry;
  final ValueChanged<bool> onChanged;
  final VoidCallback onRemove;
  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: Row(
      children: [
        Checkbox(
          value: entry.consumed,
          onChanged: (value) => onChanged(value ?? false),
          activeColor: maxRepGreen,
          side: const BorderSide(color: maxRepMuted),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.menu.name,
                style: const TextStyle(
                  color: maxRepText,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${entry.menu.calories} kkal · ${_fmt(entry.menu.protein)}g protein',
                style: const TextStyle(color: maxRepMuted, fontSize: 9),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onRemove,
          tooltip: 'Hapus item',
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: maxRepRose,
            size: 19,
          ),
        ),
      ],
    ),
  );
}

class _InputDialog extends StatelessWidget {
  const _InputDialog({required this.title, required this.fields});
  final String title;
  final List<_DialogField> fields;
  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: const Color(0xFF211318),
    title: Text(title),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: fields
          .map(
            (field) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _field(field.controller, field.label, numeric: true),
            ),
          )
          .toList(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Batal'),
      ),
      FilledButton(
        onPressed: () {
          final values = fields
              .map((field) => int.tryParse(field.controller.text))
              .toList();
          if (values.every((value) => value != null && value > 0)) {
            Navigator.pop(context, (values[0]!, values[1]!));
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Kalori dan protein harus lebih besar dari 0.'),
              ),
            );
          }
        },
        style: FilledButton.styleFrom(backgroundColor: maxRepRed),
        child: const Text('Simpan'),
      ),
    ],
  );
}

class _DialogField {
  const _DialogField({required this.label, required this.controller});
  final String label;
  final TextEditingController controller;
}

Widget _field(
  TextEditingController controller,
  String label, {
  bool numeric = false,
}) => TextField(
  controller: controller,
  keyboardType: numeric
      ? const TextInputType.numberWithOptions(decimal: true)
      : TextInputType.text,
  decoration: InputDecoration(labelText: label, isDense: true),
);

String _fmt(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);
