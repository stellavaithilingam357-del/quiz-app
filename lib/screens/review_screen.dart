import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../theme/app_theme.dart';
import '../utils/app_routes.dart';
import '../utils/responsive.dart';
import '../widgets/animated_pressable.dart';
import '../widgets/gradient_background.dart';
import '../widgets/stat_tile.dart';
import 'quiz_screen.dart';

enum _ReviewFilter { all, correct, incorrect }

/// Separate screen listing all 10 questions, user answers, correct answers, and explanations.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.result});

  final QuizResult result;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  _ReviewFilter _filter = _ReviewFilter.all;

  List<AnswerRecord> get _filteredRecords {
    switch (_filter) {
      case _ReviewFilter.correct:
        return widget.result.records.where((r) => r.isCorrect).toList();
      case _ReviewFilter.incorrect:
        return widget.result.records.where((r) => !r.isCorrect).toList();
      case _ReviewFilter.all:
        return widget.result.records;
    }
  }

  void _restartQuiz() {
    Navigator.of(context).pushAndRemoveUntil(
      buildSmoothRoute<void>(const QuizScreen()),
      (route) => route.isFirst,
    );
  }

  void _returnHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final filtered = _filteredRecords;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Answers'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: InfoPill(
                label: '${result.correctCount}/${result.totalQuestions}',
                icon: Icons.stars_rounded,
              ),
            ),
          ),
        ],
      ),
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Filter bar
              ResponsiveContainer(
                maxWidth: 780,
                padding: EdgeInsets.fromLTRB(
                  Responsive.horizontalPadding(context).left,
                  8,
                  Responsive.horizontalPadding(context).right,
                  12,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChipButton(
                        label: 'All (${result.totalQuestions})',
                        selected: _filter == _ReviewFilter.all,
                        onTap: () =>
                            setState(() => _filter = _ReviewFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Correct (${result.correctCount})',
                        selected: _filter == _ReviewFilter.correct,
                        activeColor: AppColors.correct,
                        onTap: () =>
                            setState(() => _filter = _ReviewFilter.correct),
                      ),
                      const SizedBox(width: 8),
                      _FilterChipButton(
                        label: 'Incorrect (${result.wrongCount})',
                        selected: _filter == _ReviewFilter.incorrect,
                        activeColor: AppColors.wrongSoft,
                        onTap: () =>
                            setState(() => _filter = _ReviewFilter.incorrect),
                      ),
                    ],
                  ),
                ),
              ),

              // Question cards list
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: ResponsiveContainer(
                          maxWidth: 440,
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadii.lg),
                              border: Border.all(color: AppColors.border),
                              boxShadow: AppShadows.card(),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _filter == _ReviewFilter.incorrect
                                      ? Icons.celebration_rounded
                                      : Icons.search_off_rounded,
                                  size: 40,
                                  color: _filter == _ReviewFilter.incorrect
                                      ? AppColors.correct
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _filter == _ReviewFilter.incorrect
                                      ? 'No incorrect answers!'
                                      : 'No matching questions',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _filter == _ReviewFilter.incorrect
                                      ? 'You nailed every single question in this session.'
                                      : 'Switch filters above to view the full quiz breakdown.',
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          Responsive.horizontalPadding(context).left,
                          4,
                          Responsive.horizontalPadding(context).right,
                          24,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final record = filtered[index];
                          final originalNumber =
                              result.records.indexOf(record) + 1;
                          return Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 740),
                              child: _AnimatedReviewCard(
                                index: index,
                                questionNumber: originalNumber,
                                record: record,
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // Bottom action footer
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.95),
                  border: const Border(top: BorderSide(color: AppColors.border)),
                ),
                child: ResponsiveContainer(
                  maxWidth: 780,
                  padding: EdgeInsets.fromLTRB(
                    Responsive.horizontalPadding(context).left,
                    12,
                    Responsive.horizontalPadding(context).right,
                    12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SecondarySurfaceButton(
                          label: 'Home',
                          icon: Icons.home_rounded,
                          height: 50,
                          onPressed: _returnHome,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryGradientButton(
                          label: 'Restart Quiz',
                          icon: Icons.replay_rounded,
                          height: 50,
                          onPressed: _restartQuiz,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
    this.activeColor = AppColors.royalBlue,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color activeColor;

  @override
  Widget build(BuildContext context) {
    return AnimatedPressable(
      onTap: onTap,
      pressedScale: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? activeColor : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.pill),
          border: Border.all(
            color: selected ? activeColor : AppColors.border,
          ),
          boxShadow: selected
              ? AppShadows.soft(color: activeColor, opacity: 0.18)
              : AppShadows.soft(opacity: 0.02),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _AnimatedReviewCard extends StatelessWidget {
  const _AnimatedReviewCard({
    required this.index,
    required this.questionNumber,
    required this.record,
  });

  final int index;
  final int questionNumber;
  final AnswerRecord record;

  @override
  Widget build(BuildContext context) {
    final q = record.question;
    final isCorrect = record.isCorrect;
    final statusColor = isCorrect ? AppColors.correct : AppColors.wrongSoft;
    final statusBg =
        isCorrect ? AppColors.correctSurface : AppColors.wrongSurface;
    final statusBorder =
        isCorrect ? AppColors.correctBorder : AppColors.wrongBorder;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 260 + (index.clamp(0, 6) * 45)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 14),
            child: child,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: AppColors.border),
          boxShadow: AppShadows.soft(opacity: 0.04),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header badges
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.blueTint,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                  child: Text(
                    'Q$questionNumber',
                    style: const TextStyle(
                      color: AppColors.royalBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    q.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                InfoPill(
                  label: isCorrect ? 'Correct' : 'Incorrect',
                  icon: isCorrect
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  foregroundColor: statusColor,
                  backgroundColor: statusBg,
                  borderColor: statusBorder,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Question text
            Text(
              q.prompt,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),

            // User answer block
            _ReviewAnswerRow(
              tag: 'Your Answer',
              optionLabel: record.selectedOptionLabel,
              optionText: record.selectedOptionText,
              isCorrect: isCorrect,
            ),

            // Correct answer block when missed
            if (!isCorrect) ...[
              const SizedBox(height: 10),
              _ReviewAnswerRow(
                tag: 'Correct Answer',
                optionLabel: q.correctOptionLabel,
                optionText: q.correctOptionText,
                isCorrect: true,
              ),
            ],

            const SizedBox(height: 12),

            // Explanation block
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 17,
                    color: AppColors.royalBlue,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      q.explanation,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13.2,
                        height: 1.46,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewAnswerRow extends StatelessWidget {
  const _ReviewAnswerRow({
    required this.tag,
    required this.optionLabel,
    required this.optionText,
    required this.isCorrect,
  });

  final String tag;
  final String optionLabel;
  final String optionText;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    final accent = isCorrect ? AppColors.correct : AppColors.wrongSoft;
    final bg = isCorrect ? AppColors.correctSurface : AppColors.wrongSurface;
    final border = isCorrect ? AppColors.correctBorder : AppColors.wrongBorder;
    final textColor =
        isCorrect ? const Color(0xFF14532D) : const Color(0xFF7F1D1D);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(
              optionLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tag,
                  style: TextStyle(
                    color: accent,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  optionText,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
            size: 19,
            color: accent,
          ),
        ],
      ),
    );
  }
}
