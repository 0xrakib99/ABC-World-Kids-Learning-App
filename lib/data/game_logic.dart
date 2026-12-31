import 'dart:math';
import 'data_sources/alphabet_data.dart';
import 'models/alphabet_model.dart';
import 'models/quiz_model.dart';

/// Pure, testable game/quiz generation logic.
class GameLogic {
  final Random random;
  GameLogic([Random? random]) : random = random ?? Random();

  AlphabetItem randomItem() =>
      alphabetData[random.nextInt(alphabetData.length)];

  List<AlphabetItem> optionsFor(AlphabetItem answer, {int count = 4}) {
    final pool = alphabetData.where((e) => e.letter != answer.letter).toList()
      ..shuffle(random);
    final opts = [answer, ...pool.take(count - 1)]..shuffle(random);
    return opts;
  }

  /// A run of [length] consecutive letters with one hidden.
  ({List<String?> sequence, String missing, List<String> options})
  missingLetter({int length = 4}) {
    final start = random.nextInt(26 - length + 1);
    final letters = [
      for (var i = 0; i < length; i++) alphabetData[start + i].letter,
    ];
    final hide = random.nextInt(length);
    final missing = letters[hide];
    final seq = <String?>[
      for (var i = 0; i < length; i++) i == hide ? null : letters[i],
    ];
    final others =
        alphabetData
            .map((e) => e.letter)
            .where((l) => !letters.contains(l))
            .toList()
          ..shuffle(random);
    final options = [missing, ...others.take(3)]..shuffle(random);
    return (sequence: seq, missing: missing, options: options);
  }

  /// Consecutive letters to tap in order (puzzle), shuffled for display.
  ({List<String> order, List<String> shuffled}) puzzle({int length = 4}) {
    final start = random.nextInt(26 - length + 1);
    final order = [
      for (var i = 0; i < length; i++) alphabetData[start + i].letter,
    ];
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
    final items = [...alphabetData]..shuffle(random);
    final questions = <QuizQuestion>[];
    for (var i = 0; i < count; i++) {
      final item = items[i % items.length];
      final opts = optionsFor(item);
      switch (i % 3) {
        case 0:
          questions.add(
            QuizQuestion(
              'Which word starts with ${item.letter}?',
              item.letter,
              opts.map((e) => e.word).toList(),
              item.word,
            ),
          );
        case 1:
          questions.add(
            QuizQuestion(
              'Which letter is this?',
              item.emoji,
              opts.map((e) => e.letter).toList(),
              item.letter,
            ),
          );
        default:
          questions.add(
            QuizQuestion(
              'What is this?',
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
