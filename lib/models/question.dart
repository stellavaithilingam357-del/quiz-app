/// Represents a single multiple-choice quiz question.
class Question {
  const Question({
    required this.id,
    required this.category,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  }) : assert(
         correctIndex >= 0 && correctIndex < 4,
         'correctIndex must be between 0 and 3',
       );

  final int id;
  final String category;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  String get correctOptionLabel => optionLabel(correctIndex);

  String get correctOptionText => options[correctIndex];

  static String optionLabel(int index) {
    const labels = ['A', 'B', 'C', 'D'];
    if (index < 0 || index >= labels.length) return '?';
    return labels[index];
  }
}

/// Records the user's answer for a single question.
class AnswerRecord {
  const AnswerRecord({
    required this.question,
    required this.selectedIndex,
  });

  final Question question;
  final int selectedIndex;

  bool get isCorrect => selectedIndex == question.correctIndex;

  String get selectedOptionLabel => Question.optionLabel(selectedIndex);

  String get selectedOptionText => question.options[selectedIndex];
}

/// Summarized result passed to the Results and Review screens.
class QuizResult {
  const QuizResult({
    required this.records,
    required this.difficulty,
  });

  final List<AnswerRecord> records;
  final String difficulty;

  int get totalQuestions => records.length;

  int get correctCount => records.where((r) => r.isCorrect).length;

  int get wrongCount => totalQuestions - correctCount;

  double get accuracy =>
      totalQuestions == 0 ? 0 : correctCount / totalQuestions;

  int get percentage => (accuracy * 100).round();

  bool get isHighScore => percentage >= 70;

  bool get isPerfectScore => totalQuestions > 0 && correctCount == totalQuestions;

  String get performanceTitle {
    if (percentage == 100) return 'Flawless Mastery!';
    if (percentage >= 80) return 'Outstanding Work!';
    if (percentage >= 70) return 'Great Job!';
    if (percentage >= 50) return 'Solid Effort!';
    return 'Keep Practicing!';
  }

  String get performanceMessage {
    if (percentage == 100) {
      return 'You answered every single question accurately. Truly impressive command across topics.';
    }
    if (percentage >= 80) {
      return 'Excellent grasp of intermediate concepts. Just a couple of fine details away from perfection.';
    }
    if (percentage >= 70) {
      return 'Strong performance! Review the missed questions below to lock in the full picture.';
    }
    if (percentage >= 50) {
      return 'Good foundation. Walk through the explanations to turn those tricky items into wins next time.';
    }
    return 'Every quiz sharpens your instincts. Review each explanation and try again for a higher score.';
  }
}
