class PuzzlePair {
  final String native;
  final String translation;
  const PuzzlePair(this.native, this.translation);
}

class ScrambleItem {
  final String sentence;
  final List<String> words;
  const ScrambleItem({required this.sentence, required this.words});
}

class QuizQuestion {
  final String prompt;
  final List<String> options;
  final int correctIndex;
  const QuizQuestion({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });
}

const puzzlePairs = <PuzzlePair>[
  PuzzlePair('Namaskara', 'Hello'),
  PuzzlePair('Dhanyavadagalu', 'Thank you'),
  PuzzlePair('Houdu', 'Yes'),
  PuzzlePair('Illa', 'No'),
  PuzzlePair('Neeru', 'Water'),
  PuzzlePair('Oota', 'Food'),
];

const scrambleItems = <ScrambleItem>[
  ScrambleItem(sentence: 'Naanu coffee beku', words: ['Naanu', 'coffee', 'beku']),
  ScrambleItem(sentence: 'Menu kodi', words: ['Menu', 'kodi']),
  ScrambleItem(sentence: 'Ille nillisi', words: ['Ille', 'nillisi']),
  ScrambleItem(sentence: 'Eshtu duddu', words: ['Eshtu', 'duddu']),
];

const liveQuestions = <QuizQuestion>[
  QuizQuestion(
    prompt: 'What does "Namaskara" mean?',
    options: ['Hello', 'Goodbye', 'Thank you', 'Sorry'],
    correctIndex: 0,
  ),
  QuizQuestion(
    prompt: 'What does "Dhanyavadagalu" mean?',
    options: ['Please', 'Thank you', 'Water', 'Food'],
    correctIndex: 1,
  ),
  QuizQuestion(
    prompt: 'What does "Neeru" mean?',
    options: ['Milk', 'Tea', 'Water', 'Coffee'],
    correctIndex: 2,
  ),
  QuizQuestion(
    prompt: 'What does "Oota" mean?',
    options: ['House', 'Food', 'Road', 'Friend'],
    correctIndex: 1,
  ),
  QuizQuestion(
    prompt: 'What does "Houdu" mean?',
    options: ['No', 'Maybe', 'Yes', 'Later'],
    correctIndex: 2,
  ),
  QuizQuestion(
    prompt: 'What does "Illa" mean?',
    options: ['Yes', 'No', 'Hello', 'Bye'],
    correctIndex: 1,
  ),
  QuizQuestion(
    prompt: 'What does "Coffee" mean in context?',
    options: ['Tea', 'Coffee', 'Juice', 'Water'],
    correctIndex: 1,
  ),
  QuizQuestion(
    prompt: 'What does "Bill" mean?',
    options: ['Bill', 'Menu', 'Tip', 'Order'],
    correctIndex: 0,
  ),
  QuizQuestion(
    prompt: 'What does "Menu" mean?',
    options: ['Money', 'Menu', 'Meter', 'Metro'],
    correctIndex: 1,
  ),
  QuizQuestion(
    prompt: 'What does "Sahaya" mean?',
    options: ['Help', 'Home', 'Happy', 'Hot'],
    correctIndex: 0,
  ),
];
