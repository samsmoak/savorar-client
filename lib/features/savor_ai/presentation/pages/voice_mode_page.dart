import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injector.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/voice_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_scaling.dart';
import '../../../../core/widgets/back_arrow.dart';

/// A4 · Savor-AI Voice Mode (Implementation §3.4).
///
/// Full-screen radial-gradient page with a pulsing AI orb, live
/// transcript, and a 30-bar waveform driven by mic amplitude. On stop
/// the transcript is returned to the previous chat (or routed into a
/// fresh chat session) via the router pop result.
class VoiceModePage extends StatefulWidget {
  const VoiceModePage({super.key});

  @override
  State<VoiceModePage> createState() => _VoiceModePageState();
}

class _VoiceModePageState extends State<VoiceModePage>
    with TickerProviderStateMixin {
  late final VoiceService _voice;
  late final AnimationController _pulse;
  late final AnimationController _wave;

  StreamSubscription<String>? _subTranscript;
  StreamSubscription<double>? _subAmp;
  StreamSubscription<String>? _subDone;

  String _transcript = '';
  double _amplitude = 0;
  bool _listening = false;

  @override
  void initState() {
    super.initState();
    _voice = getIt<VoiceService>();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _wave = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _subTranscript = _voice.transcripts.listen((t) {
      if (!mounted) return;
      setState(() => _transcript = t);
    });
    _subAmp = _voice.amplitudes.listen((a) {
      if (!mounted) return;
      setState(() => _amplitude = a);
    });
    _subDone = _voice.done.listen((finalText) {
      if (!mounted) return;
      _onFinish(finalText.isEmpty ? _transcript : finalText);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _subTranscript?.cancel();
    _subAmp?.cancel();
    _subDone?.cancel();
    _pulse.dispose();
    _wave.dispose();
    if (_listening) _voice.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final ok = await _voice.initialize();
    if (!ok) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Microphone permission denied. Type your craving instead.'),
        ),
      );
      _onFinish('');
      return;
    }
    setState(() => _listening = true);
    await _voice.start();
  }

  Future<void> _stop() async {
    if (!_listening) {
      _onFinish(_transcript);
      return;
    }
    setState(() => _listening = false);
    await _voice.stop();
  }

  void _onFinish(String text) {
    if (!mounted) return;
    final t = text.trim();
    if (t.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    // Send to chat as a fresh user turn. The chat page reads the
    // optional `q` extra and dispatches it on first build.
    context.go('${AppRoutes.savorAiChat}?q=${Uri.encodeQueryComponent(t)}');
  }

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    final topInset = MediaQuery.of(context).padding.top;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.5),
            radius: 1.0,
            colors: [Color(0xFF2A1208), AppColors.bg],
            stops: [0.0, 0.7],
          ),
        ),
        child: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              SizedBox(height: topInset + scale.s(8)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: scale.s(16)),
                child: Row(
                  children: [
                    BackArrow(onTap: _stop),
                  ],
                ),
              ),
              const Spacer(),
              _PulsingOrb(controller: _pulse, scale: scale),
              SizedBox(height: scale.s(28)),
              Text(
                _listening ? 'LISTENING…' : 'TAP TO SPEAK',
                style: TextStyle(
                  fontSize: scale.fs(13),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: scale.s(14)),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: scale.s(320)),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: scale.s(20)),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Text(
                      _transcript.isEmpty
                          ? 'Describe a flavor or mood…'
                          : _transcript,
                      key: ValueKey(_transcript),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: scale.fs(22),
                        fontWeight: FontWeight.w700,
                        color: _transcript.isEmpty
                            ? AppColors.text3
                            : AppColors.text,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: scale.s(28)),
              SizedBox(
                height: scale.s(60),
                child: AnimatedBuilder(
                  animation: _wave,
                  builder: (_, __) => CustomPaint(
                    painter: _WaveformPainter(
                      progress: _wave.value,
                      amplitude: _amplitude,
                    ),
                    size: Size(scale.s(280), scale.s(60)),
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Tap stop when you’re done.',
                style: TextStyle(
                  fontSize: scale.fs(11),
                  color: AppColors.text3,
                ),
              ),
              SizedBox(height: scale.s(14)),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  scale.s(24),
                  0,
                  scale.s(24),
                  bottomInset + scale.s(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _SmallControl(
                      icon: Icons.keyboard_alt_outlined,
                      label: 'Type',
                      onTap: () {
                        _voice.cancel();
                        context.go(AppRoutes.savorAiChat);
                      },
                    ),
                    _StopButton(onTap: _stop, scale: scale),
                    _SmallControl(
                      icon: Icons.language,
                      label: 'EN',
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingOrb extends StatelessWidget {
  const _PulsingOrb({required this.controller, required this.scale});
  final AnimationController controller;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final s = 1.0 + 0.08 * controller.value;
        return SizedBox(
          width: scale.s(220),
          height: scale.s(220),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: scale.s(200),
                height: scale.s(200),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [
                      Color(0x66F06B62),
                      Color(0x00F06B62),
                    ],
                  ),
                ),
              ),
              Transform.scale(
                scale: s,
                child: Container(
                  width: scale.s(140),
                  height: scale.s(140),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: Alignment(-0.4, -0.4),
                      radius: 0.9,
                      colors: [
                        Color(0xFFF8A08A),
                        Color(0xFFF06B62),
                        Color(0xFFC63E35),
                      ],
                      stops: [0.0, 0.4, 1.0],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x99F06B62),
                        blurRadius: 80,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({required this.progress, required this.amplitude});
  final double progress; // 0..1 looping
  final double amplitude; // 0..1

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3;
    const bars = 30;
    final spacing = size.width / bars;
    for (var i = 0; i < bars; i++) {
      final t = (i / bars) + progress;
      final wave = math.sin(t * math.pi * 2) * 0.5 + 0.5;
      final h = size.height * (0.18 + wave * 0.6 * (0.4 + amplitude));
      final x = i * spacing + spacing / 2;
      final cy = size.height / 2;
      canvas.drawLine(
        Offset(x, cy - h / 2),
        Offset(x, cy + h / 2),
        paint..color = AppColors.primary.withValues(alpha: 0.4 + wave * 0.6),
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) =>
      old.progress != progress || old.amplitude != amplitude;
}

class _SmallControl extends StatelessWidget {
  const _SmallControl({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: scale.s(40),
            height: scale.s(40),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surface,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: scale.s(20), color: AppColors.text2),
          ),
          SizedBox(height: scale.s(6)),
          Text(
            label,
            style: TextStyle(
              fontSize: scale.fs(11),
              color: AppColors.text3,
            ),
          ),
        ],
      ),
    );
  }
}

class _StopButton extends StatelessWidget {
  const _StopButton({required this.onTap, required this.scale});
  final VoidCallback onTap;
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Stop voice mode',
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: scale.s(80),
          height: scale.s(80),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primary2,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary2.withValues(alpha: 0.5),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Container(
            width: scale.s(28),
            height: scale.s(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}
