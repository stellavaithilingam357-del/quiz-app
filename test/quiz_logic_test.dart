import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/data/quiz_questions.dart';
import 'package:quiz_app/models/question.dart';

void main() {
  group('QuizData integrity', () {
    test('contains exactly 10 well-formed intermediate questions', () {
      expect(QuizData.difficulty, 'Intermediate');
      expect(QuizData.questions.length, 10);

      final ids = <int>{};
      for (final q in QuizData.questions) {
        expect(ids.add(q.id), isTrue, reason: 'Duplicate question id: ${q.id}');
        expect(q.category.trim(), isNotEmpty);
        expect(q.prompt.trim(), isNotEmpty);
        expect(q.explanation.trim(), isNotEmpty);
        expect(q.options.length, 4);
        expect(q.options.map((o) => o.trim()).toSet().length, 4,
            reason: 'Question ${q.id} has duplicate options');
        expect(q.correctIndex, inInclusiveRange(0, 3));
        expect(q.correctOptionText, q.options[q.correctIndex]);
      }
    });

    test('optionLabel maps indices A-D accurately', () {
      expect(Question.optionLabel(0), 'A');
      expect(Question.optionLabel(1), 'B');
      expect(Question.optionLabel(2), 'C');
      expect(Question.optionLabel(3), 'D');
    });
  });

  group('QuizResult calculations', () {
    List<AnswerRecord> buildRecords(int correctCount) {
      return List.generate(QuizData.questions.length, (i) {
        final q = QuizData.questions[i];
        final pick = i < correctCount ? q.correctIndex : (q.correctIndex + 1) % 4;
        return AnswerRecord(question: q, selectedIndex: pick);
      });
    }

    test('computes accurate counts, percentages, and tiers', () {
      final perfect = QuizResult(
        records: buildRecords(10),
        difficulty: QuizData.difficulty,
      );
      expect(perfect.correctCount, 10);
      expect(perfect.wrongCount, 0);
      expect(perfect.percentage, 100);
      expect(perfect.isHighScore, isTrue);
      expect(perfect.isPerfectScore, isTrue);
      expect(perfect.performanceTitle, 'Flawless Mastery!');

      final high = QuizResult(
        records: buildRecords(8),
        difficulty: QuizData.difficulty,
      );
      expect(high.correctCount, 8);
      expect(high.wrongCount, 2);
      expect(high.percentage, 80);
      expect(high.isHighScore, isTrue);
      expect(high.isPerfectScore, isFalse);

      final threshold = QuizResult(
        records: buildRecords(7),
        difficulty: QuizData.difficulty,
      );
      expect(threshold.percentage, 70);
      expect(threshold.isHighScore, isTrue);

      final mid = QuizResult(
        records: buildRecords(5),
        difficulty: QuizData.difficulty,
      );
      expect(mid.percentage, 50);
      expect(mid.isHighScore, isFalse);
      expect(mid.performanceTitle, 'Solid Effort!');

      final low = QuizResult(
        records: buildRecords(2),
        difficulty: QuizData.difficulty,
      );
      expect(low.correctCount, 2);
      expect(low.wrongCount, 8);
      expect(low.percentage, 20);
      expect(low.isHighScore, isFalse);
      expect(low.performanceTitle, 'Keep Practicing!');
    });
  });
}
