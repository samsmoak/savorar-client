import 'package:flutter/material.dart';

/// Stylized avatar shown in headers / profile when no photo is set.
class SavorarAvatar extends StatelessWidget {
  const SavorarAvatar({super.key, this.size = 36, this.imageUrl});
  final double size;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipOval(
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(),
        ),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B7A8F), Color(0xFF8B6F5A), Color(0xFFD4A684)],
          stops: [0.0, 0.6, 1.0],
        ),
      ),
      alignment: Alignment.bottomCenter,
      child: Container(
        width: size * 0.6,
        height: size * 0.6,
        margin: EdgeInsets.only(bottom: -size * 0.08),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFF3D2818),
        ),
      ),
    );
  }
}
