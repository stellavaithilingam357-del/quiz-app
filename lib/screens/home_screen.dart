import 'package:material_ui/material_ui.dart';

import '../data/quiz_questions.dart';
import '../theme/app_theme.dart';
import '../utils/app_routes.dart';
import '../utils/responsive.dart';
import '../widgets/animated_pressable.dart';
import '../widgets/app_logo.dart';
import '../widgets/gradient_background.dart';
import '../widgets/stat_tile.dart';
import 'quiz_screen.dart';

/// Polished welcome screen with staggered entrance animations and responsive layout.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _entryController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  void _startQuiz() {
    Navigator.of(context).push(
      buildSmoothRoute<void>(const QuizScreen()),
    );
  }

  Widget _staggered({
    required double begin,
    required double end,
    required Widget child,
    double offsetY = 20,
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
            offset: Offset(0, (1 - curve.value) * offsetY),
            child: inner,
          ),
        );
      },
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Responsive.isDesktop(context);
    final totalQuestions = QuizData.questions.length;

    return Scaffold(
      body: GradientBackground(
        intense: true,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: ResponsiveContainer(
                    maxWidth: isDesktop ? 1040 : 620,
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 40 : 20,
                      vertical: isDesktop ? 40 : 28,
                    ),
                    child: Center(
                      child: isDesktop
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: _buildHeroSection(
                                    context,
                                    centered: false,
                                    totalQuestions: totalQuestions,
                                  ),
                                ),
                                const SizedBox(width: 48),
                                Expanded(
                                  flex: 5,
                                  child: _staggered(
                                    begin: 0.25,
                                    end: 0.95,
                                    offsetY: 28,
                                    child: _OverviewCard(
                                      totalQuestions: totalQuestions,
                                      difficulty: QuizData.difficulty,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                _buildHeroSection(
                                  context,
                                  centered: true,
                                  totalQuestions: totalQuestions,
                                ),
                                const SizedBox(height: 28),
                                _staggered(
                                  begin: 0.35,
                                  end: 0.95,
                                  offsetY: 24,
                                  child: _OverviewCard(
                                    totalQuestions: totalQuestions,
                                    difficulty: QuizData.difficulty,
                                  ),
                                ),
                                const SizedBox(height: 28),
                                _staggered(
                                  begin: 0.5,
                                  end: 1.0,
                                  offsetY: 18,
                                  child: PrimaryGradientButton(
                                    label: 'Start Quiz',
                                    icon: Icons.play_arrow_rounded,
                                    trailingIcon: Icons.arrow_forward_rounded,
                                    height: 58,
                                    onPressed: _startQuiz,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(
    BuildContext context, {
    required bool centered,
    required int totalQuestions,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final align = centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        _staggered(
          begin: 0.0,
          end: 0.5,
          offsetY: 16,
          child: AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              final dy = (_floatController.value - 0.5) * 7;
              return Transform.translate(offset: Offset(0, dy), child: child);
            },
            child: const AppLogo(size: 80),
          ),
        ),
        const SizedBox(height: 22),
        _staggered(
          begin: 0.1,
          end: 0.6,
          offsetY: 14,
          child: const InfoPill(
            label: 'Flutter Quiz App',
            icon: Icons.auto_awesome_rounded,
          ),
        ),
        const SizedBox(height: 16),
        _staggered(
          begin: 0.16,
          end: 0.72,
          offsetY: 20,
          child: Text(
            'Welcome to\n${QuizData.appName}',
            textAlign: textAlign,
            style: textTheme.displayLarge?.copyWith(
              fontSize: centered ? 36 : 44,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _staggered(
          begin: 0.24,
          end: 0.82,
          offsetY: 18,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              QuizData.subtitle,
              textAlign: textAlign,
              style: textTheme.bodyLarge?.copyWith(
                color: AppColors.textSecondary,
                height: 1.58,
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _staggered(
          begin: 0.3,
          end: 0.88,
          offsetY: 14,
          child: Wrap(
            alignment: centered ? WrapAlignment.center : WrapAlignment.start,
            spacing: 10,
            runSpacing: 10,
            children: [
              _MiniBadge(
                icon: Icons.quiz_rounded,
                label: '$totalQuestions Questions',
              ),
              const _MiniBadge(
                icon: Icons.speed_rounded,
                label: QuizData.difficulty,
              ),
              const _MiniBadge(
                icon: Icons.verified_rounded,
                label: 'Instant Explanations',
              ),
            ],
          ),
        ),
        if (!centered) ...[
          const SizedBox(height: 30),
          _staggered(
            begin: 0.42,
            end: 1.0,
            offsetY: 18,
            child: SizedBox(
              width: 240,
              child: PrimaryGradientButton(
                label: 'Start Quiz',
                icon: Icons.play_arrow_rounded,
                trailingIcon: Icons.arrow_forward_rounded,
                height: 58,
                onPressed: _startQuiz,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.totalQuestions,
    required this.difficulty,
  });

  final int totalQuestions;
  final String difficulty;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.dashboard_customize_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Session Overview',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Curated multi-topic challenge',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  icon: Icons.format_list_numbered_rounded,
                  label: 'Total Questions',
                  value: '$totalQuestions',
                  accentColor: AppColors.royalBlue,
                  accentSurface: AppColors.blueTint,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MetricCard(
                  icon: Icons.trending_up_rounded,
                  label: 'Difficulty',
                  value: difficulty,
                  accentColor: AppColors.skyBlue,
                  accentSurface: const Color(0xFFF0F9FF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 16),
          const _FeatureRow(
            icon: Icons.touch_app_rounded,
            title: 'Single-Lock Answers',
            description: 'Instant green & red feedback with zero retries per item.',
          ),
          const SizedBox(height: 12),
          const _FeatureRow(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Guided Explanations',
            description: 'Clear reasoning revealed right after every response.',
          ),
          const SizedBox(height: 12),
          const _FeatureRow(
            icon: Icons.fact_check_outlined,
            title: 'Full Answer Review',
            description: 'Revisit all 10 questions and explanations after scoring.',
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Icon(icon, size: 17, color: AppColors.royalBlue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.soft(opacity: 0.03),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppColors.skyBlue),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
