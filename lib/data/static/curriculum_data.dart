import '../models/models.dart';

class StaticLesson {
  final String id;
  final String title;
  final String icon;
  final List<Phrase> phrases;

  const StaticLesson({
    required this.id,
    required this.title,
    required this.icon,
    required this.phrases,
  });
}

Phrase _p(String native, String en, String translit) {
  return Phrase(
    id: native,
    targetText: native,
    translations: {'en': en},
    transliteration: translit,
  );
}

final staticCurriculum = <String, List<StaticLesson>>{
  'kannada': [
    StaticLesson(
      id: 'greetings_kan',
      title: 'Basics & Greetings',
      icon: '👋',
      phrases: [
        _p('Namaskara', 'Hello', 'Namaskara'),
        _p('Hegiddira?', 'How are you?', 'Hegiddira?'),
        _p('Naanu chennagiddini', 'I am fine', 'Naanu chennagiddini'),
        _p('Nimma hesarenu?', 'What is your name?', 'Nimma hesarenu?'),
        _p('Shubhodaya', 'Good morning', 'Shubhodaya'),
      ],
    ),
    StaticLesson(
      id: 'food_kan',
      title: 'Ordering Food',
      icon: '🍽️',
      phrases: [
        _p('Menu kodi', 'Give me the menu', 'Menu kodi'),
        _p('Ondu coffee beku', 'I want a coffee', 'Ondu coffee beku'),
        _p('Khara kadime maadi', 'Make it less spicy', 'Khara kadime maadi'),
        _p('Oota chennagide', 'Food is good', 'Oota chennagide'),
        _p('Bill tanni', 'Bring the bill', 'Bill tanni'),
      ],
    ),
    StaticLesson(
      id: 'auto_kan',
      title: 'In an Auto',
      icon: '🛺',
      phrases: [
        _p('Auto ideya?', 'Is auto available?', 'Auto ideya?'),
        _p('Meter haaki', 'Put the meter on', 'Meter haaki'),
        _p('Eshtu duddu?', 'How much money?', 'Eshtu duddu?'),
        _p('Ille nillisi', 'Stop here', 'Ille nillisi'),
        _p('Neravagi hogi', 'Go straight', 'Neravagi hogi'),
      ],
    ),
  ],
  'hindi': [
    StaticLesson(
      id: 'greetings_hi',
      title: 'Basics & Greetings',
      icon: '👋',
      phrases: [
        _p('Namaste', 'Hello', 'Namaste'),
        _p('Aap kaise hain?', 'How are you?', 'Aap kaise hain?'),
        _p('Main theek hoon', 'I am fine', 'Main theek hoon'),
        _p('Aapka naam kya hai?', 'What is your name?', 'Aapka naam kya hai?'),
        _p('Shubh prabhat', 'Good morning', 'Shubh prabhat'),
      ],
    ),
    StaticLesson(
      id: 'food_hi',
      title: 'Ordering Food',
      icon: '🍽️',
      phrases: [
        _p('Menu dijiye', 'Give me the menu', 'Menu dijiye'),
        _p('Ek coffee chahiye', 'I want a coffee', 'Ek coffee chahiye'),
        _p('Kam masaledar banao', 'Make it less spicy', 'Kam masaledar banao'),
        _p('Khana achha hai', 'Food is good', 'Khana achha hai'),
        _p('Bill laao', 'Bring the bill', 'Bill laao'),
      ],
    ),
  ],
  'tamil': [
    StaticLesson(
      id: 'greetings_tam',
      title: 'Basics & Greetings',
      icon: '👋',
      phrases: [
        _p('Vanakkam', 'Hello', 'Vanakkam'),
        _p('Eppadi irukkeenga?', 'How are you?', 'Eppadi irukkeenga?'),
        _p('Naan nallaa irukken', 'I am fine', 'Naan nallaa irukken'),
        _p('Unga per enna?', 'What is your name?', 'Unga per enna?'),
        _p('Kaalai vanakkam', 'Good morning', 'Kaalai vanakkam'),
      ],
    ),
  ],
  'telugu': [
    StaticLesson(
      id: 'greetings_tel',
      title: 'Basics & Greetings',
      icon: '👋',
      phrases: [
        _p('Namaskaram', 'Hello', 'Namaskaram'),
        _p('Ela unnaaru?', 'How are you?', 'Ela unnaaru?'),
        _p('Nenu bagunnanu', 'I am fine', 'Nenu bagunnanu'),
        _p('Mee peru emiti?', 'What is your name?', 'Mee peru emiti?'),
        _p('Shubhodhayam', 'Good morning', 'Shubhodhayam'),
      ],
    ),
  ],
  'malayalam': [
    StaticLesson(
      id: 'greetings_mal',
      title: 'Basics & Greetings',
      icon: '👋',
      phrases: [
        _p('Namaskaram', 'Hello', 'Namaskaram'),
        _p('Sukhamaano?', 'How are you?', 'Sukhamaano?'),
        _p('Enikku sukhamaanu', 'I am fine', 'Enikku sukhamaanu'),
        _p('Perenthaanu?', 'What is your name?', 'Perenthaanu?'),
        _p('Suprabhatham', 'Good morning', 'Suprabhatham'),
      ],
    ),
  ],
  'marathi': [
    StaticLesson(
      id: 'greetings_mr',
      title: 'Basics & Greetings',
      icon: '👋',
      phrases: [
        _p('Namaskar', 'Hello', 'Namaskar'),
        _p('Tumhi kase aahat?', 'How are you?', 'Tumhi kase aahat?'),
        _p('Mi theek aahe', 'I am fine', 'Mi theek aahe'),
        _p('Tumch nav kay aahe?', 'What is your name?', 'Tumch nav kay aahe?'),
        _p('Shubha prabhat', 'Good morning', 'Shubha prabhat'),
      ],
    ),
  ],
  'english': [
    StaticLesson(
      id: 'greetings_en',
      title: 'Basics & Greetings',
      icon: '👋',
      phrases: [
        _p('Hello', 'Hello', ''),
        _p('How are you?', 'How are you?', ''),
        _p('I am fine', 'I am fine', ''),
        _p('What is your name?', 'What is your name?', ''),
        _p('Good morning', 'Good morning', ''),
      ],
    ),
  ],
};
