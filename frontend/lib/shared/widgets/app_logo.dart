import 'package:flutter/material.dart';

/// Displays the NeuraSync application logo from bundled assets.
class AppLogo extends StatelessWidget {
  static const String assetPath = 'assets/images/logo.webp';

  final double size;

  const AppLogo({
    super.key,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
