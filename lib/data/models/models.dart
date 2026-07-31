class Lesson {
  final String id;
  final String title;
  final String? description;
  final String languageId;
  final int sequenceOrder;
  final String? icon;
  final int phraseCount;
  final List<Phrase>? phrases;
  final bool isStatic;

  const Lesson({
    required this.id,
    required this.title,
    this.description,
    required this.languageId,
    required this.sequenceOrder,
    this.icon,
    this.phraseCount = 0,
    this.phrases,
    this.isStatic = false,
  });

  factory Lesson.fromJson(Map<String, dynamic> json) {
    final vocab = json['vocabulary'];
    int count = 0;
    if (vocab is List && vocab.isNotEmpty) {
      final first = vocab.first;
      if (first is Map && first['count'] != null) {
        count = first['count'] as int;
      } else {
        count = vocab.length;
      }
    }
    return Lesson(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      languageId: json['language_id'] as String? ?? '',
      sequenceOrder: json['sequence_order'] as int? ?? 0,
      icon: json['icon'] as String?,
      phraseCount: count,
    );
  }
}

class Phrase {
  final String id;
  final String targetText;
  final Map<String, dynamic> translations;
  final String? transliteration;
  final String? audioUrl;
  final String phraseType;
  final List<WordBreakdown>? wordBreakdown;
  final int sequenceOrder;

  const Phrase({
    required this.id,
    required this.targetText,
    required this.translations,
    this.transliteration,
    this.audioUrl,
    this.phraseType = 'vocabulary',
    this.wordBreakdown,
    this.sequenceOrder = 0,
  });

  factory Phrase.fromVocabularyJson(Map<String, dynamic> json) {
    final translations = Map<String, dynamic>.from(
      (json['translations'] as Map?) ?? {},
    );
    final native = translations.values.isNotEmpty
        ? translations.values.first.toString()
        : (json['native'] as String? ?? '');
    return Phrase(
      id: json['id']?.toString() ?? '',
      targetText: native.isNotEmpty
          ? native
          : (json['native'] as String? ?? json['target_text'] as String? ?? ''),
      translations: translations.isNotEmpty
          ? translations
          : {'en': json['english'] as String? ?? ''},
      transliteration: json['transliteration'] as String?,
      audioUrl: json['audio_url'] as String?,
      phraseType: 'vocabulary',
    );
  }

  factory Phrase.fromDailyJson(Map<String, dynamic> json) {
    final native = Map<String, dynamic>.from(
      (json['native_translation'] as Map?) ?? {},
    );
    List<WordBreakdown>? breakdown;
    final wb = json['word_breakdown'];
    if (wb is List) {
      breakdown = wb
          .whereType<Map>()
          .map((e) => WordBreakdown(
                word: e['word']?.toString() ?? '',
                meaning: e['meaning']?.toString() ?? '',
              ))
          .toList();
    }
    return Phrase(
      id: json['id']?.toString() ?? '',
      targetText: json['target_text'] as String? ?? '',
      translations: native,
      transliteration: json['transliteration'] as String?,
      audioUrl: json['audio_url'] as String?,
      phraseType: json['phrase_type'] as String? ?? 'vocabulary',
      wordBreakdown: breakdown,
      sequenceOrder: json['sequence_order'] as int? ?? 0,
    );
  }

  String nativeFor(String baseLang) {
    if (translations.containsKey(baseLang)) {
      return translations[baseLang].toString();
    }
    if (translations.containsKey('en')) return translations['en'].toString();
    if (translations.isNotEmpty) return translations.values.first.toString();
    return '';
  }
}

class WordBreakdown {
  final String word;
  final String meaning;
  const WordBreakdown({required this.word, required this.meaning});
}

class DailyModule {
  final String id;
  final String languageId;
  final int dayNumber;
  final String title;
  final String? description;
  final String icon;
  final int phraseCount;

  const DailyModule({
    required this.id,
    required this.languageId,
    required this.dayNumber,
    required this.title,
    this.description,
    this.icon = '📖',
    this.phraseCount = 0,
  });

