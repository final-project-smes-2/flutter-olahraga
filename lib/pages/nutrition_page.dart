import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/media_images.dart';
import '../models/workout_model.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/network_media_image.dart';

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
                  onRemove: () => _removeFood(context, entry),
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
    _showNutritionSuccess(context, '${menu.name} ditambahkan ke log hari ini.');
  }

  void _removeFood(BuildContext context, MealLogEntry entry) {
    widget.state.removeFood(entry);
    _showNutritionSuccess(context, 'Log ${entry.menu.name} berhasil dihapus.');
  }

  Future<void> _editTargets(BuildContext context) async {
    final result = await showDialog<(int, int)>(
      context: context,
      builder: (_) => _InputDialog(
        title: 'Sesuaikan target harian',
        calories: widget.state.calorieTarget,
        protein: widget.state.proteinTarget,
      ),
    );
    if (result != null && context.mounted) {
      widget.state.setNutritionTargets(calories: result.$1, protein: result.$2);
      _showNutritionSuccess(context, 'Target harian berhasil disimpan.');
    }
  }

  Future<void> _addCustomMenu(BuildContext context) async {
    final result = await showDialog<MealMenuItem>(
      context: context,
      builder: (_) =>
          _CustomMenuDialog(initialCategory: widget.state.modeLabel),
    );
    if (result != null && context.mounted) {
      widget.state.addCustomMenu(result);
      _showNutritionSuccess(context, '${result.name} berhasil disimpan.');
    }
  }
}

void _showNutritionSuccess(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF211318),
        duration: const Duration(seconds: 2),
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: maxRepGreen.withValues(alpha: 0.45)),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: maxRepGreen,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: maxRepText,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}

class _CustomMenuDialog extends StatefulWidget {
  const _CustomMenuDialog({required this.initialCategory});

  final String initialCategory;

  @override
  State<_CustomMenuDialog> createState() => _CustomMenuDialogState();
}

