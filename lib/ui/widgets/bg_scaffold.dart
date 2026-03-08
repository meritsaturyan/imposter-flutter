import 'package:flutter/material.dart';

/// Full-screen background image with dark overlay.
/// Use menu image for menu, blur image for other screens (or same if no blur asset).
class BgScaffold extends StatelessWidget {
  final String? backgroundImagePath;
  final Widget child;

  const BgScaffold({
    super.key,
    this.backgroundImagePath,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = child;
    if (backgroundImagePath != null) {
      content = Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            backgroundImagePath!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(color: Colors.grey[900]),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withValues(alpha: 0.55)),
          ),
          Positioned.fill(child: child),
        ],
      );
    } else {
      content = Container(
        color: Colors.grey[900],
        child: child,
      );
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(child: content),
    );
  }
}
