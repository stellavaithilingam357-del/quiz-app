import '../models/question.dart';

/// Quiz metadata and structured bank of 10 intermediate questions.
class QuizData {
  QuizData._();

  static const String appName = 'QuizMaster';
  static const String difficulty = 'Intermediate';
  static const String subtitle =
      'Test your knowledge across technology, science, software engineering, and design with instant explanations.';

  static const List<Question> questions = [
    Question(
      id: 1,
      category: 'Flutter',
      prompt: 'What is the primary purpose of a BuildContext in Flutter?',
      options: [
        'To store persistent key-value data on the device',
        "To locate a widget's position within the widget tree",
        'To compile Dart code directly into native assembly',
        'To replace the need for a State object in animations',
      ],
      correctIndex: 1,
      explanation:
          'BuildContext is a handle to where a widget sits in the tree, letting it look up inherited widgets such as Theme, MediaQuery, and Navigator.',
    ),
    Question(
      id: 2,
      category: 'Computer Science',
      prompt:
          'What is the average time complexity of searching a balanced binary search tree (BST) with n nodes?',
      options: [
        'O(1)',
        'O(log n)',
        'O(n)',
        'O(n log n)',
      ],
      correctIndex: 1,
      explanation:
          'Each comparison in a balanced BST cuts the remaining search space roughly in half, resulting in logarithmic O(log n) lookup time.',
    ),
    Question(
      id: 3,
      category: 'Networking',
      prompt:
          'Which HTTP status code means the server understood the request but refuses to authorize it?',
      options: [
        '400 Bad Request',
        '401 Unauthorized',
        '403 Forbidden',
        '404 Not Found',
      ],
      correctIndex: 2,
      explanation:
          'HTTP 403 Forbidden indicates insufficient permissions for the requested resource. Unlike 401, simply providing credentials will not grant access.',
    ),
    Question(
      id: 4,
      category: 'Science',
      prompt:
          'Which part of the human brain is primarily responsible for coordinating movement and balance?',
      options: [
        'Cerebellum',
        'Hippocampus',
        'Thalamus',
        'Amygdala',
      ],
      correctIndex: 0,
      explanation:
          'The cerebellum integrates sensory inputs with motor commands to fine-tune posture, balance, timing, and smooth voluntary movement.',
    ),
    Question(
      id: 5,
      category: 'Git & DevOps',
      prompt:
          'What is the key difference between running git fetch and git pull?',
      options: [
        'git fetch deletes local branches while git pull restores them',
        'git fetch downloads changes without merging, while git pull downloads and integrates them',
        'git pull only updates tags, while git fetch updates commit history',
        'git fetch commits local changes directly to the remote repository',
      ],
      correctIndex: 1,
      explanation:
          'git fetch safely updates your remote-tracking branches so you can inspect incoming commits first; git pull runs a fetch followed by a merge or rebase.',
    ),
    Question(
      id: 6,
      category: 'Physics & Space',
      prompt:
          'Why do astronauts aboard the International Space Station appear weightless?',
      options: [
        "Earth's gravity drops to zero at that altitude",
        "The station's outer hull shields them from gravity",
        'They are in continuous free fall around Earth',
        "The station's rotation completely cancels gravity",
      ],
      correctIndex: 2,
      explanation:
          'At ISS altitude (~400 km), Earth still exerts nearly 90% of surface gravity. Astronauts float because they and the station fall together around the planet.',
    ),
    Question(
      id: 7,
      category: 'Databases',
      prompt:
          'Which SQL clause filters grouped results after a GROUP BY operation has run?',
      options: [
        'WHERE',
        'ORDER BY',
        'DISTINCT',
        'HAVING',
      ],
      correctIndex: 3,
      explanation:
          'WHERE filters individual rows before grouping takes place, whereas HAVING filters the aggregated groups created by GROUP BY.',
    ),
    Question(
      id: 8,
      category: 'Geography',
      prompt:
          'Which strait separates Europe from Africa at the western entrance to the Mediterranean Sea?',
      options: [
        'Strait of Gibraltar',
        'Bosporus Strait',
        'Strait of Hormuz',
        'Strait of Malacca',
      ],
      correctIndex: 0,
      explanation:
          'The Strait of Gibraltar links the Atlantic Ocean to the Mediterranean Sea, separating southern Spain in Europe from northern Morocco in Africa.',
    ),
    Question(
      id: 9,
      category: 'UI/UX Design',
      prompt:
          'Under WCAG 2.1 AA guidelines, what is the minimum contrast ratio for normal body text?',
      options: [
        '2.5 : 1',
        '3.0 : 1',
        '4.5 : 1',
        '7.0 : 1',
      ],
      correctIndex: 2,
      explanation:
          'WCAG 2.1 AA specifies a 4.5:1 minimum contrast ratio for normal text (3:1 is allowed for large text, and 7:1 is the stricter AAA level).',
    ),
    Question(
      id: 10,
      category: 'Dart',
      prompt:
          'In Dart, which keyword ensures a variable can be assigned only once at runtime?',
      options: [
        'const',
        'static',
        'var',
        'final',
      ],
      correctIndex: 3,
      explanation:
          'A final variable can be set exactly once and accepts runtime values, whereas const requires a value known completely at compile time.',
    ),
  ];
}
