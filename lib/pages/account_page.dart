import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/app_state.dart';
import '../data/media_images.dart';
import '../models/workout_model.dart';
import '../widgets/app_alert.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/network_media_image.dart';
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
                    NetworkMediaImage(
                      imageUrl: state.profile.avatarUrl.isNotEmpty
                          ? state.profile.avatarUrl
                          : MediaImages.profileAvatar,
                      width: 52,
                      height: 52,
                      isCircle: true,
                      fallbackIcon: Icons.person_rounded,
                      borderColor: maxRepRose.withValues(alpha: 0.65),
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
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ProfileMetric(
                        label: 'USIA',
                        value: '${state.profile.age} tahun',
                      ),
                    ),
                    Expanded(
                      child: _ProfileMetric(
                        label: 'AKTIVITAS HARIAN',
                        value: _format(state.profile.activityFactor),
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
              IconButton(
                tooltip: 'Tambah personal record',
                onPressed: () => _addRecord(context, state),
                icon: const Icon(Icons.add_circle_outline_rounded),
                color: maxRepRose,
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
                          onPressed: () {
                            state.updateRestSeconds(seconds);
                            AppAlert.show(
                              context,
                              'Timer istirahat diatur ke $seconds detik.',
                            );
                          },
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
  if (shouldLogout == true && context.mounted) {
    state.logout();
    AppAlert.show(context, 'Kamu berhasil keluar dari akun.');
  }
}

Future<void> _editProfile(BuildContext context, MaxRepState state) async {
  final result = await showDialog<UserProfile>(
    context: context,
    builder: (_) => _ProfileEditorDialog(profile: state.profile),
  );
  if (result != null && context.mounted) {
    state.updateProfile(result);
    AppAlert.show(context, 'Profil berhasil disimpan.');
  }
}

class _ProfileEditorDialog extends StatefulWidget {
  const _ProfileEditorDialog({required this.profile});

  final UserProfile profile;

  @override
  State<_ProfileEditorDialog> createState() => _ProfileEditorDialogState();
}

class _ProfileEditorDialogState extends State<_ProfileEditorDialog> {
  late final TextEditingController _name;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _age;
  late final TextEditingController _activityFactor;
  late final TextEditingController _avatarUrl;
  late String _goal;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.profile.name);
    _height = TextEditingController(text: _format(widget.profile.heightCm));
    _weight = TextEditingController(text: _format(widget.profile.weightKg));
    _age = TextEditingController(text: '${widget.profile.age}');
    _activityFactor = TextEditingController(
      text: _format(widget.profile.activityFactor),
    );
    _avatarUrl = TextEditingController(text: widget.profile.avatarUrl);
    _goal = widget.profile.goal;
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    _age.dispose();
    _activityFactor.dispose();
    _avatarUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF211318),
        title: const Text('Edit profil fisik'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _textField(_name, 'Nama'),
              const SizedBox(height: 9),
              _textField(_height, 'Tinggi badan (cm)', numeric: true),
              const SizedBox(height: 9),
              _textField(_weight, 'Berat badan (kg)', numeric: true),
              const SizedBox(height: 9),
              _textField(_age, 'Usia (tahun)', numeric: true),
              const SizedBox(height: 9),
              _textField(
                _activityFactor,
                'Faktor aktivitas harian (1–3)',
                numeric: true,
              ),
              const SizedBox(height: 9),
              DropdownButtonFormField<String>(
                initialValue: _goal,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Tujuan'),
                items: const [
                  DropdownMenuItem(value: 'Bulking', child: Text('Bulking')),
                  DropdownMenuItem(
                    value: 'Diet',
                    child: Text('Diet / Lean Cut'),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _goal = value ?? _goal),
              ),
              const SizedBox(height: 9),
              _textField(_avatarUrl, 'URL Foto Profil (opsional)'),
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
              final heightCm = double.tryParse(_height.text);
              final weightKg = double.tryParse(_weight.text);
              final ageYears = int.tryParse(_age.text);
              final activity = double.tryParse(_activityFactor.text);
              if (_name.text.trim().isEmpty ||
                  heightCm == null ||
                  weightKg == null ||
                  ageYears == null ||
                  activity == null ||
                  heightCm <= 0 ||
                  weightKg <= 0 ||
                  ageYears <= 0 ||
                  ageYears > 120 ||
                  activity < 1 ||
                  activity > 3) {
                AppAlert.show(
                  context,
                  'Periksa nama, ukuran fisik, usia, dan faktor aktivitas.',
                  isError: true,
                );
                return;
              }
              final avatar = _avatarUrl.text.trim();
              Navigator.pop(
                context,
                widget.profile.copyWith(
                  name: _name.text.trim(),
                  heightCm: heightCm,
                  weightKg: weightKg,
                  goal: _goal,
                  age: ageYears,
                  activityFactor: activity,
                  avatarUrl: avatar.isNotEmpty
                      ? avatar
                      : MediaImages.profileAvatar,
                ),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: maxRepRed),
            child: const Text('Simpan'),
          ),
        ],
      );
}

Future<void> _addRecord(BuildContext context, MaxRepState state) async {
  final result = await showDialog<PersonalRecord>(
    context: context,
    builder: (_) => const _PersonalRecordDialog(),
  );
  if (result != null && context.mounted) {
    state.updateRecord(result.exerciseName, result.weightKg);
    AppAlert.show(context, 'Personal record berhasil disimpan.');
  }
}

Future<void> _editRecord(
  BuildContext context,
  MaxRepState state,
  PersonalRecord record,
) async {
  final result = await showDialog<PersonalRecord>(
    context: context,
    builder: (_) => _PersonalRecordDialog(record: record),
  );
  if (result != null && context.mounted) {
    state.updateRecord(result.exerciseName, result.weightKg);
    AppAlert.show(context, 'Personal record berhasil diperbarui.');
  }
}

class _PersonalRecordDialog extends StatefulWidget {
  const _PersonalRecordDialog({this.record});

  final PersonalRecord? record;

  @override
  State<_PersonalRecordDialog> createState() => _PersonalRecordDialogState();
}

class _PersonalRecordDialogState extends State<_PersonalRecordDialog> {
  late final TextEditingController _name;
  late final TextEditingController _weight;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.record?.exerciseName ?? '');
    _weight = TextEditingController(
      text: widget.record == null ? '' : _format(widget.record!.weightKg),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: const Color(0xFF211318),
    title: Text(
      widget.record == null
          ? 'Tambah personal record'
          : 'Update ${widget.record!.exerciseName}',
    ),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.record == null) ...[
            _textField(_name, 'Nama gerakan'),
            const SizedBox(height: 9),
          ],
          _textField(_weight, 'Beban terbaik (kg)', numeric: true),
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
          final value = double.tryParse(_weight.text);
          final name = widget.record?.exerciseName ?? _name.text.trim();
          if (name.isEmpty || value == null || value <= 0) {
            AppAlert.show(
              context,
              widget.record == null
                  ? 'Isi nama gerakan dan beban PR yang valid.'
                  : 'Beban PR harus lebih besar dari 0.',
              isError: true,
            );
            return;
          }
          Navigator.pop(
            context,
            PersonalRecord(
              exerciseName: name,
              weightKg: value,
              achievedAt: DateTime.now(),
            ),
          );
        },
        style: FilledButton.styleFrom(backgroundColor: maxRepRed),
        child: Text(widget.record == null ? 'Simpan PR' : 'Update PR'),
      ),
    ],
  );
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
