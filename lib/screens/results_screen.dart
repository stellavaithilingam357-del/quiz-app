import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../theme/app_theme.dart';
import '../utils/app_routes.dart';
import '../utils/responsive.dart';
import '../widgets/animated_pressable.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/gradient_background.dart';
import '../widgets/score_ring.dart';
import '../widgets/stat_tile.dart';
import 'quiz_screen.dart';
import 'review_screen.dart';

/// Displays final score, animated ring, confetti celebration, and action buttons.
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.result});

  final QuizResult result;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  void _openReview() {
    Navigator.of(context).push(
      buildSmoothRoute<void>(ReviewScreen(result: widget.result)),
    );
  }

  void _restartQuiz() {
    Navigator.of(context).pushReplacement(
      buildSmoothRoute<void>(const QuizScreen()),
    );
  }

  void _returnHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Widget _fadeSlide({
    required double begin,
    required double end,
    required Widget child,
  }) {
    final curve = CurvedAnimation(
      parent: _entryController,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: curve,
      builder: (context, inner) {
        return Opacity(
          opacity: curve.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, (1 - curve.value) * 20),
            child: inner,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final isHigh = result.isHighScore;

    final badgeColor = isHigh
        ? AppColors.correct
        : result.percentage >= 50
            ? AppColors.royalBlue
            : AppColors.amber;
    final badgeSurface = isHigh
        ? AppColors.correctSurface
        : result.percentage >= 50
            ? AppColors.blueTint
            : AppColors.amberSurface;
    final badgeBorder = isHigh
        ? AppColors.correctBorder
        : result.percentage >= 50
            ? AppColors.blueBorder
            : AppColors.amberBorder;

    return Scaffold(
      body: Stack(
        children: [
          GradientBackground(
            intense: true,
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: ResponsiveContainer(
                        maxWidth: 660,
                        padding: EdgeInsets.symmetric(
                          horizontal: Responsive.horizontalPadding(context).left,
                          vertical: 26,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _fadeSlide(
                              begin: 0.0,
                              end: 0.55,
                              child: InfoPill(
                                label: result.isPerfectScore
                                    ? 'Perfect Score'
                                    : isHigh
                                        ? 'High Score Achieved'
                                        : 'Quiz Completed',
                                icon: isHigh
                                    ? Icons.emoji_events_rounded
                                    : Icons.flag_rounded,
                                foregroundColor: badgeColor,
                                backgroundColor: badgeSurface,
                                borderColor: badgeBorder,
                              ),
                            ),
                            const SizedBox(height: 18),
                            _fadeSlide(
                              begin: 0.1,
                              end: 0.72,
                              child: Container(
                                width: double.infinity,
                                padding:
                                    const EdgeInsets.fromLTRB(22, 28, 22, 24),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.xl),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: AppShadows.card(),
                                ),
                                child: Column(
                                  children: [
                                    ScoreRing(
                                      accuracy: result.accuracy,
                                      correctCount: result.correctCount,
                                      totalQuestions: result.totalQuestions,
                                      size: Responsive.isMobile(context)
                                          ? 172
                                          : 192,
                                    ),
                                    const SizedBox(height: 22),
                                    Text(
                                      result.performanceTitle,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium
                                          ?.copyWith(
                                            color: AppColors.textPrimary,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    ConstrainedBox(
                                      constraints:
                                          const BoxConstraints(maxWidth: 420),
                                      child: Text(
                                        result.performanceMessage,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(height: 1.52),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    _StatsSummaryRow(result: result),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 22),
                            _fadeSlide(
                              begin: 0.35,
                              end: 1.0,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  PrimaryGradientButton(
                                    label: 'Review Answers',
                                    icon: Icons.fact_check_rounded,
                                    trailingIcon: Icons.arrow_forward_rounded,
                                    height: 56,
                                    onPressed: _openReview,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: SecondarySurfaceButton(
                                          label: 'Restart Quiz',
                                          icon: Icons.replay_rounded,
                                          foregroundColor: AppColors.royalBlue,
                                          onPressed: _restartQuiz,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: SecondarySurfaceButton(
                                          label: 'Home',
                                          icon: Icons.home_rounded,
                                          onPressed: _returnHome,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          // Celebratory confetti overlay for strong scores (>= 70%)
          if (isHigh)
            Positioned.fill(
              child: ConfettiOverlay(
                play: true,
                particleCount: result.isPerfectScore ? 96 : 72,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatsSummaryRow extends StatelessWidget {
  const _StatsSummaryRow({required this.result});

  final QuizResult result;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ResultStatBox(
            label: 'Final Score',
            value: '${result.correctCount}/${result.totalQuestions}',
            icon: Icons.stars_rounded,
            accentColor: AppColors.royalBlue,
            backgroundColor: AppColors.blueTint,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ResultStatBox(
            label: 'Correct',
            value: '${result.correctCount}',
            icon: Icons.check_circle_rounded,
            accentColor: AppColors.correct,
            backgroundColor: AppColors.correctSurface,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ResultStatBox(
            label: 'Wrong',
            value: '${result.wrongCount}',
            icon: Icons.cancel_rounded,
            accentColor: AppColors.wrongSoft,
            backgroundColor: AppColors.wrongSurface,
          ),
        ),
      ],
    );
  }
}

class _ResultStatBox extends StatelessWidget {
  const _ResultStatBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: accentColor.withValues(alpha: 0.22)),
      ),
      child: Column(
        children: [
          Icon(icon, color: accentColor, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
