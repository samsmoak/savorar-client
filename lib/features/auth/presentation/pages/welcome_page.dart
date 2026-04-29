import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_scaling.dart';
import '../widgets/google_sign_in_button.dart';

/// 01 · Welcome — first impression of Savorar.
///
/// Top half (≈ 380 base) is a dark food-collage hero with the SAVORAR
/// wordmark and the "POWERED BY SAVOR-AI" tag; bottom half is solid
/// `var(--bg)` with the "Eat what you crave" headline, the Google CTA,
/// and a ToS footer.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.bg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          top: false,
          bottom: false,
          child: Column(
            children: [
              SizedBox(
                height: scale.s(380),
                width: double.infinity,
                child: const _CollageHero(),
              ),
              Expanded(child: _WelcomeBottom(scale: scale)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CollageHero extends StatelessWidget {
  const _CollageHero();

  @override
  Widget build(BuildContext context) {
    final scale = Scaling.of(context);
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.4),
          radius: 1.0,
          colors: [Color(0xFF2A1208), Color(0xFF121212)],
          stops: [0.0, 0.7],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _Sticker(
            left: scale.s(20),
            top: scale.s(28),
            size: scale.s(64),
            emoji: '🍜',
          ),
          _Sticker(
            right: scale.s(60),
            top: scale.s(20),
            size: scale.s(72),
            emoji: '🍕',
          ),
          _Sticker(
            right: scale.s(16),
            top: scale.s(110),
            size: scale.s(70),
            emoji: '🍣',
          ),
          _Sticker(
            left: scale.s(16),
            bottom: scale.s(140),
            size: scale.s(64),
            emoji: '🥗',
          ),
          _Sticker(
            right: scale.s(28),
            bottom: scale.s(120),
            size: scale.s(72),
            emoji: '🌮',
          ),
          Positioned.fill(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: scale.s(56),
                    height: scale.s(56),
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
                    ),
                  ),
                  SizedBox(height: scale.s(12)),
                  Text(
                    'SAVORAR',
                    style: TextStyle(
                      fontSize: scale.fs(32),
                      fontWeight: FontWeight.w800,
                      letterSpacing: 6,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: scale.s(6)),
                  Text(
                    'POWERED BY SAVOR-AI',
                    style: TextStyle(
                      fontSize: scale.fs(11),
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sticker extends StatelessWidget {
  const _Sticker({
    this.left,
    this.right,
    this.top,
    this.bottom,
    required this.size,
    required this.emoji,
  });
  final double? left, right, top, bottom;
  final double size;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(emoji, style: TextStyle(fontSize: size * 0.55)),
      ),
    );
  }
}

class _WelcomeBottom extends StatelessWidget {
  const _WelcomeBottom({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        scale.s(22),
        scale.s(24),
        scale.s(22),
        bottomInset + scale.s(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Eat what you crave',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: scale.fs(22),
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          SizedBox(height: scale.s(8)),
          Text(
            'Describe a flavor or mood. Savor-AI finds the dish.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: scale.fs(13),
              height: 1.45,
              color: AppColors.text3,
            ),
          ),
          const Spacer(),
          const GoogleSignInButton(),
          SizedBox(height: scale.s(14)),
          _TosFooter(scale: scale),
        ],
      ),
    );
  }
}

class _TosFooter extends StatelessWidget {
  const _TosFooter({required this.scale});
  final Scaling scale;

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(
      fontSize: scale.fs(11),
      fontWeight: FontWeight.w500,
      color: AppColors.text3,
      height: 1.5,
    );
    final link = base.copyWith(
      color: AppColors.text2,
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'By continuing you agree to our '),
          TextSpan(text: 'Terms', style: link),
          const TextSpan(text: ' & '),
          TextSpan(text: 'Privacy', style: link),
          const TextSpan(text: '.'),
        ],
        style: base,
      ),
      textAlign: TextAlign.center,
    );
  }
}
