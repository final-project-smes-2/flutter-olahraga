import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/app_state.dart';
import '../models/workout_model.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/yearly_progress_grid.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key, required this.state});
  final MaxRepState state;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: state,
    builder: (context, _) => SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 110),
        children: [
          const Text(
            'Akun',
            style: TextStyle(
              color: maxRepText,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Profil, target, dan pencapaianmu.',
            style: TextStyle(color: maxRepMuted, fontSize: 12),
          ),
          const SizedBox(height: 15),
          const FeatureInfoBanner(
            title: 'Profil fisik untuk rekomendasi',
            description:
                'Berat, tinggi, dan tujuan membantu MaxRep memperkirakan target kalori harian. Sesuaikan profil saat datamu berubah.',
            icon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 12),
          GlassCard(
            active: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: maxRepRed.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: maxRepRose,
                      ),
                    ),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.profile.name,
                            style: const TextStyle(
                              color: maxRepText,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${state.profile.goal} · MaxRep member',
                            style: const TextStyle(
                              color: maxRepMuted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _editProfile(context, state),
                      child: const Text(
                        'Edit Profil',
                        style: TextStyle(color: maxRepRose, fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 13),
                  child: Divider(height: 1, color: Color(0x33FFFFFF)),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _ProfileMetric(
                        label: 'TINGGI BADAN',
                        value: '${_format(state.profile.heightCm)} cm',
                      ),
                    ),
                    Expanded(
                      child: _ProfileMetric(
                        label: 'BERAT BADAN',
                        value: '${_format(state.profile.weightKg)} kg',
                      ),
                    ),
                    Expanded(
                      child: _ProfileMetric(
                        label: 'TUJUAN',
                        value: state.profile.goal,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 21),
          SizedBox(
            width: double.infinity,
            child: SubmitDailyProgressButton(state: state),
          ),
          const SizedBox(height: 21),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Personal Record',
                  style: TextStyle(
                    color: maxRepText,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${state.records.length} gerakan',
                style: const TextStyle(color: maxRepMuted, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 5),
          const FeatureInfoBanner(
            title: 'PR sebagai acuan progres',
            description:
                'Personal Record adalah beban terbaik yang pernah diangkat. Bandingkan dengan sesi berikutnya untuk memantau progressive overload secara bertahap.',
            icon: Icons.emoji_events_outlined,
          ),
          const SizedBox(height: 10),
          ...state.records.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _RecordCard(
                record: record,
                onTap: () => _editRecord(context, state, record),
              ),
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            'Rest timer default',
            style: TextStyle(
              color: maxRepText,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Pilih jeda otomatis setelah menyelesaikan set.',
                  style: TextStyle(color: maxRepMuted, fontSize: 11),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [60, 90, 120].map((seconds) {
                    final selected = state.defaultRestSeconds == seconds;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: OutlinedButton(
                          onPressed: () => state.updateRestSeconds(seconds),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: selected
                                ? Colors.white
                                : maxRepMuted,
                            backgroundColor: selected
                                ? maxRepRed
                                : Colors.white.withValues(alpha: 0.04),
                            side: BorderSide(
                              color: selected
                                  ? maxRepRed
                                  : Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Text(
                            '$seconds detik',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _confirmLogout(context, state),
              icon: const Icon(Icons.logout_rounded),
              label: const Text(
                'Keluar Akun (Logout)',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: maxRepRose,
                side: BorderSide(color: maxRepRose.withValues(alpha: 0.5)),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Center(
            child: Text(
              'MaxRep · Latihan dengan tujuan.',
              style: TextStyle(color: maxRepMuted, fontSize: 10),
            ),
          ),
        ],
      ),
    ),
  );
}

Future<void> _confirmLogout(BuildContext context, MaxRepState state) async {
  final shouldLogout = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        active: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Keluar dari MaxRep?',
              style: TextStyle(
                color: maxRepText,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Kamu akan kembali ke halaman login. Data demo lokal tetap tersedia selama aplikasi berjalan.',
              style: TextStyle(color: maxRepMuted, fontSize: 12, height: 1.4),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text(
                    'Batal',
                    style: TextStyle(color: maxRepMuted),
                  ),
                ),
                const SizedBox(width: 7),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: FilledButton.styleFrom(backgroundColor: maxRepRed),
                  child: const Text('Keluar'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  if (shouldLogout == true && context.mounted) state.logout();
}

Future<void> _editProfile(BuildContext context, MaxRepState state) async {
  final name = TextEditingController(text: state.profile.name);
  final height = TextEditingController(text: _format(state.profile.heightCm));
  final weight = TextEditingController(text: _format(state.profile.weightKg));
  var goal = state.profile.goal;
  final result = await showDialog<UserProfile>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        backgroundColor: const Color(0xFF211318),
        title: const Text('Edit profil fisik'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _textField(name, 'Nama'),
              const SizedBox(height: 9),
              _textField(height, 'Tinggi badan (cm)', numeric: true),
              const SizedBox(height: 9),
              _textField(weight, 'Berat badan (kg)', numeric: true),
              const SizedBox(height: 9),
              DropdownButtonFormField<String>(
                initialValue: goal,
                decoration: const InputDecoration(labelText: 'Tujuan'),
                items: const [
                  DropdownMenuItem(value: 'Bulking', child: Text('Bulking')),
                  DropdownMenuItem(
                    value: 'Diet',
                    child: Text('Diet / Lean Cut'),
                  ),
                ],
                onChanged: (value) =>
                    setDialogState(() => goal = value ?? goal),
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
              final heightCm = double.tryParse(height.text);
              final weightKg = double.tryParse(weight.text);
              if (name.text.trim().isEmpty ||
                  heightCm == null ||
                  weightKg == null ||
                  heightCm <= 0 ||
                  weightKg <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Isi nama dan ukuran fisik yang valid.'),
                  ),
                );
                return;
              }
              Navigator.pop(
                context,
                state.profile.copyWith(
                  name: name.text.trim(),
                  heightCm: heightCm,
                  weightKg: weightKg,
                  goal: goal,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: maxRepRed),
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
  name.dispose();
  height.dispose();
  weight.dispose();
  if (result != null) state.updateProfile(result);
}

Future<void> _editRecord(
  BuildContext context,
  MaxRepState state,
  PersonalRecord record,
) async {
  final weight = TextEditingController(text: _format(record.weightKg));
  final result = await showDialog<double>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF211318),
      title: Text('Update ${record.exerciseName}'),
      content: _textField(weight, 'Beban terbaik (kg)', numeric: true),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            final value = double.tryParse(weight.text);
            if (value != null && value > 0) {
              Navigator.pop(context, value);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Beban PR harus lebih besar dari 0.'),
                ),
              );
            }
          },
          style: FilledButton.styleFrom(backgroundColor: maxRepRed),
          child: const Text('Update PR'),
        ),
      ],
    ),
  );
  weight.dispose();
  if (result != null) state.updateRecord(record.exerciseName, result);
}

class _ProfileMetric extends StatelessWidget {
  const _ProfileMetric({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(
          color: maxRepMuted,
          fontSize: 8,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(
          color: maxRepText,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record, required this.onTap});
  final PersonalRecord record;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GlassCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    child: Row(
      children: [
        const Icon(Icons.emoji_events_rounded, color: maxRepAmber, size: 18),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                record.exerciseName,
                style: const TextStyle(
                  color: maxRepText,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (record.achievedAt != null)
                Text(
                  'Terakhir diperbarui ${DateFormat('d MMM yyyy').format(record.achievedAt!)}',
                  style: const TextStyle(color: maxRepMuted, fontSize: 9),
                ),
            ],
          ),
        ),
        Text(
          '${_format(record.weightKg)} ${record.unit}',
          style: const TextStyle(
            color: maxRepRose,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(width: 5),
        const Icon(Icons.edit_outlined, size: 14, color: maxRepMuted),
      ],
    ),
  );
}

Widget _textField(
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

String _format(double value) => value == value.roundToDouble()
    ? value.toInt().toString()
    : value.toStringAsFixed(1);