class _CustomMenuDialogState extends State<_CustomMenuDialog> {
  late final TextEditingController _name;
  late final TextEditingController _calories;
  late final TextEditingController _protein;
  late final TextEditingController _carbs;
  late final TextEditingController _fat;
  late final TextEditingController _description;
  late final TextEditingController _serving;
  late final TextEditingController _imageUrl;
  late String _category;
  String _mealTime = 'Snack';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _calories = TextEditingController();
    _protein = TextEditingController();
    _carbs = TextEditingController();
    _fat = TextEditingController();
    _description = TextEditingController(
      text: 'Menu tambahan buatanmu sendiri.',
    );
    _serving = TextEditingController(text: '1 porsi');
    _imageUrl = TextEditingController();
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _name.dispose();
    _calories.dispose();
    _protein.dispose();
    _carbs.dispose();
    _fat.dispose();
    _description.dispose();
    _serving.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: const Color(0xFF211318),
    title: const Text('Buat menu custom'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _field(_name, 'Nama menu'),
          const SizedBox(height: 8),
          _field(_serving, 'Takaran saji'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _category,
            isExpanded: true,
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
                setState(() => _category = value ?? _category),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _description,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Deskripsi menu',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _mealTime,
            isExpanded: true,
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
                setState(() => _mealTime = value ?? _mealTime),
          ),
          const SizedBox(height: 8),
          _field(_calories, 'Kalori (kkal)', numeric: true),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _field(_protein, 'Protein (g)', numeric: true)),
              const SizedBox(width: 7),
              Expanded(child: _field(_carbs, 'Karbo (g)', numeric: true)),
              const SizedBox(width: 7),
              Expanded(child: _field(_fat, 'Lemak (g)', numeric: true)),
            ],
          ),
          const SizedBox(height: 8),
          _field(_imageUrl, 'URL Gambar (opsional)'),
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
          final kcal = int.tryParse(_calories.text);
          final protein = double.tryParse(_protein.text);
          final carbs = double.tryParse(_carbs.text);
          final fat = double.tryParse(_fat.text);
          if (_name.text.trim().isEmpty ||
              kcal == null ||
              protein == null ||
              carbs == null ||
              fat == null ||
              kcal <= 0 ||
              _serving.text.trim().isEmpty ||
              protein < 0 ||
              carbs < 0 ||
              fat < 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Isi nama dan angka nutrisi yang valid.'),
              ),
            );
            return;
          }
          final customImage = _imageUrl.text.trim();
          Navigator.pop(
            context,
            MealMenuItem(
              id: 'custom-${DateTime.now().microsecondsSinceEpoch}',
              name: _name.text.trim(),
              category: _category,
              servingSize: _serving.text.trim(),
              mealTime: _mealTime,
              calories: kcal,
              protein: protein,
              carbs: carbs,
              fat: fat,
              imageUrl: customImage.isNotEmpty
                  ? customImage
                  : MediaImages.forMealCategory(_category),
              description: _description.text.trim(),
            ),
          );
        },
        style: FilledButton.styleFrom(backgroundColor: maxRepRed),
        child: const Text('Simpan & log'),
      ),
    ],
  );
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
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: ['Semua', 'Bulking', 'Cutting', 'Sumber Protein'].map((filter) {
      final active = selected == filter;
      return ChoiceChip(
        label: Text(filter),
        selected: active,
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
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
      );
    }).toList(),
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
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NetworkMediaImage(
              imageUrl: menu.imageUrl.isNotEmpty
                  ? menu.imageUrl
                  : MediaImages.forMealCategory(menu.category),
              width: 68,
              height: 68,
              borderRadius: 13,
              fallbackIcon: Icons.restaurant_rounded,
              borderColor: maxRepRose.withValues(alpha: 0.4),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menu.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: maxRepText,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Takaran: ${menu.servingSize} · ${menu.mealTime}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: maxRepMuted, fontSize: 10),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Kebutuhan protein ideal: ${_fmt(weightKg)} kg × 1,8 g = $idealProteinGrams g/hari.',
          style: const TextStyle(
            color: maxRepRose,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          menu.description,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: maxRepMuted, fontSize: 10, height: 1.35),
        ),
        const SizedBox(height: 8),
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
        NetworkMediaImage(
          imageUrl: menu.imageUrl.isNotEmpty
              ? menu.imageUrl
              : MediaImages.forMealCategory(menu.category),
          width: double.infinity,
          height: 120,
          borderRadius: 15,
          fallbackIcon: Icons.restaurant_menu_rounded,
          overlayGradient: true,
          overlayChild: Padding(
            padding: const EdgeInsets.all(9),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: GlassBadge(
                    label: menu.category,
                    color: _categoryColor(menu.category),
                  ),
                ),
                GlassBadge(
                  label: menu.mealTime,
                  color: maxRepRose,
                  icon: Icons.schedule_rounded,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          menu.name,
          style: const TextStyle(
            color: maxRepText,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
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
        NetworkMediaImage(
          imageUrl: entry.menu.imageUrl.isNotEmpty
              ? entry.menu.imageUrl
              : MediaImages.forMealCategory(entry.menu.category),
          width: 42,
          height: 42,
          borderRadius: 11,
          fallbackIcon: Icons.restaurant_rounded,
        ),
        const SizedBox(width: 9),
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

class _InputDialog extends StatefulWidget {
  const _InputDialog({
    required this.title,
    required this.calories,
    required this.protein,
  });

  final String title;
  final int calories;
  final int protein;

  @override
  State<_InputDialog> createState() => _InputDialogState();
}

class _InputDialogState extends State<_InputDialog> {
  late final TextEditingController _calories;
  late final TextEditingController _protein;

  @override
  void initState() {
    super.initState();
    _calories = TextEditingController(text: '${widget.calories}');
    _protein = TextEditingController(text: '${widget.protein}');
  }

  @override
  void dispose() {
    _calories.dispose();
    _protein.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: const Color(0xFF211318),
    title: Text(widget.title),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: _field(_calories, 'Kalori (kkal)', numeric: true),
          ),
          _field(_protein, 'Protein (g)', numeric: true),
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
          final calories = int.tryParse(_calories.text);
          final protein = int.tryParse(_protein.text);
          if (calories != null &&
              protein != null &&
              calories > 0 &&
              protein > 0) {
            Navigator.pop(context, (calories, protein));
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
