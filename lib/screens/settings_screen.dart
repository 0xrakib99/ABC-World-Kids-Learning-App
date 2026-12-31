import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/constants/app_constants.dart';
import '../app/theme/app_colors.dart';
import '../controllers/progress_controller.dart';
import '../data/models/alphabet_model.dart';
import '../services/audio_service.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = Get.find<ProgressController>();
    final audio = Get.find<AudioService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings ⚙️')),
      body: KidBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '🌐 Choose Language / ভাষা বেছে নাও',
                    key: Key('setting_language_title'),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.text,
                    ),
                  ),
                  SizedBox(height: 12),
                  LanguageChoiceRow(keyPrefix: 'setting_lang'),
                ],
              ),
            ),
            _toggle(
              key: const Key('setting_sound'),
              emoji: '🔊',
              title: 'Sound Effects',
              value: progress.soundOn,
              onChanged: progress.setSound,
            ),
            _toggle(
              key: const Key('setting_music'),
              emoji: '🎵',
              title: 'Background Music',
              value: progress.musicOn,
              onChanged: progress.setMusic,
            ),
            _toggle(
              key: const Key('setting_voice'),
              emoji: '🗣️',
              title: 'Voice Pronunciation',
              value: progress.voiceOn,
              onChanged: progress.setVoice,
            ),
            _toggle(
              key: const Key('setting_animation'),
              emoji: '✨',
              title: 'Animations',
              value: progress.animationOn,
              onChanged: progress.setAnimation,
            ),
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '🐢 Voice Speed',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  Obx(
                    () => Slider(
                      key: const Key('setting_voice_rate'),
                      value: progress.voiceRate.value,
                      min: 0.25,
                      max: 0.75,
                      divisions: 10,
                      activeColor: AppColors.primary,
                      onChanged: progress.setVoiceRate,
                    ),
                  ),
                  FilledButton.icon(
                    key: const Key('setting_test_voice'),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    onPressed: () => progress.language.value.isArabic
                        ? audio.speak('ألف. أسد', locale: 'ar-SA')
                        : progress.bangla
                        ? audio.speak('অ। অ-তে অজগর', locale: 'bn-BD')
                        : audio.speak('A. A is for Apple'),
                    icon: const Icon(Icons.volume_up_rounded),
                    label: const Text(
                      'Test Voice',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Obx(
                    () => Text(
                      audio.ttsStatus.value,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _tile(
              key: const Key('setting_about'),
              emoji: '🌈',
              title: 'About ABC World',
              onTap: () => Get.dialog(
                AlertDialog(
                  title: const Text('ABC World 🌈'),
                  content: const Text(
                    'Learn, Play & Grow!\n\nABC World helps children aged 3-6 learn English ABC '
                    'and বাংলা বর্ণমালা with pictures, voice pronunciation, tracing, games and quizzes.\n\nVersion ${AppConstants.version}',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              ),
            ),
            _tile(
              key: const Key('setting_privacy'),
              emoji: '🔒',
              title: 'Privacy Policy',
              onTap: () => Get.dialog(
                AlertDialog(
                  title: const Text('Privacy Policy 🔒'),
                  content: const SingleChildScrollView(
                    child: Text(
                      'ABC World is made for children aged 3-6.\n\n'
                      '• We do not collect personal information.\n'
                      '• There is no chat or social interaction.\n'
                      '• There are no advertisements.\n'
                      '• There are no external links for children.\n'
                      '• Learning progress, stars and settings are saved only on this device.\n'
                      '• The app works fully offline.',
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              ),
            ),
            _tile(
              key: const Key('setting_reset'),
              emoji: '🗑️',
              title: 'Reset Progress (Parents)',
              onTap: () => Get.dialog(
                AlertDialog(
                  title: const Text('Reset progress?'),
                  content: const Text(
                    'Stars, learned letters, badges and scores will be removed. Settings will stay.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      key: const Key('setting_reset_confirm'),
                      onPressed: () {
                        progress.resetProgress();
                        Get.back();
                        Get.snackbar(
                          'Done',
                          'Progress has been reset',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                      child: const Text('Reset'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'ABC World v${AppConstants.version}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggle({
    required Key key,
    required String emoji,
    required String title,
    required RxBool value,
    required void Function(bool) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Obx(
          () => SwitchListTile(
            key: key,
            title: Text(
              '$emoji $title',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            value: value.value,
            activeThumbColor: AppColors.primary,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Widget _tile({
    required Key key,
    required String emoji,
    required String title,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: key,
          title: Text(
            '$emoji $title',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
            ),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios_rounded,
            color: AppColors.primary,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
