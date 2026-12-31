import 'dart:math';
import 'data_sources/alphabet_data.dart';
import 'models/alphabet_model.dart';
import 'models/quiz_model.dart';

/// Pure, testable game/quiz generation logic for English ABC and
/// বাংলা বর্ণমালা alike.
class GameLogic {
  final Random random;
  final LearnLanguage language;
  GameLogic([Random? random, this.language = LearnLanguage.english])
    : random = random ?? Random();

  List<AlphabetItem> get items => itemsFor(language);
  bool get bangla => language.banglaUi;
  bool get arabic => language.isArabic;

  AlphabetItem randomItem() => items[random.nextInt(items.length)];

  List<AlphabetItem> optionsFor(AlphabetItem answer, {int count = 4}) {
    final pool = items.where((e) => e.letter != answer.letter).toList()
      ..shuffle(random);
    final opts = [answer, ...pool.take(count - 1)]..shuffle(random);
    return opts;
  }

  /// A run of [length] consecutive letters with one hidden.
  ({List<String?> sequence, String missing, List<String> options})
  missingLetter({int length = 4}) {
    final start = random.nextInt(items.length - length + 1);
    final letters = [for (var i = 0; i < length; i++) items[start + i].letter];
    final hide = random.nextInt(length);
    final missing = letters[hide];
    final seq = <String?>[
      for (var i = 0; i < length; i++) i == hide ? null : letters[i],
    ];
    final others =
        items.map((e) => e.letter).where((l) => !letters.contains(l)).toList()
          ..shuffle(random);
    final options = [missing, ...others.take(3)]..shuffle(random);
    return (sequence: seq, missing: missing, options: options);
  }

  /// Consecutive letters to tap in order (puzzle), shuffled for display.
  ({List<String> order, List<String> shuffled}) puzzle({int length = 4}) {
    final start = random.nextInt(items.length - length + 1);
    final order = [for (var i = 0; i < length; i++) items[start + i].letter];
    final shuffled = [...order];
    var guard = 0;
    while (_sameList(shuffled, order) && guard++ < 20) {
      shuffled.shuffle(random);
    }
    return (order: order, shuffled: shuffled);
  }

  bool _sameList(List<String> a, List<String> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  List<QuizQuestion> quiz({int count = 10}) {
    final shuffled = [...items]..shuffle(random);
    // "Which word starts with X?" only works when the word really
    // starts with that letter (ঙ-তে ব্যাঙ জাতীয় বর্ণে হয় না)।
    final starters = items.where((e) => e.word.startsWith(e.letter)).toList()
      ..shuffle(random);
    final questions = <QuizQuestion>[];
    for (var i = 0; i < count; i++) {
      switch (i % 3) {
        case 0:
          final item = starters[i % starters.length];
          final opts = optionsFor(item);
          questions.add(
            QuizQuestion(
              arabic
                  ? 'কোন শব্দটি ${item.letter} (${item.name}) দিয়ে শুরু?'
                  : bangla
                  ? 'কোন শব্দটি ${item.letter} দিয়ে শুরু?'
                  : 'Which word starts with ${item.letter}?',
              item.letter,
              opts.map((e) => e.word).toList(),
              item.word,
            ),
          );
        case 1:
          final item = shuffled[i % shuffled.length];
          final opts = optionsFor(item);
          questions.add(
            QuizQuestion(
              arabic
                  ? 'এটি কোন হরফ?'
                  : bangla
                  ? 'এটি কোন বর্ণ?'
                  : 'Which letter is this?',
              item.emoji,
              opts.map((e) => e.letter).toList(),
              item.letter,
            ),
          );
        default:
          final item = shuffled[i % shuffled.length];
          final opts = optionsFor(item);
          questions.add(
            QuizQuestion(
              bangla ? 'এটি কী?' : 'What is this?',
              item.emoji,
              opts.map((e) => e.word).toList(),
              item.word,
            ),
          );
      }
    }
    return questions;
  }
}
