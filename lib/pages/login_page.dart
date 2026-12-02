import 'package:flutter/material.dart';

import '../data/app_state.dart';
<<<<<<< HEAD
import '../widgets/app_alert.dart';
=======
import '../data/media_images.dart';
>>>>>>> 8da6641a0212c3ebd5f9083d9abbdbe788716187
import '../widgets/liquid_glass.dart';
import '../widgets/network_media_image.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.state});

  final MaxRepState state;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _passwordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submitLogin({String? email, String? password}) async {
    if (_isLoading) return;
    if (email == null && !(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    final success = widget.state.login(
      email: email ?? _emailController.text,
      password: password ?? _passwordController.text,
    );
    if (!success && mounted) {
      setState(() => _isLoading = false);
      AppAlert.show(
        context,
        'Email atau password tidak valid. Coba akun demo.',
        isError: true,
      );
    }
  }

  Future<void> _openRegistration() async {
    final registration = await showModalBottomSheet<_Registration>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _RegistrationForm(),
    );
    if (registration == null || !mounted) return;

    final success = widget.state.registerDummyUser(
      name: registration.name,
      email: registration.email,
      password: registration.password,
      heightCm: registration.heightCm,
      weightKg: registration.weightKg,
      goal: registration.goal,
      age: registration.age,
      activityFactor: registration.activityFactor,
    );
    if (success && mounted) {
      AppAlert.show(context, 'Akun berhasil dibuat. Selamat datang!');
    } else if (mounted) {
      AppAlert.show(
        context,
        'Email sudah terdaftar atau data yang dimasukkan tidak valid.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: LiquidScaffold(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
              children: [
                Text(
                  'MaxRep',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: maxRepRed,
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.5,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Catat Beban, Atur Diet & Bulking,\nCapai Performa Terbaikmu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: maxRepMuted,
                    fontSize: 12,
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                NetworkMediaImage(
                  imageUrl: MediaImages.workoutGymHero,
                  width: double.infinity,
                  height: 76,
                  borderRadius: 16,
                  fallbackIcon: Icons.fitness_center_rounded,
                  overlayGradient: true,
                  borderColor: maxRepRose.withValues(alpha: 0.35),
                  overlayChild: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: GlassBadge(
                        label: 'Train & Fuel',
                        icon: Icons.bolt_rounded,
                        color: maxRepRose,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const FeatureInfoBanner(
                  title: 'Demo Mode · Data Dummy',
                  description:
                      'Login dan pendaftaran berjalan lokal tanpa server. Data latihan, profil, dan target nutrisi tersimpan di memori selama aplikasi berjalan.',
                  icon: Icons.shield_outlined,
                ),
                const SizedBox(height: 10),
                GlassCard(
                  active: true,
                  padding: const EdgeInsets.all(15),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Masuk ke akunmu',
                          style: TextStyle(
                            color: maxRepText,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 5),
                        const Text(
                          'Gunakan akun demo atau email milikmu.',
                          style: TextStyle(color: maxRepMuted, fontSize: 11),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          style: const TextStyle(color: maxRepText),
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email_outlined),
                            isDense: true,
                          ),
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: 9),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: !_passwordVisible,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.password],
                          style: const TextStyle(color: maxRepText),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            isDense: true,
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
                              tooltip: _passwordVisible
                                  ? 'Sembunyikan password'
                                  : 'Tampilkan password',
                              onPressed: () => setState(
                                () => _passwordVisible = !_passwordVisible,
                              ),
                              icon: Icon(
                                _passwordVisible
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                              ),
                            ),
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? 'Password wajib diisi.'
                              : null,
                          onFieldSubmitted: (_) => _submitLogin(),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 44,
                          child: FilledButton(
                            onPressed: _isLoading ? null : _submitLogin,
                            style: FilledButton.styleFrom(
                              backgroundColor: maxRepRed,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: maxRepRed.withValues(
                                alpha: 0.55,
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(
                                    'Masuk ke MaxRep',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        OutlinedButton.icon(
                          onPressed: _isLoading
                              ? null
                              : () => _submitLogin(
                                  email: MaxRepState.demoEmail,
                                  password: MaxRepState.demoPassword,
                                ),
                          icon: const Icon(Icons.flash_on_rounded, size: 18),
                          label: const Text('Masuk sebagai Tamu (1-Klik)'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: maxRepRose,
                            side: BorderSide(
                              color: maxRepRose.withValues(alpha: 0.45),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            _emailController.text = MaxRepState.demoEmail;
                            _passwordController.text = MaxRepState.demoPassword;
                            setState(() {});
                          },
                          child: const Text(
                            'Isi Akun Demo',
                            style: TextStyle(color: maxRepMuted, fontSize: 11),
                          ),
                        ),
                        const Divider(color: Color(0x33FFFFFF), height: 20),
                        TextButton(
                          onPressed: _isLoading ? null : _openRegistration,
                          child: const Text(
                            'Daftar Akun Baru',
                            style: TextStyle(
                              color: maxRepRose,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Akun demo: ${MaxRepState.demoEmail}  ·  Password: ${MaxRepState.demoPassword}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: maxRepMuted, fontSize: 9),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

String? _validateEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Email wajib diisi.';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Masukkan alamat email yang valid.';
  }
  return null;
}

class _Registration {
  const _Registration({
    required this.name,
    required this.email,
    required this.password,
    required this.heightCm,
    required this.weightKg,
    required this.goal,
    required this.age,
    required this.activityFactor,
  });

  final String name;
  final String email;
  final String password;
  final double heightCm;
  final double weightKg;
  final String goal;
  final int age;
  final double activityFactor;
}

class _RegistrationForm extends StatefulWidget {
  const _RegistrationForm();

  @override
  State<_RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<_RegistrationForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _ageController = TextEditingController(text: '28');
  final _activityController = TextEditingController(text: '1.5');
  String _goal = 'Bulking';
  bool _passwordVisible = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _ageController.dispose();
    _activityController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _Registration(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        heightCm: double.parse(_heightController.text),
        weightKg: double.parse(_weightController.text),
        goal: _goal,
        age: int.parse(_ageController.text),
        activityFactor: double.parse(_activityController.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: GlassCard(
        active: true,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'Daftar Akun Baru',
                  style: TextStyle(
                    color: maxRepText,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Buat profil demo untuk memulai MaxRep.',
                  style: TextStyle(color: maxRepMuted, fontSize: 11),
                ),
                const SizedBox(height: 14),
                _registrationField(
                  _nameController,
                  'Nama lengkap',
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 9),
                _registrationField(
                  _emailController,
                  'Email',
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 9),
                _registrationField(
                  _passwordController,
                  'Password',
                  obscureText: !_passwordVisible,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Password wajib diisi.'
                      : null,
                  suffixIcon: IconButton(
                    onPressed: () =>
                        setState(() => _passwordVisible = !_passwordVisible),
                    icon: Icon(
                      _passwordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: _registrationField(
                        _heightController,
                        'Tinggi (cm)',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _validatePositiveNumber,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _registrationField(
                        _weightController,
                        'Berat (kg)',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _validatePositiveNumber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    Expanded(
                      child: _registrationField(
                        _ageController,
                        'Usia (tahun)',
                        keyboardType: TextInputType.number,
                        validator: _validateAge,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: _registrationField(
                        _activityController,
                        'Aktivitas (1–3)',
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _validateActivityFactor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                DropdownButtonFormField<String>(
                  initialValue: _goal,
                  decoration: const InputDecoration(labelText: 'Tujuan awal'),
                  items: const [
                    DropdownMenuItem(value: 'Bulking', child: Text('Bulking')),
                    DropdownMenuItem(value: 'Diet', child: Text('Diet')),
                  ],
                  onChanged: (value) => setState(() => _goal = value ?? _goal),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: maxRepRed,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  child: const Text(
                    'Daftar & Mulai',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _registrationField(
  TextEditingController controller,
  String label, {
  TextInputType keyboardType = TextInputType.text,
  bool obscureText = false,
  Widget? suffixIcon,
  String? Function(String?)? validator,
}) => TextFormField(
  controller: controller,
  keyboardType: keyboardType,
  obscureText: obscureText,
  validator: validator,
  style: const TextStyle(color: maxRepText, fontSize: 12),
  decoration: InputDecoration(
    labelText: label,
    suffixIcon: suffixIcon,
    isDense: true,
  ),
);

String? _validatePositiveNumber(String? value) {
  final number = double.tryParse(value?.trim() ?? '');
  if (number == null || number <= 0) return 'Masukkan angka valid.';
  return null;
}

String? _validateAge(String? value) {
  final age = int.tryParse(value?.trim() ?? '');
  if (age == null || age <= 0 || age > 120) {
    return 'Usia harus 1–120 tahun.';
  }
  return null;
}

String? _validateActivityFactor(String? value) {
  final factor = double.tryParse(value?.trim() ?? '');
  if (factor == null || factor < 1 || factor > 3) {
    return 'Masukkan nilai 1–3.';
  }
  return null;
}
