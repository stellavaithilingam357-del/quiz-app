import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Layered gradient emblem representing the Quiz App brand.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.size = 76,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: AppColors.royalBlue.withValues(alpha: 0.30),
                  blurRadius: size * 0.35,
                  offset: Offset(0, size * 0.14),
                ),
                BoxShadow(
                  color: AppColors.skyBlue.withValues(alpha: 0.18),
                  blurRadius: size * 0.18,
                  offset: Offset(0, size * 0.05),
                ),
              ]
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle inner highlight border for depth
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(radius),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.24),
                  width: 1.5,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.22),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.08),
                  ],
                ),
              ),
            ),
          ),
          // Core mark
          Icon(
            Icons.psychology_rounded,
            size: size * 0.52,
            color: Colors.white,
          ),
          // Accent spark dot
          Positioned(
            top: size * 0.18,
            right: size * 0.18,
            child: Container(
              width: size * 0.13,
              height: size * 0.13,
              decoration: BoxDecoration(
                color: const Color(0xFF7DD3FC),
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.85),
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
