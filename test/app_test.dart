import 'dart:io';
import 'dart:math';
import 'package:abc_world/controllers/progress_controller.dart';
import 'package:abc_world/data/data_sources/alphabet_data.dart';
import 'package:abc_world/data/data_sources/arabic_data.dart';
import 'package:abc_world/data/data_sources/bangla_data.dart';
import 'package:abc_world/data/models/alphabet_model.dart';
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
      expect(c.badges[3].unlocked, isFalse); // ABC Master
      expect(c.badges.last.unlocked, isFalse); // বর্ণমালা মাস্টার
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

    test('bangla data has 50 unique letters with words and pictures', () {
      expect(banglaData.length, 50);
      expect(banglaData.map((e) => e.letter).toSet().length, 50);
      expect(banglaData.first.letter, 'অ');
      expect(banglaData[10].letter, 'ঔ'); // স্বরবর্ণ শেষ
      expect(banglaData[11].letter, 'ক'); // ব্যঞ্জনবর্ণ শুরু
      expect(banglaData.last.letter, 'ঁ');
      for (final item in banglaData) {
        expect(item.word, isNotEmpty, reason: item.letter);
        expect(item.emoji, isNotEmpty, reason: item.letter);
      }
      expect(itemsFor(LearnLanguage.bangla).length, 50);
      expect(itemsFor(LearnLanguage.english).length, 26);
    });

    test('bangla game logic: options, missing, puzzle, quiz', () {
      final logic = GameLogic(Random(7), LearnLanguage.bangla);
      for (var i = 0; i < 30; i++) {
        final answer = logic.randomItem();
        final opts = logic.optionsFor(answer);
        expect(opts.length, 4);
        expect(opts.any((e) => e.letter == answer.letter), isTrue);
        final m = logic.missingLetter();
        expect(m.sequence.where((e) => e == null).length, 1);
        expect(m.options.contains(m.missing), isTrue);
        final filled = [for (final x in m.sequence) x ?? m.missing];
        final idx = filled
            .map((l) => banglaData.indexWhere((e) => e.letter == l))
            .toList();
        for (var j = 1; j < idx.length; j++) {
          expect(idx[j] - idx[j - 1], 1);
        }
        final pz = logic.puzzle();
        expect([...pz.shuffled]..sort(), [...pz.order]..sort());
      }
      final questions = logic.quiz(count: 10);
      expect(questions.length, 10);
      for (final q in questions) {
        expect(q.options.length, 4);
        expect(q.options.contains(q.answer), isTrue);
        expect(q.prompt, contains(RegExp(r'[\u0980-\u09FF]')));
      }
    });

    test('language choice and bangla progress persist, v1 data kept', () async {
      // v1-এর data আগে থেকে আছে ধরে নাও
      await StorageService().put('learned', ['A', 'B']);
      await StorageService().put('stars', 5);
      final c = ProgressController(StorageService(), AudioService())..onInit();
      expect(c.learned, containsAll(['A', 'B']));
      expect(c.stars.value, 5);
      // Saved choice না থাকলে default বাংলা (v3: খুললেই বাংলা চোখে পড়বে)
      expect(c.language.value, LearnLanguage.bangla);
      c.setLanguage(LearnLanguage.bangla);
      expect(StorageService().get<String>('learn_language', ''), 'bangla');
      expect(c.markLearned('অ'), isTrue);
      expect(c.markLearned('অ'), isFalse);
      expect(c.learnedBn.contains('অ'), isTrue);
      expect(c.learned.contains('অ'), isFalse);
      expect(c.stars.value, 6); // star একসাথে যোগ
      expect(c.progressFor(LearnLanguage.bangla), closeTo(1 / 50, 0.001));
      expect(c.progressFor(LearnLanguage.english), closeTo(2 / 26, 0.001));
      // নতুন controller-এও পছন্দ ও progress থাকে
      final c2 = ProgressController(StorageService(), AudioService())..onInit();
      expect(c2.language.value, LearnLanguage.bangla);
      expect(c2.learnedBn.contains('অ'), isTrue);
      expect(c2.learned, containsAll(['A', 'B']));
    });

    test('arabic data has 28 letters with name, word, meaning, picture', () {
      expect(arabicData.length, 28);
      expect(arabicData.map((e) => e.letter).toSet().length, 28);
      expect(arabicData.first.letter, 'ا');
      expect(arabicData.first.name, 'আলিফ');
      expect(arabicData.last.letter, 'ي');
      for (final item in arabicData) {
        expect(item.word, isNotEmpty, reason: item.letter);
        expect(item.meaning, isNotEmpty, reason: item.letter);
        expect(item.name, isNotEmpty, reason: item.letter);
        expect(item.nativeName, isNotEmpty, reason: item.letter);
        expect(item.emoji, isNotEmpty, reason: item.letter);
        // أسد শুরু أ দিয়ে (আলিফেরই রূপ), বাকি সব হরফ দিয়েই শুরু।
        expect(
          item.word.startsWith(item.letter) ||
              (item.letter == 'ا' && item.word.startsWith('أ')),
          isTrue,
          reason: item.word,
        );
      }
      expect(itemsFor(LearnLanguage.arabic).length, 28);
      expect(languageFromStorage('arabic'), LearnLanguage.arabic);
      expect(languageFromStorage(null), LearnLanguage.bangla);
    });

    test('arabic game logic: options, missing, puzzle, quiz', () {
      final logic = GameLogic(Random(11), LearnLanguage.arabic);
      for (var i = 0; i < 30; i++) {
        final answer = logic.randomItem();
        final opts = logic.optionsFor(answer);
        expect(opts.length, 4);
        expect(opts.any((e) => e.letter == answer.letter), isTrue);
        final m = logic.missingLetter();
        expect(m.sequence.where((e) => e == null).length, 1);
        expect(m.options.contains(m.missing), isTrue);
        final pz = logic.puzzle();
        expect([...pz.shuffled]..sort(), [...pz.order]..sort());
      }
      final questions = logic.quiz(count: 10);
      expect(questions.length, 10);
      for (final q in questions) {
        expect(q.options.contains(q.answer), isTrue);
      }
    });

    test('arabic progress separate, shared stars, badge, persist', () {
      final c = ProgressController(StorageService(), AudioService())..onInit();
      c.setLanguage(LearnLanguage.arabic);
      expect(StorageService().get<String>('learn_language', ''), 'arabic');
      expect(c.markLearned('ا'), isTrue);
      expect(c.learnedAr.contains('ا'), isTrue);
      expect(c.learnedBn.contains('ا'), isFalse);
      expect(c.progressFor(LearnLanguage.arabic), closeTo(1 / 28, 0.001));
      for (final item in arabicData.skip(1)) {
        c.markLearned(item.letter, LearnLanguage.arabic);
      }
      expect(c.badges.last.unlocked, isTrue); // আরবি মাস্টার
      final c2 = ProgressController(StorageService(), AudioService())..onInit();
      expect(c2.language.value, LearnLanguage.arabic);
      expect(c2.learnedAr.length, 28);
    });

    test('bangla explorer badge unlocks at 25 letters', () {
      final c = ProgressController(StorageService(), AudioService())..onInit();
      for (final item in banglaData.take(25)) {
        c.markLearned(item.letter, LearnLanguage.bangla);
      }
      expect(c.badges[1].unlocked, isTrue);
      expect(c.badges.last.unlocked, isFalse);
      expect(c.stars.value, 25);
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
    await settle(tester);
    // Splash/onboarding off: launch-এই সরাসরি Home।
    expect(find.byKey(const Key('home_learn')), findsOneWidget);
    expect(find.byKey(const Key('onboarding_skip')), findsNothing);
  }

  /// ভাষা বদলানো এখন শুধু Home-এর 🌐 popup থেকে।
  Future<void> chooseLanguage(WidgetTester tester, String lang) async {
    await tester.tap(find.byKey(const Key('home_language')));
    await settle(tester);
    expect(find.byKey(const Key('language_popup')), findsOneWidget);
    expect(find.byKey(const Key('popup_language_title')), findsOneWidget);
    await tester.tap(find.byKey(Key('popup_lang_$lang')));
    await settle(tester);
    // বাছলেই popup বন্ধ হয়ে যাবে।
    expect(find.byKey(const Key('language_popup')), findsNothing);
  }

  Future<void> toHomeEnglish(WidgetTester tester) async {
    await toHome(tester);
    await chooseLanguage(tester, 'english');
    expect(find.text('Learn ABC'), findsOneWidget);
  }

  testWidgets('launch -> সরাসরি home (splash/onboarding off), বাংলা default', (
    tester,
  ) async {
    await pumpApp(tester);
    await settle(tester);
    // কোনো splash/onboarding নয়, প্রথমবারও নয়।
    expect(find.text('Welcome to ABC World!'), findsNothing);
    expect(find.byKey(const Key('onboarding_skip')), findsNothing);
    expect(find.byKey(const Key('onboarding_next')), findsNothing);
    // Default বাংলা: বর্ণমালা button আর বর্তমান ভাষার নাম দেখা যায়।
    expect(find.text('বর্ণমালা শিখি'), findsOneWidget);
    expect(find.byKey(const Key('home_current_language')), findsOneWidget);
    expect(find.text('📖 বাংলা বর্ণমালা'), findsOneWidget);
    // Home-এ 🌐 popup button আছে; option সরাসরি Home-এ নেই।
    expect(find.byKey(const Key('home_language')), findsOneWidget);
    expect(find.byKey(const Key('popup_lang_bangla')), findsNothing);
    expect(find.byKey(const Key('popup_lang_english')), findsNothing);
    expect(find.byKey(const Key('popup_lang_arabic')), findsNothing);
    expect(find.byKey(const Key('home_learn')), findsOneWidget);
    expect(find.byKey(const Key('home_tracing')), findsOneWidget);
    expect(find.byKey(const Key('home_games')), findsOneWidget);
    expect(find.byKey(const Key('home_quiz')), findsOneWidget);
    expect(find.byKey(const Key('home_settings')), findsOneWidget);
    expect(find.byKey(const Key('star_counter')), findsOneWidget);
    // Home-এ version chip/text নেই।
    expect(find.textContaining('v1.0.0', skipOffstage: false), findsNothing);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('alphabet grid -> details, next/previous, learn star', (
    tester,
  ) async {
    await toHomeEnglish(tester);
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
    await toHomeEnglish(tester);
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
    await toHomeEnglish(tester);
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
    await toHomeEnglish(tester);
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
    // Settings-এ Choose Language section নেই — chooser শুধু 🌐 popup-এ।
    expect(find.byKey(const Key('setting_language_title')), findsNothing);
    expect(find.byKey(const Key('popup_lang_bangla')), findsNothing);
    expect(find.byKey(const Key('setting_sound')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('setting_sound')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('setting_sound')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(StorageService().get<bool>('sound_on', true), isFalse);
    await tester.tap(find.byKey(const Key('setting_sound')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.byKey(const Key('setting_about')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('setting_about')));
    await settle(tester);
    expect(find.textContaining('Learn, Play & Grow!'), findsWidgets);
    await tester.tap(find.text('OK'));
    await settle(tester);
    await tester.ensureVisible(find.byKey(const Key('setting_privacy')));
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

  testWidgets('bangla: language switch, grid -> details, next/previous, star', (
    tester,
  ) async {
    await toHome(tester);
    await chooseLanguage(tester, 'bangla');
    expect(find.text('বর্ণমালা শিখি'), findsOneWidget);
    expect(find.textContaining('/ 50 বর্ণ'), findsOneWidget);
    expect(Get.find<ProgressController>().language.value, LearnLanguage.bangla);
    await tester.tap(find.byKey(const Key('home_learn')));
    await settle(tester);
    expect(find.byKey(const Key('letter_card_অ')), findsOneWidget);
    await tester.tap(find.byKey(const Key('letter_card_আ')));
    await settle(tester);
    expect(find.text('আম'), findsWidgets);
    expect(find.text('আ-তে আম'), findsOneWidget);
    await tester.tap(find.byKey(const Key('speak_word')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('mark_learned')));
    await settle(tester);
    expect(Get.find<ProgressController>().learnedBn.contains('আ'), isTrue);
    expect(Get.find<ProgressController>().stars.value, greaterThanOrEqualTo(1));
    await tester.pump(const Duration(seconds: 3)); // snackbar out
    await tester.tap(find.byKey(const Key('letter_next')));
    await settle(tester);
    expect(find.text('ইঁদুর'), findsWidgets);
    await tester.tap(find.byKey(const Key('letter_prev')));
    await settle(tester);
    expect(find.text('আম'), findsWidgets);
    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    // English-এ ফিরলে আগের মতোই (Settings থেকে)
    await chooseLanguage(tester, 'english');
    expect(find.text('Learn ABC'), findsOneWidget);
    expect(find.textContaining('/ 26 letters'), findsOneWidget);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bangla tracing, one game round, full quiz', (tester) async {
    await toHome(tester);
    await chooseLanguage(tester, 'bangla');
    // Tracing
    await tester.tap(find.byKey(const Key('home_tracing')));
    await settle(tester);
    expect(find.byKey(const Key('trace_canvas')), findsOneWidget);
    expect(find.byKey(const Key('trace_upper')), findsNothing);
    expect(find.textContaining('বর্ণটি আঙুল দিয়ে লেখো'), findsOneWidget);
    final center = tester.getCenter(find.byKey(const Key('trace_canvas')));
    final gesture = await tester.startGesture(center - const Offset(80, 80));
    for (var i = 0; i < 30; i++) {
      await gesture.moveBy(const Offset(6, 6));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('trace_clear')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pageBack();
    await settle(tester);
    // Game: Find the Letter বাংলায়
    await tester.tap(find.byKey(const Key('home_games')));
    await settle(tester);
    expect(find.text('বর্ণ খুঁজো'), findsOneWidget);
    await tester.tap(find.byKey(const Key('game_findLetter')));
    await settle(tester);
    expect(find.textContaining('বর্ণটি খুঁজো'), findsOneWidget);
    final options = find.byWidgetPredicate(
      (w) => w.key.toString().contains('option_'),
    );
    expect(options, findsWidgets);
    await tester.tap(options.first);
    await settle(tester);
    expect(find.byKey(const Key('game_feedback')), findsOneWidget);
    await tester.tap(find.byKey(const Key('game_next')));
    await settle(tester);
    expect(find.textContaining('রাউন্ড 2'), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    // Quiz বাংলায় পুরোটা
    await tester.tap(find.byKey(const Key('home_quiz')));
    await settle(tester);
    expect(find.textContaining('প্রশ্ন 1 / 10'), findsOneWidget);
    for (var i = 0; i < 10; i++) {
      final opts = find.byWidgetPredicate(
        (w) => w.key.toString().contains('quiz_option_'),
      );
      expect(opts, findsWidgets);
      await tester.tap(opts.first);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('quiz_feedback')), findsOneWidget);
      await tester.tap(find.byKey(const Key('quiz_next')));
      await settle(tester);
    }
    expect(find.byKey(const Key('quiz_result')), findsOneWidget);
    expect(find.textContaining('তোমার স্কোর'), findsOneWidget);
    expect(Get.find<ProgressController>().quizPlayed.value, 1);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small screen bangla home has no overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await StorageService().put('onboarding_done', true);
    await StorageService().put('learn_language', 'bangla');
    await tester.pumpWidget(const ABCWorldApp());
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    // Home-এ 🌐 popup button ও বর্তমান ভাষার নাম scroll ছাড়াই দেখা যায়।
    expect(find.byKey(const Key('home_language')), findsOneWidget);
    expect(find.byKey(const Key('home_current_language')), findsOneWidget);
    expect(
      tester.getCenter(find.byKey(const Key('home_current_language'))).dy,
      lessThan(568),
    );
    await tester.scrollUntilVisible(find.byKey(const Key('home_learn')), 200);
    expect(find.byKey(const Key('home_learn')), findsOneWidget);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('alphabet screen-এ toggle নেই; popup থেকে বাংলা grid', (
    tester,
  ) async {
    await toHomeEnglish(tester);
    await tester.tap(find.byKey(const Key('home_learn')));
    await settle(tester);
    expect(find.byKey(const Key('letter_card_A')), findsOneWidget);
    // Alphabet screen-এ কোনো language toggle নেই।
    expect(find.byKey(const Key('grid_lang_bangla')), findsNothing);
    expect(find.byKey(const Key('popup_lang_bangla')), findsNothing);
    await tester.pageBack();
    await settle(tester);
    await chooseLanguage(tester, 'bangla');
    // পছন্দ Hive-এ save হয়েছে।
    expect(StorageService().get<String>('learn_language', ''), 'bangla');
    await tester.tap(find.byKey(const Key('home_learn')));
    await settle(tester);
    expect(find.byKey(const Key('letter_card_অ')), findsOneWidget);
    expect(find.text('অজগর'), findsWidgets);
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
    await tester.scrollUntilVisible(find.byKey(const Key('home_learn')), 200);
    expect(find.byKey(const Key('home_learn')), findsOneWidget);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('arabic: 3 language switch, grid -> details, star', (
    tester,
  ) async {
    await toHome(tester);
    expect(find.byKey(const Key('lang_arabic')), findsNothing);
    await chooseLanguage(tester, 'arabic');
    expect(find.text('আরবি হরফ শিখি'), findsOneWidget);
    expect(find.textContaining('/ 28 হরফ'), findsOneWidget);
    expect(Get.find<ProgressController>().language.value, LearnLanguage.arabic);
    await tester.tap(find.byKey(const Key('home_learn')));
    await settle(tester);
    expect(find.byKey(const Key('letter_card_ا')), findsOneWidget);
    await tester.tap(find.byKey(const Key('letter_card_ب')));
    await settle(tester);
    expect(find.text('بطة'), findsWidgets);
    expect(find.textContaining('হাঁস'), findsWidgets);
    await tester.tap(find.byKey(const Key('speak_letter')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('mark_learned')));
    await settle(tester);
    expect(Get.find<ProgressController>().learnedAr.contains('ب'), isTrue);
    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.byKey(const Key('letter_next')));
    await settle(tester);
    expect(find.text('تفاح'), findsWidgets);
    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    await chooseLanguage(tester, 'bangla');
    expect(find.text('বর্ণমালা শিখি'), findsOneWidget);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('arabic tracing, one game round, full quiz', (tester) async {
    await toHome(tester);
    await chooseLanguage(tester, 'arabic');
    await tester.tap(find.byKey(const Key('home_tracing')));
    await settle(tester);
    expect(find.byKey(const Key('trace_canvas')), findsOneWidget);
    expect(find.byKey(const Key('trace_upper')), findsNothing);
    final center = tester.getCenter(find.byKey(const Key('trace_canvas')));
    final gesture = await tester.startGesture(center - const Offset(80, 80));
    for (var i = 0; i < 30; i++) {
      await gesture.moveBy(const Offset(6, 6));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('trace_clear')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.byKey(const Key('home_games')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('game_findLetter')));
    await settle(tester);
    final options = find.byWidgetPredicate(
      (w) => w.key.toString().contains('option_'),
    );
    expect(options, findsWidgets);
    await tester.tap(options.first);
    await settle(tester);
    expect(find.byKey(const Key('game_feedback')), findsOneWidget);
    await tester.pageBack();
    await settle(tester);
    await tester.pageBack();
    await settle(tester);
    await tester.tap(find.byKey(const Key('home_quiz')));
    await settle(tester);
    expect(find.textContaining('প্রশ্ন 1 / 10'), findsOneWidget);
    for (var i = 0; i < 10; i++) {
      final opts = find.byWidgetPredicate(
        (w) => w.key.toString().contains('quiz_option_'),
      );
      await tester.tap(opts.first);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byKey(const Key('quiz_next')));
      await settle(tester);
    }
    expect(find.byKey(const Key('quiz_result')), findsOneWidget);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small screen: 🌐 popup-এ 3 language option, no overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ABCWorldApp());
    await tester.pump(const Duration(seconds: 2));
    await settle(tester);
    expect(find.byKey(const Key('home_language')), findsOneWidget);
    await tester.tap(find.byKey(const Key('home_language')));
    await settle(tester);
    expect(find.byKey(const Key('language_popup')), findsOneWidget);
    for (final k in [
      'popup_lang_bangla',
      'popup_lang_english',
      'popup_lang_arabic',
    ]) {
      expect(find.byKey(Key(k)), findsOneWidget);
      expect(tester.getCenter(find.byKey(Key(k))).dy, lessThan(568));
    }
    await tester.tap(find.byKey(const Key('popup_lang_arabic')));
    await settle(tester);
    expect(find.byKey(const Key('language_popup')), findsNothing);
    expect(Get.find<ProgressController>().language.value, LearnLanguage.arabic);
    expect(StorageService().get<String>('learn_language', ''), 'arabic');
    expect(find.text('🌙 আরবি হরফ'), findsOneWidget);
    await tester.scrollUntilVisible(find.byKey(const Key('home_learn')), 200);
    expect(find.byKey(const Key('home_learn')), findsOneWidget);
    await flushHive(tester);
    expect(tester.takeException(), isNull);
  });
}
