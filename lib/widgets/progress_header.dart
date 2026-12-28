import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Displays question counter (e.g. 1/10), animated progress bar, and live score pill.
class QuizProgressHeader extends StatelessWidget {
  const QuizProgressHeader({
    super.key,
    required this.currentNumber,
    required this.totalQuestions,
    required this.answeredCount,
    required this.score,
    required this.onClose,
  });

  final int currentNumber;
  final int totalQuestions;
  final int answeredCount;
  final int score;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final progress = totalQuestions == 0 ? 0.0 : answeredCount / totalQuestions;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _HeaderIconButton(
              icon: Icons.close_rounded,
              tooltip: 'Exit quiz',
              onTap: onClose,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Question $currentNumber',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '$currentNumber/$totalQuestions',
                        style: const TextStyle(
                          color: AppColors.royalBlue,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _AnimatedGradientProgressBar(value: progress),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _LiveScorePill(score: score),
          ],
        ),
      ],
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.soft(opacity: 0.03),
            ),
            child: Icon(icon, size: 20, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

class _AnimatedGradientProgressBar extends StatelessWidget {
  const _AnimatedGradientProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return Container(
          height: 9,
          width: width,
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) {
              final fillWidth =
                  (width * animatedValue).clamp(0.0, width);
              return Container(
                width: fillWidth,
                height: 9,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.royalBlue, AppColors.skyBlueLight],
                  ),
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _LiveScorePill extends StatelessWidget {
  const _LiveScorePill({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blueBorder),
        boxShadow: AppShadows.soft(color: AppColors.royalBlue, opacity: 0.06),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.bolt_rounded,
            size: 18,
            color: AppColors.royalBlue,
          ),
          const SizedBox(width: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutBack,
              ),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Text(
              '$score',
              key: ValueKey(score),
              style: const TextStyle(
                color: AppColors.royalBlueDark,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
