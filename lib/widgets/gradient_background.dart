import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Atmospheric Blue + Grey background with soft radial gradient orbs and faint dot texture.
class GradientBackground extends StatelessWidget {
  const GradientBackground({
    super.key,
    required this.child,
    this.intense = false,
  });

  final Widget child;
  final bool intense;

  @override
  Widget build(BuildContext context) {
    final topAlpha = intense ? 0.19 : 0.11;
    final sideAlpha = intense ? 0.16 : 0.09;

    return Stack(
      children: [
        // Base light grey surface
        const Positioned.fill(
          child: ColoredBox(color: AppColors.background),
        ),
        // Top-right Sky Blue ambient orb
        Positioned(
          top: -120,
          right: -100,
          child: IgnorePointer(
            child: Container(
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.skyBlue.withValues(alpha: topAlpha),
                    AppColors.skyBlue.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Bottom-left Royal Blue ambient orb
        Positioned(
          bottom: -140,
          left: -120,
          child: IgnorePointer(
            child: Container(
              width: 420,
              height: 420,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.royalBlue.withValues(alpha: sideAlpha),
                    AppColors.royalBlue.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Subtle architectural dot grid on intense (Home / Results) screens
        if (intense)
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _DotGridPainter(),
              ),
            ),
          ),
        // Foreground content
        Positioned.fill(child: child),
      ],
    );
  }
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.royalBlue.withValues(alpha: 0.045)
      ..style = PaintingStyle.fill;

    const spacing = 34.0;
    for (double x = 16; x < size.width; x += spacing) {
      for (double y = 16; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.35, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) => false;
}