  factory DailyModule.fromJson(Map<String, dynamic> json) {
    final phrases = json['phrases'];
    int count = 0;
    if (phrases is List && phrases.isNotEmpty) {
      final first = phrases.first;
      if (first is Map && first['count'] != null) {
        count = first['count'] as int;
      } else {
        count = phrases.length;
      }
    }
    return DailyModule(
      id: json['id'] as String,
      languageId: json['language_id'] as String? ?? '',
      dayNumber: json['day_number'] as int? ?? 0,
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      icon: json['icon'] as String? ?? '📖',
      phraseCount: count,
    );
  }
}

class DailyChallenge {
  final String id;
  final String languageId;
  final DateTime challengeDate;
  final String title;
  final String description;
  final String challengeType;
  final int xpReward;

  const DailyChallenge({
    required this.id,
    required this.languageId,
    required this.challengeDate,
    required this.title,
    required this.description,
    this.challengeType = 'translate',
    this.xpReward = 50,
  });

  factory DailyChallenge.fromJson(Map<String, dynamic> json) {
    return DailyChallenge(
      id: json['id'] as String,
      languageId: json['language_id'] as String? ?? '',
      challengeDate: DateTime.parse(json['challenge_date'] as String),
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      challengeType: json['challenge_type'] as String? ?? 'translate',
      xpReward: json['xp_reward'] as int? ?? 50,
    );
  }
}

class UserProgress {
  final int xp;
  final int streak;
  final List<String> completedLessons;
  final String? lastCompletedDate;
  final int totalGamesPlayed;
  final int puzzlesCompleted;
  final int scramblesCompleted;
  final int challengesCompleted;

  const UserProgress({
    this.xp = 0,
    this.streak = 0,
    this.completedLessons = const [],
    this.lastCompletedDate,
    this.totalGamesPlayed = 0,
    this.puzzlesCompleted = 0,
    this.scramblesCompleted = 0,
    this.challengesCompleted = 0,
  });

  UserProgress copyWith({
    int? xp,
    int? streak,
    List<String>? completedLessons,
    String? lastCompletedDate,
    int? totalGamesPlayed,
    int? puzzlesCompleted,
    int? scramblesCompleted,
    int? challengesCompleted,
  }) {
    return UserProgress(
      xp: xp ?? this.xp,
      streak: streak ?? this.streak,
      completedLessons: completedLessons ?? this.completedLessons,
      lastCompletedDate: lastCompletedDate ?? this.lastCompletedDate,
      totalGamesPlayed: totalGamesPlayed ?? this.totalGamesPlayed,
      puzzlesCompleted: puzzlesCompleted ?? this.puzzlesCompleted,
      scramblesCompleted: scramblesCompleted ?? this.scramblesCompleted,
      challengesCompleted: challengesCompleted ?? this.challengesCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'xp': xp,
        'streak': streak,
        'completedLessons': completedLessons,
        'lastCompletedDate': lastCompletedDate,
        'totalGamesPlayed': totalGamesPlayed,
        'puzzlesCompleted': puzzlesCompleted,
        'scramblesCompleted': scramblesCompleted,
        'challengesCompleted': challengesCompleted,
      };

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      xp: json['xp'] as int? ?? 0,
      streak: json['streak'] as int? ?? 0,
      completedLessons: (json['completedLessons'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      lastCompletedDate: json['lastCompletedDate'] as String?,
      totalGamesPlayed: json['totalGamesPlayed'] as int? ?? 0,
      puzzlesCompleted: json['puzzlesCompleted'] as int? ?? 0,
      scramblesCompleted: json['scramblesCompleted'] as int? ?? 0,
      challengesCompleted: json['challengesCompleted'] as int? ?? 0,
    );
  }
}

class BookmarkedPhrase {
  final String nativeScript;
  final String baseText;
  final String? transliteration;
  final String lessonId;

  const BookmarkedPhrase({
    required this.nativeScript,
    required this.baseText,
    this.transliteration,
    required this.lessonId,
  });

  Map<String, dynamic> toJson() => {
        'native_script': nativeScript,
        'base_text': baseText,
        'transliteration': transliteration,
        'lesson_id': lessonId,
      };

  factory BookmarkedPhrase.fromJson(Map<String, dynamic> json) {
    return BookmarkedPhrase(
      nativeScript: json['native_script'] as String? ?? '',
      baseText: json['base_text'] as String? ?? '',
      transliteration: json['transliteration'] as String?,
      lessonId: json['lesson_id'] as String? ?? '',
    );
  }
}
