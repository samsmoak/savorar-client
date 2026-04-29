import 'package:flutter/widgets.dart';

/// Responsive scaling system (Implementation Handoff §0).
///
/// Every layout token in the spec is given in **base pixels at the
/// Compact-M bucket** (360×780). At runtime we detect the device's
/// short-side, pick a bucket, and multiply every size by the bucket's
/// scale factor. Text additionally honours OS text-scale.
///
/// Usage:
///
/// ```dart
/// final scale = Scaling.of(context);
/// SizedBox(height: scale.s(220));
/// Text('Hello', style: TextStyle(fontSize: scale.fs(22)));
/// ```
///
/// Hairlines (1px) and SVG strokes do **not** scale — keep them at the
/// device pixel.
enum SavorarBucket {
  compactS(0.92),
  compactM(1.00),
  compactL(1.04),
  standard(1.08),
  standardPlus(1.12),
  tabletS(1.20),
  tabletM(1.20),
  tabletL(1.20);

  const SavorarBucket(this.scale);
  final double scale;

  /// Pick the bucket from a logical short-side dimension (dp/pt).
  static SavorarBucket forShortSide(double shortSide) {
    if (shortSide < 360) return SavorarBucket.compactS;
    if (shortSide < 375) return SavorarBucket.compactM;
    if (shortSide < 390) return SavorarBucket.compactL;
    if (shortSide < 414) return SavorarBucket.standard;
    if (shortSide < 600) return SavorarBucket.standardPlus;
    if (shortSide < 768) return SavorarBucket.tabletS;
    if (shortSide < 1024) return SavorarBucket.tabletM;
    return SavorarBucket.tabletL;
  }

  bool get isTablet => index >= SavorarBucket.tabletS.index;
}

/// Resolved scaling helper for the current frame.
class Scaling {
  const Scaling({
    required this.bucket,
    required this.viewportWidth,
    required this.userTextScale,
  });

  final SavorarBucket bucket;
  final double viewportWidth;
  final double userTextScale;

  /// Sized scaling for icons, paddings, gaps, hitboxes, image heights,
  /// button heights. Clamped to [n × 0.92, n × 1.20].
  double s(double n) {
    final raw = n * bucket.scale;
    final lo = n * 0.92;
    final hi = n * 1.20;
    if (raw < lo) return lo;
    if (raw > hi) return hi;
    return raw;
  }

  /// Font scaling — applies bucket scale × user text scale, floored at
  /// [n × 0.85] and capped at [n × 1.30].
  double fs(double n) {
    final raw = n * bucket.scale * userTextScale;
    final lo = n * 0.85;
    final hi = n * 1.30;
    if (raw < lo) return lo;
    if (raw > hi) return hi;
    return raw;
  }

  /// % of viewport width — for full-bleed images and hero sections.
  double r(double pct) => viewportWidth * (pct / 100.0);

  static Scaling of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<_ScalingInherited>();
    if (inherited != null) return inherited.scaling;
    // Fallback if a widget is rendered outside ScalingProvider.
    final mq = MediaQuery.of(context);
    return Scaling(
      bucket: SavorarBucket.forShortSide(mq.size.shortestSide),
      viewportWidth: mq.size.width,
      userTextScale: mq.textScaler.scale(1.0),
    );
  }
}

/// Wraps [child] and provides a [Scaling] helper resolved from the
/// current MediaQuery. Place this once near the root of the app, after
/// MaterialApp, so every widget can call [Scaling.of].
class ScalingProvider extends StatelessWidget {
  const ScalingProvider({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final scaling = Scaling(
      bucket: SavorarBucket.forShortSide(mq.size.shortestSide),
      viewportWidth: mq.size.width,
      userTextScale: mq.textScaler.scale(1.0),
    );
    return _ScalingInherited(scaling: scaling, child: child);
  }
}

class _ScalingInherited extends InheritedWidget {
  const _ScalingInherited({required this.scaling, required super.child});
  final Scaling scaling;

  @override
  bool updateShouldNotify(_ScalingInherited old) =>
      old.scaling.bucket != scaling.bucket ||
      old.scaling.viewportWidth != scaling.viewportWidth ||
      old.scaling.userTextScale != scaling.userTextScale;
}
