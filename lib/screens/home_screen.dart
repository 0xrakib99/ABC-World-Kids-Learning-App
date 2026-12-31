import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/constants/app_constants.dart';
import '../app/routes/app_routes.dart';
import '../app/theme/app_colors.dart';
import '../controllers/progress_controller.dart';
import '../data/models/alphabet_model.dart';
import '../services/audio_service.dart';
import '../widgets/common_widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<AudioService>().startMusic();
    });
  }

  void _go(String route) {
    Get.find<AudioService>().click();
    Get.toNamed(route);
  }

  Widget _languageChoice(
    ProgressController progress,
    LearnLanguage lang,
    String label,
    Key key,
  ) {
    final selected = progress.language.value == lang;
    return Expanded(
      child: Material(
        color: selected ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(24),
        elevation: selected ? 4 : 1,
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            Get.find<AudioService>().click();
            progress.setLanguage(lang);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: selected ? Colors.white : AppColors.text,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = Get.find<ProgressController>();
    return Scaffold(
      body: KidBackground(
        child: Obx(() {
          final lang = progress.language.value;
          final bn = lang.isBangla;
          final learned = progress.learnedFor(lang).length;
          final total = progress.totalForLanguage(lang);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Row(
                children: [
                  StarCounter(onTap: () => _go(AppRoutes.rewards)),
                  const Spacer(),
                  IconButton(
                    key: const Key('home_settings'),
                    iconSize: 36,
                    onPressed: () => _go(AppRoutes.settings),
                    icon: const Icon(
                      Icons.settings_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (i, l)
                      in (bn ? ['অ', 'আ', 'ক'] : ['A', 'B', 'C']).indexed)
                    Bounce(
                      amount: 8,
                      period: Duration(milliseconds: 1000 + i * 200),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        width: 62,
                        height: 62,
                        decoration: BoxDecoration(
                          color: AppColors.forIndex(i),
                          borderRadius: BorderRadius.circular(18),
                        ),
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
                ],
              ),
              const SizedBox(height: 10),
              Text(
                bn ? 'হ্যালো, ছোট্ট তারা! 👋' : 'Hello, Little Star! 👋',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                ),
              ),
              const Text(
                AppConstants.tagline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _languageChoice(
                    progress,
                    LearnLanguage.english,
                    'ABC English',
                    const Key('lang_english'),
                  ),
                  const SizedBox(width: 12),
                  _languageChoice(
                    progress,
                    LearnLanguage.bangla,
                    'অ আ বাংলা',
                    const Key('lang_bangla'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bn
                          ? 'আমার অগ্রগতি: $learned / $total বর্ণ'
                          : 'My Progress: $learned / $total letters',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        value: progress.progressFor(lang),
                        minHeight: 18,
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.15,
                        ),
                        color: AppColors.green,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              BigButton(
                label: bn ? 'বর্ণমালা শিখি' : 'Learn ABC',
                emoji: bn ? 'অ' : '🔤',
                color: AppColors.primary,
                buttonKey: const Key('home_learn'),
                onTap: () => _go(AppRoutes.alphabet),
              ),
              BigButton(
                label: bn ? 'বর্ণ লেখা' : 'Letter Tracing',
                emoji: '✏️',
                color: AppColors.pink,
                buttonKey: const Key('home_tracing'),
                onTap: () => _go(AppRoutes.tracing),
              ),
              BigButton(
                label: bn ? 'শেখার খেলা' : 'Learning Games',
                emoji: '🎮',
                color: AppColors.blue,
                buttonKey: const Key('home_games'),
                onTap: () => _go(AppRoutes.games),
              ),
              BigButton(
                label: bn ? 'কুইজ' : 'Quiz',
                emoji: '❓',
                color: AppColors.green,
                buttonKey: const Key('home_quiz'),
                onTap: () => _go(AppRoutes.quiz),
              ),
              const SizedBox(height: 12),
              const Text(
                'v${AppConstants.version}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.text),
              ),
            ],
          );
        }),
      ),
    );
  }
}
