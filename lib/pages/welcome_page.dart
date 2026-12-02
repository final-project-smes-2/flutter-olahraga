import 'package:flutter/material.dart';

import '../widgets/liquid_glass.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: LiquidScaffold(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.fitness_center_rounded,
                      color: maxRepRed,
                      size: 25,
                    ),
                    const SizedBox(width: 9),
                    const Text(
                      'MaxRep',
                      style: TextStyle(
                        color: maxRepText,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: onContinue,
                      child: const Text('Masuk'),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Container(
                  height: 245,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF40101B), Color(0xFF180B10)],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 176,
                        height: 176,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: maxRepRed.withValues(alpha: 0.12),
                          boxShadow: [
                            BoxShadow(
                              color: maxRepRed.withValues(alpha: 0.18),
                              blurRadius: 60,
                              spreadRadius: 10,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.fitness_center_rounded,
                        size: 102,
                        color: maxRepText,
                      ),
                      const Positioned(
                        left: 18,
                        top: 18,
                        child: _HeroBadge(
                          icon: Icons.local_fire_department_rounded,
                          label: 'KONSISTEN',
                        ),
                      ),
                      const Positioned(
                        right: 18,
                        bottom: 18,
                        child: _HeroBadge(
                          icon: Icons.trending_up_rounded,
                          label: 'PROGRES NYATA',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  'Bangun versi\nterkuat dirimu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: maxRepText,
                    fontSize: 37,
                    height: 1.08,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.5,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Satu tempat untuk merencanakan latihan, mengatur nutrisi, dan melihat setiap progresmu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: maxRepMuted,
                    fontSize: 14,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 23),
                const Row(
                  children: [
                    Expanded(
                      child: _FeatureCard(
                        icon: Icons.fitness_center_rounded,
                        title: 'Latihan',
                        subtitle: 'Program terarah',
                      ),
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: _FeatureCard(
                        icon: Icons.restaurant_rounded,
                        title: 'Nutrisi',
                        subtitle: 'Pantau asupan',
                      ),
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: _FeatureCard(
                        icon: Icons.insights_rounded,
                        title: 'Progres',
                        subtitle: 'Lihat hasilmu',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                SizedBox(
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: onContinue,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text(
                      'Mulai Sekarang',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: maxRepRed,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Gratis untuk memulai · Tidak perlu alat khusus',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: maxRepMuted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0xAA13090D),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: maxRepRose),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: maxRepText,
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.4,
          ),
        ),
      ],
    ),
  );
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => GlassCard(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
    child: Column(
      children: [
        Icon(icon, color: maxRepRose, size: 21),
        const SizedBox(height: 7),
        Text(
          title,
          style: const TextStyle(
            color: maxRepText,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: maxRepMuted, fontSize: 9),
        ),
      ],
    ),
  );
}
