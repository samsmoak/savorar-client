import 'package:flutter/material.dart';

/// Animation tokens per Implementation §7.
class AppMotion {
  const AppMotion._();

  // Spec standard ease & durations.
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationBase = Duration(milliseconds: 220);
  static const Duration durationLong = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 400);

  /// `cubic-bezier(0.4, 0, 0.2, 1)` — used for navigation transitions,
  /// sheet up/down, chip toggles, button presses.
  static const Curve curveStandard = Cubic(0.4, 0.0, 0.2, 1.0);

  /// Emphasised easing for hero motion.
  static const Curve curveEmphasised = Cubic(0.2, 0.0, 0.0, 1.0);

  /// AI orb pulse (Implementation §7).
  static const Duration aiPulse = Duration(seconds: 2);

  /// Three-dot typing indicator stagger (Implementation §7).
  static const Duration aiBounce = Duration(milliseconds: 1200);
  static const Duration aiBounceStagger = Duration(milliseconds: 160);

  /// Cart mini-bar slide-up entrance.
  static const Duration cartEnter = Duration(milliseconds: 200);

  /// Heart-save tap animation.
  static const Duration heartSave = Duration(milliseconds: 280);
}
