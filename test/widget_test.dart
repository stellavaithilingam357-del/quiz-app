import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiz_app/data/quiz_questions.dart';
import 'package:quiz_app/main.dart';
import 'package:quiz_app/widgets/confetti_overlay.dart';

void main() {
  Future<void> pumpFrames(WidgetTester tester, {int count = 12}) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('Full quiz flow: answer all 10, lock options, results, review, restart, home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const QuizApp());
    await pumpFrames(tester, count: 12);

    // Home screen displays required details
    expect(find.textContaining('QuizMaster'), findsWidgets);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('Intermediate'), findsWidgets);
    expect(find.text('Start Quiz'), findsOneWidget);

    // Start the quiz
    await tester.tap(find.text('Start Quiz'));
    await pumpFrames(tester, count: 10);

    expect(find.text('1/10'), findsOneWidget);
    expect(find.text('Select an answer to continue'), findsOneWidget);

    // Tapping Next before answering must NOT advance
    await tester.tap(find.text('Next Question'));
    await pumpFrames(tester, count: 4);
    expect(find.text('1/10'), findsOneWidget);

    // Answer all 10 questions: first 8 correct, last 2 wrong (8/10 = 80%)
    for (var i = 0; i < QuizData.questions.length; i++) {
      final q = QuizData.questions[i];
      expect(find.text('${i + 1}/10'), findsOneWidget);
      expect(find.text(q.prompt), findsOneWidget);

      final chosenIndex = i < 8 ? q.correctIndex : (q.correctIndex + 1) % 4;
      await tester.ensureVisible(find.text(q.options[chosenIndex]));
      await tester.tap(find.text(q.options[chosenIndex]));
      await pumpFrames(tester, count: 6);

      // Explanation appears
      expect(find.text(q.explanation), findsOneWidget);
      expect(find.text('Select an answer to continue'), findsNothing);

      // Attempt selecting a second option on Q1 — must be ignored (locked)
      if (i == 0) {
        final otherIndex = (q.correctIndex + 1) % 4;
        await tester.tap(find.text(q.options[otherIndex]));
        await pumpFrames(tester, count: 4);
        // Explanation stays for correct answer
        expect(find.text('Correct! Great instinct.'), findsOneWidget);
      }

      final nextLabel = i == QuizData.questions.length - 1
          ? 'View Results'
          : 'Next Question';
      await tester.tap(find.text(nextLabel));
      await pumpFrames(tester, count: 8);
    }

    // Results screen displays accurate score, percentage, counts, confetti
    await pumpFrames(tester, count: 16);
    expect(find.text('8/10'), findsWidgets);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Wrong'), findsOneWidget);
    expect(find.byType(ConfettiOverlay), findsOneWidget);

    // Open Review Answers screen
    await tester.tap(find.text('Review Answers'));
    await pumpFrames(tester, count: 10);
    expect(find.text('All (10)'), findsOneWidget);
    expect(find.text('Correct (8)'), findsOneWidget);
    expect(find.text('Incorrect (2)'), findsOneWidget);

    // Filter Incorrect
    await tester.tap(find.text('Incorrect (2)'));
    await pumpFrames(tester, count: 6);
    expect(find.text(QuizData.questions[8].prompt), findsOneWidget);
    expect(find.text(QuizData.questions[9].prompt), findsOneWidget);
    expect(find.text(QuizData.questions[0].prompt), findsNothing);

    // Restart quiz from Review screen resets everything
    await tester.tap(find.text('Restart Quiz'));
    await pumpFrames(tester, count: 10);
    expect(find.text('1/10'), findsOneWidget);
    expect(find.text('Select an answer to continue'), findsOneWidget);
    expect(find.text('0'), findsWidgets);

    // Close immediately (no answers yet) returns cleanly to Home
    await tester.tap(find.byTooltip('Exit quiz'));
    await pumpFrames(tester, count: 10);
    expect(find.text('Start Quiz'), findsOneWidget);
  });

  testWidgets('Responsive layout renders without overflow on mobile and tablet',
      (WidgetTester tester) async {
    for (final size in const [Size(390, 844), Size(768, 1024)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(const QuizApp());
      await pumpFrames(tester, count: 12);

      expect(find.text('Start Quiz'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
