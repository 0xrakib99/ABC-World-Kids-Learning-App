import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../controllers/progress_controller.dart';
import '../data/data_sources/alphabet_data.dart';
import '../data/models/alphabet_model.dart';
import '../services/audio_service.dart';
import '../widgets/common_widgets.dart';

class AlphabetScreen extends StatelessWidget {
  const AlphabetScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final progress = Get.find<ProgressController>();
    final audio = Get.find<AudioService>();
    return Obx(() {
      final lang = progress.language.value;
      final items = itemsFor(lang);
      return Scaffold(
        appBar: AppBar(
          title: Text(
            lang.isArabic
                ? 'আরবি হরফ শিখি 🌙'
                : lang.isBangla
                ? 'বর্ণমালা শিখি অ'
                : 'Learn ABC 🔤',
          ),
        ),
        body: KidBackground(
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: LanguageChoiceRow(keyPrefix: 'grid_lang'),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: items.length,
                  itemBuilder: (_, i) {
                    final item = items[i];
                    final color = AppColors.forIndex(i);
                    return Material(
                      color: color,
                      borderRadius: BorderRadius.circular(26),
                      elevation: 4,
                      shadowColor: color.withValues(alpha: 0.45),
                      child: InkWell(
                        key: Key('letter_card_${item.letter}'),
                        borderRadius: BorderRadius.circular(26),
                        onTap: () {
                          audio.click();
                          Get.toNamed(AppRoutes.letter, arguments: i);
                        },
                        child: Stack(
                          children: [
                            Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      item.displayFor(lang),
                                      style: TextStyle(
                                        fontSize: lang.isEnglish ? 34 : 44,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      item.emoji,
                                      style: const TextStyle(fontSize: 34),
                                    ),
                                    Text(
                                      item.word,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Obx(() {
                              final done = progress
                                  .learnedFor(lang)
                                  .contains(item.letter);
                              if (!done) return const SizedBox.shrink();
                              return const Positioned(
                                right: 6,
                                top: 6,
                                child: Text(
                                  '⭐',
                                  style: TextStyle(fontSize: 20),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class LetterDetailsScreen extends StatefulWidget {
  const LetterDetailsScreen({super.key});
  @override
  State<LetterDetailsScreen> createState() => _LetterDetailsState();
}

class _LetterDetailsState extends State<LetterDetailsScreen> {
  late int _index;
  bool _celebrate = false;

  LearnLanguage get lang => Get.find<ProgressController>().language.value;
  List<AlphabetItem> get items => itemsFor(lang);
  bool get bn => lang.banglaUi;

  @override
  void initState() {
    super.initState();
    _index = (Get.arguments as int?) ?? 0;
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakAll());
  }

  void _speakAll() {
    final item = items[_index];
    Get.find<AudioService>().speak(
      item.spokenFor(lang),
      locale: lang.ttsLocale,
    );
  }

  void _move(int delta) {
    setState(() {
      _index = (_index + delta) % items.length;
      if (_index < 0) _index += items.length;
      _celebrate = false;
    });
    Get.find<AudioService>().click();
    _speakAll();
  }

  void _learned() {
    final item = items[_index];
    final progress = Get.find<ProgressController>();
    final audio = Get.find<AudioService>();
    final isNew = progress.markLearned(item.letter, lang);
    if (isNew) {
      audio.star();
      setState(() => _celebrate = true);
      Get.snackbar(
        bn ? 'দারুণ! 🎉' : 'Great job! 🎉',
        bn
            ? 'তুমি ${item.letter} শিখেছো, একটা star পেয়েছো ⭐'
            : 'You learned ${item.letter} and earned a star ⭐',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } else {
      audio.correct();
      Get.snackbar(
        bn ? 'বাহ! 👍' : 'Well done! 👍',
        bn ? 'তুমি ${item.letter} জানো' : 'You already know ${item.letter}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = items[_index];
    final color = AppColors.forIndex(_index);
    final audio = Get.find<AudioService>();
    final progress = Get.find<ProgressController>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          lang.isArabic
              ? 'হরফ ${item.letter} (${item.name})'
              : bn
              ? 'বর্ণ ${item.letter}'
              : 'Letter ${item.letter}',
        ),
      ),
      body: Stack(
        children: [
          KidBackground(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                GestureDetector(
                  key: const Key('letter_big_tap'),
                  onTap: _speakAll,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(36),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.45),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Bounce(
                          child: Text(
                            item.displayFor(lang),
                            style: TextStyle(
                              fontSize: bn ? 110 : 96,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Bounce(
                          amount: 6,
                          child: Text(
                            item.emoji,
                            style: const TextStyle(fontSize: 90),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.word,
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        if (lang.isArabic)
                          Text(
                            '${item.name} • ${item.meaning}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        Text(
                          lang.isArabic
                              ? '${item.letter} (${item.name}) — ${item.word} মানে ${item.meaning}'
                              : bn
                              ? '${item.letter}-তে ${item.word}'
                              : '${item.letter} is for ${item.word}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('speak_letter'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: () => audio.speak(
                          item.letterSpokenFor(lang),
                          locale: lang.ttsLocale,
                        ),
                        icon: const Icon(Icons.volume_up_rounded),
                        label: FittedBox(
                          child: Text(
                            lang.isArabic
                                ? 'হরফ 🔊'
                                : bn
                                ? 'বর্ণ 🔊'
                                : 'Letter 🔊',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('speak_word'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.blue,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: () =>
                            audio.speak(item.word, locale: lang.ttsLocale),
                        icon: const Icon(Icons.volume_up_rounded),
                        label: FittedBox(
                          child: Text(
                            bn ? 'শব্দ 🔊' : 'Word 🔊',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton.filled(
                      key: const Key('speak_repeat'),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.secondary,
                        foregroundColor: AppColors.text,
                      ),
                      iconSize: 30,
                      onPressed: _speakAll,
                      icon: const Icon(Icons.replay_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Obx(
                  () => Text(
                    audio.ttsStatus.value,
                    key: const Key('tts_status'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 15, color: AppColors.text),
                  ),
                ),
                const SizedBox(height: 14),
                Obx(() {
                  final done = progress.learnedFor(lang).contains(item.letter);
                  return FilledButton(
                    key: const Key('mark_learned'),
                    style: FilledButton.styleFrom(
                      backgroundColor: done
                          ? AppColors.green
                          : AppColors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                    ),
                    onPressed: _learned,
                    child: Text(
                      bn
                          ? (done ? 'আমি জানি ⭐' : 'শিখেছি! ⭐')
                          : (done ? 'I Know This Letter ⭐' : 'I Learned It! ⭐'),
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FilledButton.icon(
                        key: const Key('letter_prev'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.pink,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: () => _move(-1),
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: FittedBox(
                          child: Text(
                            bn ? 'পিছনে' : 'Back',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      '${_index + 1} / ${items.length}',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    Flexible(
                      child: FilledButton.icon(
                        key: const Key('letter_next'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.green,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        onPressed: () => _move(1),
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: FittedBox(
                          child: Text(
                            bn ? 'পরের' : 'Next',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_celebrate) const Positioned.fill(child: Celebration()),
        ],
      ),
    );
  }
}
