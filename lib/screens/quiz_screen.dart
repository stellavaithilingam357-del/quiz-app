import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/quiz_questions.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import '../utils/app_routes.dart';
import '../utils/responsive.dart';
import '../widgets/animated_pressable.dart';
import '../widgets/gradient_background.dart';
import '../widgets/option_card.dart';
import '../widgets/progress_header.dart';
import '../widgets/stat_tile.dart';
import 'results_screen.dart';

/// Interactive 10-question quiz screen with instant feedback and smooth transitions.
class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    this.questions = QuizData.questions,
  });

  final List<Question> questions;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  final List<AnswerRecord> _records = [];

  Question get _currentQuestion => widget.questions[_currentIndex];
  bool get _hasAnswered => _selectedOptionIndex != null;
  bool get _isLastQuestion => _currentIndex == widget.questions.length - 1;

  void _selectOption(int optionIndex) {
    // Prevent changing answer or answering more than once per question.
    if (_hasAnswered) return;

    final isCorrect = optionIndex == _currentQuestion.correctIndex;
    HapticFeedback.lightImpact();

    setState(() {
      _selectedOptionIndex = optionIndex;
      if (isCorrect) _score++;
      _records.add(
        AnswerRecord(
          question: _currentQuestion,
          selectedIndex: optionIndex,
        ),
      );
    });
  }

  void _handleNext() {
    if (!_hasAnswered) return;

    if (_isLastQuestion) {
      final result = QuizResult(
        records: List.unmodifiable(_records),
        difficulty: QuizData.difficulty,
      );
      Navigator.of(context).pushReplacement(
        buildSmoothRoute<void>(
          ResultsScreen(result: result),
          duration: const Duration(milliseconds: 460),
          beginOffset: const Offset(0.0, 0.06),
        ),
      );
      return;
    }

    setState(() {
      _currentIndex++;
      _selectedOptionIndex = null;
    });
  }

  OptionVisualState _stateForOption(int index) {
    if (!_hasAnswered) return OptionVisualState.idle;
    if (index == _currentQuestion.correctIndex) {
      return OptionVisualState.correct;
    }
    if (index == _selectedOptionIndex) {
      return OptionVisualState.wrong;
    }
    return OptionVisualState.muted;
  }

  Future<bool> _confirmExit() async {
    if (_records.isEmpty && !_hasAnswered) {
      return true;
    }
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.logout_rounded, color: AppColors.royalBlue, size: 22),
            SizedBox(width: 10),
            Text('Leave this quiz?'),
          ],
        ),
        content: const Text(
          'Your current progress will be lost if you return to the home screen now.',
          style: TextStyle(color: AppColors.textSecondary, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep Playing'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.wrongSoft,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Exit Quiz'),
          ),
        ],
      ),
    );
    return shouldExit ?? false;
  }

  Future<void> _onClosePressed() async {
    final canExit = await _confirmExit();
    if (canExit && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _currentQuestion;
    final answeredCorrectly =
        _hasAnswered && _selectedOptionIndex == question.correctIndex;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final canExit = await _confirmExit();
        if (canExit && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: Column(
              children: [
                // Top progress bar header
                ResponsiveContainer(
                  maxWidth: 740,
                  padding: EdgeInsets.fromLTRB(
                    Responsive.horizontalPadding(context).left,
                    14,
                    Responsive.horizontalPadding(context).right,
                    12,
                  ),
                  child: QuizProgressHeader(
                    currentNumber: _currentIndex + 1,
                    totalQuestions: widget.questions.length,
                    answeredCount: _records.length,
                    score: _score,
                    onClose: _onClosePressed,
                  ),
                ),

                // Scrollable animated question area
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 20),
                    child: ResponsiveContainer(
                      maxWidth: 740,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 360),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final slide = Tween<Offset>(
                            begin: const Offset(0.08, 0.0),
                            end: Offset.zero,
                          ).animate(animation);
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(position: slide, child: child),
                          );
                        },
                        child: Column(
                          key: ValueKey(question.id),
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 8),
                            _QuestionCard(
                              questionNumber: _currentIndex + 1,
                              totalQuestions: widget.questions.length,
                              question: question,
                            ),
                            const SizedBox(height: 18),
                            ...List.generate(question.options.length, (i) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: OptionCard(
                                  index: i,
                                  text: question.options[i],
                                  state: _stateForOption(i),
                                  enabled: !_hasAnswered,
                                  onTap: () => _selectOption(i),
                                ),
                              );
                            }),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 320),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.topCenter,
                              child: _hasAnswered
                                  ? Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: _ExplanationCard(
                                        isCorrect: answeredCorrectly,
                                        correctLabel:
                                            question.correctOptionLabel,
                                        explanation: question.explanation,
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Grounded bottom CTA bar
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.94),
                    border: const Border(
                      top: BorderSide(color: AppColors.border),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.04),
                        blurRadius: 14,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: ResponsiveContainer(
                    maxWidth: 740,
                    padding: EdgeInsets.fromLTRB(
                      Responsive.horizontalPadding(context).left,
                      12,
                      Responsive.horizontalPadding(context).right,
                      14,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!_hasAnswered)
                          const Padding(
                            padding: EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 14,
                                  color: AppColors.textTertiary,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Select an answer to continue',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        PrimaryGradientButton(
                          label: _isLastQuestion
                              ? 'View Results'
                              : 'Next Question',
                          trailingIcon: _isLastQuestion
                              ? Icons.emoji_events_rounded
                              : Icons.arrow_forward_rounded,
                          enabled: _hasAnswered,
                          height: 54,
                          onPressed: _hasAnswered ? _handleNext : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.questionNumber,
    required this.totalQuestions,
    required this.question,
  });

  final int questionNumber;
  final int totalQuestions;
  final Question question;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                ),
                child: Text(
                  'Q$questionNumber of $totalQuestions',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              InfoPill(
                label: question.category,
                icon: Icons.label_outline_rounded,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            question.prompt,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: Responsive.isMobile(context) ? 19 : 21,
                  height: 1.38,
                  color: AppColors.textPrimary,
                ),
          ),
        ],
      ),
    );
  }
}

class _ExplanationCard extends StatelessWidget {
  const _ExplanationCard({
    required this.isCorrect,
    required this.correctLabel,
    required this.explanation,
  });

  final bool isCorrect;
  final String correctLabel;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final accent = isCorrect ? AppColors.correct : AppColors.wrongSoft;
    final bg = isCorrect ? AppColors.correctSurface : AppColors.wrongSurface;
    final border = isCorrect ? AppColors.correctBorder : AppColors.wrongBorder;
    final heading = isCorrect
        ? 'Correct! Great instinct.'
        : 'Not quite — correct answer is $correctLabel.';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1.0),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: Opacity(
            opacity: ((scale - 0.92) / 0.08).clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: border, width: 1.4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isCorrect
                    ? Icons.lightbulb_rounded
                    : Icons.menu_book_rounded,
                color: accent,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    heading,
                    style: TextStyle(
                      color: isCorrect
                          ? const Color(0xFF14532D)
                          : const Color(0xFF7F1D1D),
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    explanation,
                    style: TextStyle(
                      color: isCorrect
                          ? const Color(0xFF166534)
                          : const Color(0xFF991B1B),
                      fontSize: 13.5,
                      height: 1.48,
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
