import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../controllers/progress_controller.dart';
import '../data/game_logic.dart';
import '../data/models/alphabet_model.dart';
import '../services/audio_service.dart';
import '../widgets/common_widgets.dart';

enum GameKind { findLetter, matchPicture, guessWord, missingLetter, puzzle }

extension GameKindInfo on GameKind {
  String get title => switch (this) {
    GameKind.findLetter => 'Find the Letter',
    GameKind.matchPicture => 'Match the Picture',
    GameKind.guessWord => 'Guess the Word',
    GameKind.missingLetter => 'Missing Letter',
    GameKind.puzzle => 'Alphabet Puzzle',
  };
  String get titleBn => switch (this) {
    GameKind.findLetter => 'বর্ণ খুঁজো',
    GameKind.matchPicture => 'ছবি মেলাও',
    GameKind.guessWord => 'শব্দ অনুমান করো',
    GameKind.missingLetter => 'হারানো বর্ণ',
    GameKind.puzzle => 'বর্ণ পাজল',
  };
  String get emoji => switch (this) {
    GameKind.findLetter => '🔎',
    GameKind.matchPicture => '🖼️',
    GameKind.guessWord => '🤔',
    GameKind.missingLetter => '🧩',
    GameKind.puzzle => '🔠',
  };
  Color get color => switch (this) {
    GameKind.findLetter => AppColors.primary,
    GameKind.matchPicture => AppColors.pink,
    GameKind.guessWord => AppColors.blue,
    GameKind.missingLetter => AppColors.orange,
    GameKind.puzzle => AppColors.green,
  };
}

class GamesHubScreen extends StatelessWidget {
  const GamesHubScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final bn = Get.find<ProgressController>().bangla;
    return Scaffold(
      appBar: AppBar(title: Text(bn ? 'শেখার খেলা 🎮' : 'Learning Games 🎮')),
      body: KidBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            for (final kind in GameKind.values)
              BigButton(
                label: bn ? kind.titleBn : kind.title,
                emoji: kind.emoji,
                color: kind.color,
                buttonKey: Key('game_${kind.name}'),
                onTap: () {
                  Get.find<AudioService>().click();
                  Get.toNamed(AppRoutes.game, arguments: kind);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameState();
}

class _GameState extends State<GameScreen> {
  late final GameKind kind;
  late final LearnLanguage lang;
  late final GameLogic logic;
  bool get bn => lang.banglaUi;
  static const totalRounds = 5;
  int round = 0;
  int correctCount = 0;
  String? feedback;
  bool? lastCorrect;
  bool finished = false;
  bool _recorded = false;

  // Round data
  late AlphabetItem answerItem;
  late List<AlphabetItem> itemOptions;
  List<String?> sequence = const [];
  String missing = '';
  List<String> letterOptions = const [];
  List<String> puzzleOrder = const [];
  List<String> puzzleShuffled = const [];
  final List<String> puzzlePicked = [];
  String? selected;

  @override
  void initState() {
    super.initState();
    kind = (Get.arguments as GameKind?) ?? GameKind.findLetter;
    lang = Get.find<ProgressController>().language.value;
    logic = GameLogic(null, lang);
    _newRound();
  }

  void _newRound() {
    feedback = null;
    lastCorrect = null;
    selected = null;
    puzzlePicked.clear();
    answerItem = logic.randomItem();
    itemOptions = logic.optionsFor(answerItem);
    if (kind == GameKind.missingLetter) {
      final m = logic.missingLetter();
      sequence = m.sequence;
      missing = m.missing;
      letterOptions = m.options;
    }
    if (kind == GameKind.puzzle) {
      final p = logic.puzzle();
      puzzleOrder = p.order;
      puzzleShuffled = p.shuffled;
    }
  }

  void _answer(bool correct, String picked) {
    if (lastCorrect != null) return;
    final audio = Get.find<AudioService>();
    setState(() {
      selected = picked;
      lastCorrect = correct;
      feedback = correct
          ? (bn ? 'ঠিক হয়েছে! 🎉' : 'Correct! 🎉')
          : (bn ? 'পরের বার হবে! 💪' : 'Try again next time! 💪');
      if (correct) correctCount++;
    });
    if (correct) {
      audio.correct();
      audio.speak(
        bn ? 'ঠিক হয়েছে!' : 'Correct!',
        locale: bn ? 'bn-BD' : lang.ttsLocale,
      );
    } else {
      audio.wrong();
    }
  }

  void _next() {
    Get.find<AudioService>().click();
    setState(() {
      if (round + 1 >= totalRounds) {
        finished = true;
        if (!_recorded) {
          _recorded = true;
          Get.find<ProgressController>().recordGame(correctCount);
          Get.find<AudioService>().star();
        }
      } else {
        round++;
        _newRound();
      }
    });
  }

  void _playAgain() {
    setState(() {
      round = 0;
      correctCount = 0;
      finished = false;
      _recorded = false;
      _newRound();
    });
  }

  String get _prompt => bn
      ? switch (kind) {
          GameKind.findLetter => 'বর্ণটি খুঁজো: ${answerItem.letter}',
          GameKind.matchPicture => 'ছবিটির বর্ণ কোনটি?',
          GameKind.guessWord => 'শব্দটি অনুমান করো!',
          GameKind.missingLetter => 'কোন বর্ণটি নেই?',
          GameKind.puzzle => 'বর্ণগুলো পরপর ছোঁও!',
        }
      : switch (kind) {
          GameKind.findLetter => 'Find the letter ${answerItem.letter}',
          GameKind.matchPicture => 'Which letter matches this picture?',
          GameKind.guessWord => 'Guess the word!',
          GameKind.missingLetter => 'Which letter is missing?',
          GameKind.puzzle => 'Tap the letters in order!',
        };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${kind.emoji} ${bn ? kind.titleBn : kind.title}'),
      ),
      body: Stack(
        children: [
          KidBackground(child: finished ? _finishView() : _roundView()),
          if (finished) const Positioned.fill(child: Celebration()),
        ],
      ),
    );
  }

