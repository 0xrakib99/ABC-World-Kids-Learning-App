import 'dart:io';
import 'dart:math';
import 'package:abc_world/controllers/progress_controller.dart';
import 'package:abc_world/data/data_sources/alphabet_data.dart';
import 'package:abc_world/data/game_logic.dart';
import 'package:abc_world/main.dart';
import 'package:abc_world/services/audio_service.dart';
import 'package:abc_world/services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('abc_world_test');
    AudioService.testMode = true;
    StorageService.testMode = true;
    Hive.init(tempDir.path);
    await Hive.openBox<dynamic>('abc_world');
    await Hive.box<dynamic>('abc_world').clear();
  });

  setUp(() {
    Get.reset();
    StorageService.clearMemory();
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  group('logic', () {
    test('alphabet data has 26 unique letters with words and pictures', () {
      expect(alphabetData.length, 26);
      expect(alphabetData.map((e) => e.letter).toSet().length, 26);
      expect(alphabetData.first.letter, 'A');
      expect(alphabetData.last.letter, 'Z');
      for (final item in alphabetData) {
        expect(item.word, isNotEmpty);
        expect(item.emoji, isNotEmpty);
        expect(item.word.startsWith(item.letter), isTrue, reason: item.word);
      }
    });

    test('game options always contain the answer', () {
      final logic = GameLogic(Random(3));
      for (var i = 0; i < 30; i++) {
        final answer = logic.randomItem();
        final opts = logic.optionsFor(answer);
        expect(opts.length, 4);
        expect(opts.map((e) => e.letter).toSet().length, 4);
        expect(opts.any((e) => e.letter == answer.letter), isTrue);
      }
    });

    test('missing letter sequence hides exactly one consecutive letter', () {
      final logic = GameLogic(Random(5));
      for (var i = 0; i < 30; i++) {
        final m = logic.missingLetter();
        expect(m.sequence.where((e) => e == null).length, 1);
        expect(m.options.contains(m.missing), isTrue);
        final filled = [for (final s in m.sequence) s ?? m.missing];
        for (var j = 1; j < filled.length; j++) {
          expect(filled[j].codeUnitAt(0) - filled[j - 1].codeUnitAt(0), 1);
        }
      }
    });

    test('puzzle order is consecutive and shuffled has same letters', () {
      final logic = GameLogic(Random(9));
      for (var i = 0; i < 30; i++) {
        final p = logic.puzzle();
        for (var j = 1; j < p.order.length; j++) {
          expect(p.order[j].codeUnitAt(0) - p.order[j - 1].codeUnitAt(0), 1);
        }
        expect([...p.shuffled]..sort(), p.order);
      }
    });

    test('quiz has 10 questions and answer is always an option', () {
      final questions = GameLogic(Random(11)).quiz(count: 10);
      expect(questions.length, 10);
      for (final q in questions) {
        expect(q.options.length, 4);
        expect(q.options.contains(q.answer), isTrue);
        expect(q.isCorrect(q.answer), isTrue);
      }
    });
  });

  group('progress', () {
    test('learned letter gives one star only once, badges unlock', () {
      final c = ProgressController(StorageService(), AudioService())..onInit();
      expect(c.markLearned('A'), isTrue);
      expect(c.markLearned('A'), isFalse);
      expect(c.stars.value, 1);
      expect(c.badges.first.unlocked, isTrue);
      expect(c.badges.last.unlocked, isFalse);
      c.recordQuiz(9, 10);
      expect(c.quizBest.value, 9);
      expect(c.badges[2].unlocked, isTrue);
      expect(c.stars.value, 10);
    });

    test('settings persist in Hive', () {
      final c = ProgressController(StorageService(), AudioService())..onInit();
      c.setSound(false);
      c.setVoiceRate(0.3);
      expect(StorageService().get<bool>('sound_on', true), isFalse);
      expect(StorageService().get<double>('voice_rate', 0), 0.3);
    });
  });

  Future<void> flushHive(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 250)),
    );
    await tester.pump();
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ABCWorldApp());
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> toHome(WidgetTester tester) async {
    await pumpApp(tester);
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    // Onboarding first time.
    if (find.byKey(const Key('onboarding_skip')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('onboarding_skip')));
      await settle(tester);
    }
    expect(find.byKey(const Key('home_learn')), findsOneWidget);
  }

  testWidgets('splash -> onboarding -> home, entries once', (tester) async {
    await pumpApp(tester);
    expect(find.text('ABC World'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    expect(find.text('Welcome to ABC World!'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_next')));
    await settle(tester);
    expect(find.text('Learn English Alphabets'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_skip')));
    await settle(tester);
    expect(find.byKey(const Key('home_learn')), findsOneWidget);
    expect(find.byKey(const Key('home_tracing')), findsOneWidget);
    expect(find.byKey(const Key('home_games')), findsOneWidget);
    expect(find.byKey(const Key('home_quiz')), findsOneWidget);
    expect(find.byKey(const Key('home_settings')), findsOneWidget);
    expect(find.byKey(const Key('star_counter')), findsOneWidget);
    expect(find.text('v1.0.0+1', skipOffstage: false), findsOneWidget);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('alphabet grid -> details, next/previous, learn star', (
    tester,
  ) async {
    await toHome(tester);
    await tester.tap(find.byKey(const Key('home_learn')));
    await settle(tester);
    expect(find.byKey(const Key('letter_card_A')), findsOneWidget);
    await tester.tap(find.byKey(const Key('letter_card_A')));
    await settle(tester);
    expect(find.text('Apple'), findsWidgets);
    expect(find.byKey(const Key('speak_letter')), findsOneWidget);
    expect(find.byKey(const Key('speak_word')), findsOneWidget);
    await tester.tap(find.byKey(const Key('speak_repeat')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('mark_learned')));
    await settle(tester);
    expect(Get.find<ProgressController>().learned.contains('A'), isTrue);
    expect(Get.find<ProgressController>().stars.value, greaterThanOrEqualTo(1));
    await tester.pump(const Duration(seconds: 3)); // snackbar out
    await tester.tap(find.byKey(const Key('letter_next')));
    await settle(tester);
    expect(find.text('Ball'), findsWidgets);
    await tester.tap(find.byKey(const Key('letter_prev')));
    await settle(tester);
    expect(find.text('Apple'), findsWidgets);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tracing draw, clear, upper/lower toggle', (tester) async {
    await toHome(tester);
    await tester.tap(find.byKey(const Key('home_tracing')));
    await settle(tester);
    expect(find.byKey(const Key('trace_canvas')), findsOneWidget);
    final canvas = find.byKey(const Key('trace_canvas'));
    final center = tester.getCenter(canvas);
    final gesture = await tester.startGesture(center - const Offset(80, 80));
    for (var i = 0; i < 30; i++) {
      await gesture.moveBy(const Offset(6, 6));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('trace_clear')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('trace_lower')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Trace the letter a'), findsOneWidget);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each game: answer a round and move next', (tester) async {
    await toHome(tester);
    await tester.tap(find.byKey(const Key('home_games')));
    await settle(tester);
    for (final kind in [
      'findLetter',
      'matchPicture',
      'guessWord',
      'missingLetter',
      'puzzle',
    ]) {
      await tester.tap(find.byKey(Key('game_$kind')));
      await settle(tester);
      expect(
        find.byKey(const Key('game_prompt')),
        findsOneWidget,
        reason: kind,
      );
      if (kind == 'puzzle') {
        // Tap displayed letters in alphabetical (= correct) order.
        final keys =
            tester
                .widgetList(
                  find.byWidgetPredicate(
                    (w) => w.key.toString().contains('puzzle_'),
                  ),
                )
                .map(
                  (w) => (w.key as ValueKey<String>).value.replaceFirst(
                    'puzzle_',
                    '',
                  ),
                )
                .toList()
              ..sort();
        for (final letter in keys) {
          await tester.tap(find.byKey(Key('puzzle_$letter')));
          await tester.pump(const Duration(milliseconds: 200));
        }
      } else {
        final options = find.byWidgetPredicate(
          (w) => w.key.toString().contains('option_'),
        );
        expect(options, findsWidgets, reason: kind);
        await tester.tap(options.first);
        await settle(tester);
      }
      expect(
        find.byKey(const Key('game_feedback')),
        findsOneWidget,
        reason: kind,
      );
      await tester.tap(find.byKey(const Key('game_next')));
      await settle(tester);
      expect(find.textContaining('Round 2'), findsOneWidget, reason: kind);
      await tester.pageBack();
      await settle(tester);
    }
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('quiz full flow to result', (tester) async {
    await toHome(tester);
    await tester.tap(find.byKey(const Key('home_quiz')));
    await settle(tester);
    for (var i = 0; i < 10; i++) {
      final options = find.byWidgetPredicate(
        (w) => w.key.toString().contains('quiz_option_'),
      );
      expect(options, findsWidgets);
      await tester.tap(options.first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('quiz_feedback')), findsOneWidget);
      await tester.tap(find.byKey(const Key('quiz_next')));
      await settle(tester);
    }
    expect(find.byKey(const Key('quiz_result')), findsOneWidget);
    expect(Get.find<ProgressController>().quizPlayed.value, 1);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('rewards and settings toggles/dialogs', (tester) async {
    await toHome(tester);
    await tester.tap(find.byKey(const Key('star_counter')));
    await settle(tester);
    expect(find.byKey(const Key('rewards_stars')), findsOneWidget);
    expect(find.text('First Letter Learned'), findsOneWidget);
    expect(find.text('ABC Master'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.byKey(const Key('home_settings')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('setting_sound')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(StorageService().get<bool>('sound_on', true), isFalse);
    await tester.tap(find.byKey(const Key('setting_sound')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('setting_about')));
    await settle(tester);
    expect(find.textContaining('Learn, Play & Grow!'), findsWidgets);
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('setting_privacy')));
    await settle(tester);
    expect(
      find.textContaining('do not collect personal information'),
      findsOneWidget,
    );
    await tester.tap(find.text('OK'));
    await settle(tester);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small screen home has no overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await StorageService().put('onboarding_done', true);
    await tester.pumpWidget(const ABCWorldApp());
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    expect(find.byKey(const Key('home_learn')), findsOneWidget);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });
}
