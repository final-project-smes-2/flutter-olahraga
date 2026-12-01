import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'liquid_glass.dart';

class RestTimerBanner extends StatefulWidget {
  const RestTimerBanner({super.key, required this.initialSeconds, this.onSkip});

  final int initialSeconds;
  final VoidCallback? onSkip;

  @override
  State<RestTimerBanner> createState() => _RestTimerBannerState();
}

class _RestTimerBannerState extends State<RestTimerBanner> {
  late int _remaining;
  late int _duration;
  Timer? _timer;
  bool _running = true;

  @override
  void initState() {
    super.initState();
    _remaining = widget.initialSeconds;
    _duration = widget.initialSeconds;
    _start();
  }

  void _start() {
    _timer?.cancel();
    _running = true;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remaining <= 1) {
        _timer?.cancel();
        setState(() {
          _remaining = 0;
          _running = false;
        });
      } else {
        setState(() => _remaining--);
      }
    });
  }

  void _select(int seconds) {
    setState(() {
      _duration = seconds;
      _remaining = seconds;
    });
    _start();
  }

  void _addTime() {
    setState(() {
      _remaining += 15;
      _duration += 15;
    });
    if (!_running) _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final time =
        '${(_remaining ~/ 60).toString().padLeft(2, '0')}:${(_remaining % 60).toString().padLeft(2, '0')}';
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0x35FF2A4B),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.hourglass_bottom_rounded,
                    color: maxRepRose,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Rest timer',
                      style: TextStyle(
                        color: maxRepText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    time,
                    style: const TextStyle(
                      color: maxRepText,
                      fontWeight: FontWeight.w800,
                      fontSize: 21,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _duration == 0 ? 0 : _remaining / _duration,
                  minHeight: 5,
                  backgroundColor: Colors.white.withValues(alpha: 0.12),
                  valueColor: const AlwaysStoppedAnimation(maxRepRed),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Jeda membantu pemulihan otot sebelum set berikutnya.',
                style: TextStyle(color: maxRepMuted, fontSize: 10),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final seconds in [60, 90, 120])
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: _TimerButton(
                        label: '${seconds}s',
                        selected: _duration == seconds,
                        onTap: () => _select(seconds),
                      ),
                    ),
                  const Spacer(),
                  _TimerButton(label: '+15s', onTap: _addTime),
                  const SizedBox(width: 6),
                  _TimerButton(
                    label: _running ? 'Pause' : 'Resume',
                    onTap: () {
                      if (_running) {
                        _timer?.cancel();
                        setState(() => _running = false);
                      } else {
                        _start();
                      }
                    },
                  ),
                  const SizedBox(width: 6),
                  _TimerButton(
                    label: 'Skip',
                    onTap: () {
                      _timer?.cancel();
                      widget.onSkip?.call();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerButton extends StatelessWidget {
  const _TimerButton({
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: selected ? maxRepRed : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: maxRepText,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
