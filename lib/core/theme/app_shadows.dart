import 'package:flutter/material.dart';

/// Section E.5
class AppShadows {
  const AppShadows._();

  static const List<BoxShadow> level0 = <BoxShadow>[];

  static const List<BoxShadow> level1 = [
    BoxShadow(
      color: Color(0x3D000000), // 0.24 alpha
      offset: Offset(0, 4),
      blurRadius: 12,
    ),
  ];

  static const List<BoxShadow> level2 = [
    BoxShadow(
      color: Color(0x52000000), // 0.32 alpha
      offset: Offset(0, 8),
      blurRadius: 20,
    ),
  ];

  static const List<BoxShadow> level3 = [
    BoxShadow(
      color: Color(0x66000000), // 0.40 alpha
      offset: Offset(0, 16),
      blurRadius: 32,
    ),
  ];

  static const List<BoxShadow> glowRed = [
    BoxShadow(
      color: Color(0x73E8192C), // 0.45 alpha of redVibrant
      offset: Offset(0, 0),
      blurRadius: 24,
    ),
  ];
}
