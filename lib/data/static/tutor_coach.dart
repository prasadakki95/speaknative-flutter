class TutorScenario {
  final String id;
  final String title;
  final String emoji;
  final String description;

  const TutorScenario({
    required this.id,
    required this.title,
    required this.emoji,
    required this.description,
  });
}

const tutorScenarios = <TutorScenario>[
  TutorScenario(id: 'coffee', title: 'Coffee Shop', emoji: '☕', description: 'Order a drink and chat casually'),
  TutorScenario(id: 'airport', title: 'Airport', emoji: '✈️', description: 'Ask for directions and gates'),
  TutorScenario(id: 'hotel', title: 'Hotel Check-in', emoji: '🏨', description: 'Check in and request amenities'),
  TutorScenario(id: 'interview', title: 'Job Interview', emoji: '💼', description: 'Practice polite interview talk'),
  TutorScenario(id: 'shopping', title: 'Shopping', emoji: '🛍️', description: 'Ask prices and bargain politely'),
  TutorScenario(id: 'friends', title: 'Friends Meetup', emoji: '🏡', description: 'Catch up with a friend'),
  TutorScenario(id: 'auto', title: 'Auto Ride', emoji: '🛺', description: 'Talk to an auto driver'),
  TutorScenario(id: 'restaurant', title: 'Restaurant', emoji: '🍽️', description: 'Order food and ask for the bill'),
  TutorScenario(id: 'doctor', title: 'Doctor Visit', emoji: '🏥', description: 'Describe symptoms politely'),
  TutorScenario(id: 'metro', title: 'Metro / Transit', emoji: '🚇', description: 'Ask about stations and tickets'),
  TutorScenario(id: 'bank', title: 'Bank', emoji: '🏦', description: 'Ask about accounts and help'),
];

TutorScenario? getScenario(String id) {
  for (final s in tutorScenarios) {
    if (s.id == id) return s;
  }
  return null;
}

String getOpening(String scenarioId, String langCode) {
  final openings = <String, Map<String, String>>{
    'coffee': {
      'kn': 'Namaskara! Enu kodali? Coffee beka?',
      'hi': 'Namaste! Kya loon? Coffee chahiye?',
      'en': 'Hello! What can I get you? Coffee?',
    },
    'airport': {
      'kn': 'Namaskara! Nimage yava gate beku?',
      'hi': 'Namaste! Aapko kaun sa gate chahiye?',
      'en': 'Hello! Which gate do you need?',
    },
    'hotel': {
      'kn': 'Swagata! Check-in madonava?',
      'hi': 'Swagat hai! Check-in karein?',
      'en': 'Welcome! Shall we check you in?',
    },
    'restaurant': {
      'kn': 'Swagata! Menu noduttira?',
      'hi': 'Swagat hai! Menu dekhenge?',
      'en': 'Welcome! Would you like the menu?',
    },
    'auto': {
      'kn': 'Ellige hogabeku?',
      'hi': 'Kahan jana hai?',
      'en': 'Where do you need to go?',
    },
  };
  final byScenario = openings[scenarioId] ?? openings['coffee']!;
  return byScenario[langCode] ?? byScenario['en'] ?? 'Hello!';
}

List<String> getQuickReplies(String scenarioId, String langCode) {
  final replies = <String, Map<String, List<String>>>{
    'coffee': {
      'kn': ['Ondu coffee beku', 'Kadime sakkare', 'Dhanyavadagalu'],
      'hi': ['Ek coffee chahiye', 'Kam cheeni', 'Dhanyavaad'],
      'en': ['One coffee please', 'Less sugar', 'Thank you'],
    },
    'auto': {
      'kn': ['Meter haaki', 'Ille nillisi', 'Eshtu duddu?'],
      'hi': ['Meter lagao', 'Yahaan roko', 'Kitne paise?'],
      'en': ['Put the meter on', 'Stop here', 'How much?'],
    },
    'restaurant': {
      'kn': ['Menu kodi', 'Ondu dose', 'Bill tanni'],
      'hi': ['Menu dijiye', 'Ek dosa', 'Bill laao'],
      'en': ['Menu please', 'One dosa', 'Bill please'],
    },
  };
  final byScenario = replies[scenarioId] ?? replies['coffee']!;
  return byScenario[langCode] ?? byScenario['en'] ?? ['Hello', 'Thank you'];
}

class CoachTurn {
  final String reply;
  final String tip;
  final String source;

  const CoachTurn({
    required this.reply,
    required this.tip,
    this.source = 'local-locked',
  });
}

CoachTurn localCoachTurn({
  required String scenarioId,
  required String langCode,
  required String userText,
  required int turnIndex,
}) {
  if (turnIndex == 0 && userText.trim().isEmpty) {
    return CoachTurn(
      reply: getOpening(scenarioId, langCode),
      tip: 'Listen carefully, then reply with a short phrase.',
    );
  }

  final lower = userText.toLowerCase();
  final replies = <String, List<String>>{
    'kn': [
      'Chennagide! Munde enu beku?',
      'Sari, naanu arthamadikonde. Innu heli.',
      'Olleyadu! Innondu vaakya prayatnisi.',
      'Dhanyavadagalu. Nevu chennagi matanaduttiddiri!',
    ],
    'hi': [
      'Bahut achha! Aage kya chahiye?',
      'Theek hai, main samajh gayi. Aur bataiye.',
      'Shabaash! Ek aur vaakya koshish karein.',
      'Dhanyavaad. Aap achhe se bol rahe hain!',
    ],
    'en': [
      'Nice! What else do you need?',
      'Got it. Tell me a bit more.',
      'Great — try one more sentence.',
      'Thank you. You are speaking well!',
    ],
  };

  final pool = replies[langCode] ?? replies['en']!;
  var reply = pool[turnIndex % pool.length];

  if (lower.contains('bill') || lower.contains('ಬಿಲ್')) {
    reply = langCode == 'kn'
        ? 'Sari, bill tarutteni.'
        : langCode == 'hi'
            ? 'Theek hai, bill laati hoon.'
            : 'Sure, I will bring the bill.';
  } else if (lower.contains('coffee') || lower.contains('ಕಾಫಿ')) {
    reply = langCode == 'kn'
        ? 'Ondu coffee siddha. Innenadaroo?'
        : langCode == 'hi'
            ? 'Ek coffee taiyar. Aur kuch?'
            : 'One coffee coming up. Anything else?';
  }

  return CoachTurn(
    reply: reply,
    tip: turnIndex < 2
        ? 'Keep replies short — 3 to 6 words is perfect.'
        : 'Try adding a polite word like please/thank you.',
  );
}
