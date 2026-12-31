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

  void _showLanguagePopup(BuildContext context) {
    Get.find<AudioService>().click();
    Get.dialog(
      AlertDialog(
        key: const Key('language_popup'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text(
          '🌐 Choose Language / ভাষা বেছে নাও',
          key: Key('popup_language_title'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: AppColors.text,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: LanguageChoiceRow(
            keyPrefix: 'popup_lang',
            onSelected: () => Get.back(),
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
          final bn = lang.banglaUi;
          final ar = lang.isArabic;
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
                    key: const Key('home_language'),
                    iconSize: 32,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    tooltip: 'Choose Language / ভাষা বেছে নাও',
                    onPressed: () => _showLanguagePopup(context),
                    icon: const Icon(
                      Icons.language_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    key: const Key('home_settings'),
                    iconSize: 32,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () => _go(AppRoutes.settings),
                    icon: const Icon(
                      Icons.settings_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // বর্তমান ভাষার নাম শুধু দেখানো হয়; ভাষা বদলানো 🌐 popup থেকে।
              Text(
                ar
                    ? '🌙 আরবি হরফ'
                    : bn
                    ? '📖 বাংলা বর্ণমালা'
                    : '🔤 English Alphabet',
                key: const Key('home_current_language'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (i, l)
                      in (ar
                              ? ['ا', 'ب', 'ت']
                              : bn
                              ? ['অ', 'আ', 'ক']
                              : ['A', 'B', 'C'])
                          .indexed)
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
                      ar
                          ? 'আমার অগ্রগতি: $learned / $total হরফ'
                          : bn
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
                label: ar
                    ? 'আরবি হরফ শিখি'
                    : bn
                    ? 'বর্ণমালা শিখি'
                    : 'Learn ABC',
                emoji: ar
                    ? '🌙'
                    : bn
                    ? 'অ'
                    : '🔤',
                color: AppColors.primary,
                buttonKey: const Key('home_learn'),
                onTap: () => _go(AppRoutes.alphabet),
              ),
              BigButton(
                label: ar
                    ? 'হরফ লেখা'
                    : bn
                    ? 'বর্ণ লেখা'
                    : 'Letter Tracing',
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
            ],
          );
        }),
      ),
    );
  }
}