  Widget _finishView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Bounce(child: Text('🏆', style: TextStyle(fontSize: 100))),
            const SizedBox(height: 16),
            Text(
              bn
                  ? 'তুমি পেয়েছো $correctCount / $totalRounds!'
                  : 'You got $correctCount / $totalRounds!',
              key: const Key('game_result'),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w900,
                color: AppColors.text,
              ),
            ),
            Text(
              bn
                  ? 'তুমি $correctCountটা star পেয়েছো ⭐'
                  : 'You earned $correctCount stars ⭐',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 28),
            BigButton(
              label: bn ? 'আবার খেলো' : 'Play Again',
              emoji: '🔁',
              color: AppColors.green,
              buttonKey: const Key('game_again'),
              onTap: _playAgain,
            ),
            BigButton(
              label: bn ? 'হোম' : 'Home',
              emoji: '🏠',
              color: AppColors.primary,
              buttonKey: const Key('game_home'),
              onTap: () => Get.offAllNamed(AppRoutes.home),
            ),
          ],
        ),
      ),
    );
  }

  Widget _roundView() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          '${bn ? 'রাউন্ড' : 'Round'} ${round + 1} / $totalRounds   ⭐ $correctCount',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _prompt,
          key: const Key('game_prompt'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 18),
        _bigDisplay(),
        const SizedBox(height: 22),
        _options(),
        const SizedBox(height: 16),
        if (feedback != null) ...[
          Text(
            feedback!,
            key: const Key('game_feedback'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: lastCorrect == true ? AppColors.green : AppColors.red,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const Key('game_next'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            onPressed: _next,
            child: Text(
              round + 1 >= totalRounds
                  ? (bn ? 'ফলাফল দেখো 🏆' : 'See Result 🏆')
                  : (bn ? 'পরের ➜' : 'Next ➜'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ],
    );
  }

  Widget _bigDisplay() {
    Widget content;
    switch (kind) {
      case GameKind.findLetter:
        content = Text(
          answerItem.letter,
          style: const TextStyle(
            fontSize: 90,
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
          ),
        );
      case GameKind.matchPicture:
      case GameKind.guessWord:
        content = Bounce(
          child: Text(answerItem.emoji, style: const TextStyle(fontSize: 100)),
        );
      case GameKind.missingLetter:
        content = Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final s in sequence)
              Container(
                margin: const EdgeInsets.all(5),
                width: 62,
                height: 72,
                decoration: BoxDecoration(
                  color: s == null ? AppColors.secondary : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primary, width: 3),
                ),
                alignment: Alignment.center,
                child: Text(
                  s ?? '?',
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
              ),
          ],
        );
      case GameKind.puzzle:
        content = Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < puzzleOrder.length; i++)
              Container(
                margin: const EdgeInsets.all(5),
                width: 62,
                height: 72,
                decoration: BoxDecoration(
                  color: i < puzzlePicked.length
                      ? AppColors.green
                      : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primary, width: 3),
                ),
                alignment: Alignment.center,
                child: Text(
                  i < puzzlePicked.length ? puzzlePicked[i] : '?',
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    color: i < puzzlePicked.length
                        ? Colors.white
                        : AppColors.text,
                  ),
                ),
              ),
          ],
        );
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
      ),
      alignment: Alignment.center,
      child: content,
    );
  }

  Widget _optionButton(String label, bool correct, {double fontSize = 30}) {
    final isSelected = selected == label;
    Color bg = Colors.white;
    if (isSelected && lastCorrect != null) {
      bg = lastCorrect! ? AppColors.green : AppColors.red;
    }
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(24),
      elevation: 3,
      child: InkWell(
        key: Key('option_$label'),
        borderRadius: BorderRadius.circular(24),
        onTap: () => _answer(correct, label),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              color: isSelected && lastCorrect != null
                  ? Colors.white
                  : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }

  Widget _options() {
    switch (kind) {
      case GameKind.findLetter:
      case GameKind.matchPicture:
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.5,
          children: [
            for (final o in itemOptions)
              _optionButton(
                o.letter,
                o.letter == answerItem.letter,
                fontSize: 44,
              ),
          ],
        );
      case GameKind.guessWord:
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.7,
          children: [
            for (final o in itemOptions)
              _optionButton(
                o.word,
                o.word == answerItem.word,
                fontSize: bn ? 22 : 24,
              ),
          ],
        );
      case GameKind.missingLetter:
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.5,
          children: [
            for (final l in letterOptions)
              _optionButton(l, l == missing, fontSize: 44),
          ],
        );
      case GameKind.puzzle:
        return Wrap(
          alignment: WrapAlignment.center,
          spacing: 14,
          runSpacing: 14,
          children: [
            for (final l in puzzleShuffled)
              SizedBox(
                width: 76,
                child: Opacity(
                  opacity: puzzlePicked.contains(l) ? 0.35 : 1,
                  child: Material(
                    color: AppColors.forIndex(l.codeUnitAt(0)),
                    borderRadius: BorderRadius.circular(22),
                    elevation: 3,
                    child: InkWell(
                      key: Key('puzzle_$l'),
                      borderRadius: BorderRadius.circular(22),
                      onTap: () => _puzzleTap(l),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        alignment: Alignment.center,
                        child: Text(
                          l,
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
    }
  }

  void _puzzleTap(String letter) {
    if (lastCorrect != null || puzzlePicked.contains(letter)) return;
    final audio = Get.find<AudioService>();
    final expected = puzzleOrder[puzzlePicked.length];
    if (letter == expected) {
      audio.click();
      setState(() => puzzlePicked.add(letter));
      if (puzzlePicked.length == puzzleOrder.length) {
        _answer(true, letter);
      }
    } else {
      audio.wrong();
      setState(() {
        feedback = bn
            ? 'ওহো! এরপর $expected আসবে 💪'
            : 'Oops! $expected comes next 💪';
      });
    }
  }
}
