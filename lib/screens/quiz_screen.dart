import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../controllers/progress_controller.dart';
import '../data/game_logic.dart';
import '../data/models/alphabet_model.dart';
import '../data/models/quiz_model.dart';
import '../services/audio_service.dart';
import '../widgets/common_widgets.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});
  @override
  State<QuizScreen> createState() => _QuizState();
}

class _QuizState extends State<QuizScreen> {
  late List<QuizQuestion> questions;
  late final LearnLanguage lang;
  bool get bn => lang.banglaUi;
  int index = 0;
  int score = 0;
  String? selected;
  bool finished = false;
  bool _recorded = false;

  @override
  void initState() {
    super.initState();
    lang = Get.find<ProgressController>().language.value;
    questions = GameLogic(null, lang).quiz(count: 10);
  }

  QuizQuestion get q => questions[index];

  void _answer(String choice) {
    if (selected != null) return;
    final audio = Get.find<AudioService>();
    final correct = q.isCorrect(choice);
    setState(() {
      selected = choice;
      if (correct) score++;
    });
    if (correct) {
      audio.correct();
    } else {
      audio.wrong();
    }
  }

  void _next() {
    Get.find<AudioService>().click();
    setState(() {
      if (index + 1 >= questions.length) {
        finished = true;
        if (!_recorded) {
          _recorded = true;
          Get.find<ProgressController>().recordQuiz(score, questions.length);
          Get.find<AudioService>().star();
        }
      } else {
        index++;
        selected = null;
      }
    });
  }

  void _again() {
    setState(() {
      questions = GameLogic(null, lang).quiz(count: 10);
      index = 0;
      score = 0;
      selected = null;
      finished = false;
      _recorded = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(bn ? 'কুইজ ❓' : 'Quiz ❓')),
      body: Stack(
        children: [
          KidBackground(child: finished ? _result() : _question()),
          if (finished) const Positioned.fill(child: Celebration()),
        ],
      ),
    );
  }

  Widget _result() {
    final progress = Get.find<ProgressController>();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Bounce(child: Text('🎉', style: TextStyle(fontSize: 100))),
            const SizedBox(height: 14),
            Text(
              bn
                  ? 'তোমার স্কোর: $score / ${questions.length}'
                  : 'Your Score: $score / ${questions.length}',
              key: const Key('quiz_result'),
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: AppColors.text,
              ),
            ),
            Text(
              bn ? 'তুমি $scoreটা star পেয়েছো ⭐' : 'You earned $score stars ⭐',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
            Obx(
              () => Text(
                bn
                    ? 'সেরা স্কোর: ${progress.quizBest.value}'
                    : 'Best score: ${progress.quizBest.value}',
                style: const TextStyle(fontSize: 19, color: AppColors.text),
              ),
            ),
            const SizedBox(height: 26),
            BigButton(
              label: bn ? 'আবার খেলো' : 'Play Again',
              emoji: '🔁',
              color: AppColors.green,
              buttonKey: const Key('quiz_again'),
              onTap: _again,
            ),
            BigButton(
              label: bn ? 'হোম' : 'Home',
              emoji: '🏠',
              color: AppColors.primary,
              buttonKey: const Key('quiz_home'),
              onTap: () => Get.offAllNamed(AppRoutes.home),
            ),
          ],
        ),
      ),
    );
  }

  Widget _question() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                '${bn ? 'প্রশ্ন' : 'Question'} ${index + 1} / ${questions.length}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ),
            Text(
              '⭐ $score',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: (index + 1) / questions.length,
            minHeight: 16,
            backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            color: AppColors.orange,
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 26),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
          ),
          child: Column(
            children: [
              Text(
                q.bigText,
                style: const TextStyle(
                  fontSize: 84,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                q.prompt,
                key: const Key('quiz_prompt'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.6,
          children: [
            for (final option in q.options)
              Material(
                color: selected == null
                    ? Colors.white
                    : option == q.answer
                    ? AppColors.green
                    : option == selected
                    ? AppColors.red
                    : Colors.white,
                borderRadius: BorderRadius.circular(24),
                elevation: 3,
                child: InkWell(
                  key: Key('quiz_option_$option'),
                  borderRadius: BorderRadius.circular(24),
                  onTap: () => _answer(option),
                  child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      option,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: option.length > 2 ? 23 : 40,
                        fontWeight: FontWeight.w900,
                        color:
                            selected != null &&
                                (option == q.answer || option == selected)
                            ? Colors.white
                            : AppColors.text,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (selected != null) ...[
          Text(
            q.isCorrect(selected!)
                ? (bn ? 'ঠিক হয়েছে! 🎉' : 'Correct! 🎉')
                : (bn
                      ? 'উত্তর হলো ${q.answer} 💪'
                      : 'The answer is ${q.answer} 💪'),
            key: const Key('quiz_feedback'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: q.isCorrect(selected!) ? AppColors.green : AppColors.red,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const Key('quiz_next'),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            onPressed: _next,
            child: Text(
              index + 1 >= questions.length
                  ? (bn ? 'ফলাফল দেখো 🏆' : 'See Result 🏆')
                  : (bn ? 'পরের ➜' : 'Next ➜'),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ],
    );
  }
}
