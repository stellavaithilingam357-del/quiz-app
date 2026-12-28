import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Lightweight custom confetti burst animation with zero external dependencies.
class ConfettiOverlay extends StatefulWidget {
  const ConfettiOverlay({
    super.key,
    required this.play,
    this.duration = const Duration(milliseconds: 3400),
    this.particleCount = 72,
  });

  final bool play;
  final Duration duration;
  final int particleCount;

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_ConfettiParticle> _particles;

  static const _palette = [
    Color(0xFF2563EB), // Royal Blue
    Color(0xFF0EA5E9), // Sky Blue
    Color(0xFF38BDF8), // Light Sky
    Color(0xFF16A34A), // Green
    Color(0xFF22C55E), // Emerald
    Color(0xFFF59E0B), // Warm Amber
    Color(0xFF6366F1), // Soft Indigo
    Color(0xFF1D4ED8), // Deep Blue
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _particles = _generateParticles(widget.particleCount);
    if (widget.play) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play && !oldWidget.play) {
      _controller.forward(from: 0);
    }
  }

  List<_ConfettiParticle> _generateParticles(int count) {
    final random = math.Random(42);
    return List.generate(count, (index) {
      final fromLeft = index.isEven;
      return _ConfettiParticle(
        originX: fromLeft
            ? 0.08 + random.nextDouble() * 0.25
            : 0.67 + random.nextDouble() * 0.25,
        originY: -0.04 - random.nextDouble() * 0.28,
        vx: (random.nextDouble() - 0.5) * 0.36 + (fromLeft ? 0.14 : -0.14),
        vy: 0.42 + random.nextDouble() * 0.55,
        gravity: 0.24 + random.nextDouble() * 0.22,
        swayFreq: 2.5 + random.nextDouble() * 4.0,
        swayAmp: 0.015 + random.nextDouble() * 0.03,
        rotation: random.nextDouble() * math.pi * 2,
        rotationSpeed: (random.nextDouble() - 0.5) * 10,
        width: 7 + random.nextDouble() * 6,
        height: 4 + random.nextDouble() * 6,
        shape: index % 3,
        color: _palette[index % _palette.length],
        delay: random.nextDouble() * 0.16,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.play) return const SizedBox.shrink();

    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            if (_controller.value >= 1.0) return const SizedBox.shrink();
            return CustomPaint(
              painter: _ConfettiPainter(
                progress: _controller.value,
                particles: _particles,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  const _ConfettiParticle({
    required this.originX,
    required this.originY,
    required this.vx,
    required this.vy,
    required this.gravity,
    required this.swayFreq,
    required this.swayAmp,
    required this.rotation,
    required this.rotationSpeed,
    required this.width,
    required this.height,
    required this.shape,
    required this.color,
    required this.delay,
  });

  final double originX;
  final double originY;
  final double vx;
  final double vy;
  final double gravity;
  final double swayFreq;
  final double swayAmp;
  final double rotation;
  final double rotationSpeed;
  final double width;
  final double height;
  final int shape; // 0 = ribbon rect, 1 = circle, 2 = diamond
  final Color color;
  final double delay;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({
    required this.progress,
    required this.particles,
  });

  final double progress;
  final List<_ConfettiParticle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final rawT = ((progress - p.delay) / (1.0 - p.delay)).clamp(0.0, 1.0);
      if (rawT <= 0) continue;

      final xNorm = p.originX +
          p.vx * rawT +
          math.sin(rawT * p.swayFreq * math.pi) * p.swayAmp;
      final yNorm = p.originY + p.vy * rawT + p.gravity * rawT * rawT;

      final alpha = rawT < 0.72 ? 1.0 : (1.0 - (rawT - 0.72) / 0.28).clamp(0.0, 1.0);
      if (alpha <= 0) continue;

      final paint = Paint()
        ..color = p.color.withValues(alpha: alpha * 0.92)
        ..style = PaintingStyle.fill;

      canvas.save();
      canvas.translate(xNorm * size.width, yNorm * size.height);
      canvas.rotate(p.rotation + p.rotationSpeed * rawT);

      // Flutter flip effect
      final flip = math.cos(rawT * p.swayFreq * math.pi * 1.3);
      canvas.scale(1.0, flip.abs().clamp(0.25, 1.0));

      switch (p.shape) {
        case 0:
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset.zero,
                width: p.width,
                height: p.height,
              ),
              const Radius.circular(1.8),
            ),
            paint,
          );
          break;
        case 1:
          canvas.drawCircle(Offset.zero, p.height * 0.55, paint);
          break;
        default:
          final path = Path()
            ..moveTo(0, -p.height * 0.75)
            ..lineTo(p.width * 0.55, 0)
            ..lineTo(0, p.height * 0.75)
            ..lineTo(-p.width * 0.55, 0)
            ..close();
          canvas.drawPath(path, paint);
          break;
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
