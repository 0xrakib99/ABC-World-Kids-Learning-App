import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/theme/app_colors.dart';
import '../controllers/progress_controller.dart';
import '../widgets/common_widgets.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final progress = Get.find<ProgressController>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Rewards 🏆')),
      body: KidBackground(
        child: Obx(() {
          final stars = progress.stars.value;
          final learned = progress.learned.length;
          final learnedBn = progress.learnedBn.length;
          final learnedAr = progress.learnedAr.length;
          final badges = progress.badges;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.pink],
                  ),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Column(
                  children: [
                    const Bounce(
                      child: Text('⭐', style: TextStyle(fontSize: 72)),
                    ),
                    Text(
                      '$stars Stars',
                      key: const Key('rewards_stars'),
                      style: const TextStyle(
                        fontSize: 38,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'Letters learned: $learned / 26',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        value: progress.progress,
                        minHeight: 18,
                        backgroundColor: Colors.white.withValues(alpha: 0.35),
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'বর্ণ শেখা: $learnedBn / 50',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        value: learnedBn / 50,
                        minHeight: 18,
                        backgroundColor: Colors.white.withValues(alpha: 0.35),
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'আরবি হরফ শেখা: $learnedAr / 28',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: LinearProgressIndicator(
                        value: learnedAr / 28,
                        minHeight: 18,
                        backgroundColor: Colors.white.withValues(alpha: 0.35),
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Achievement Badges',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 12),
              for (final badge in badges)
                Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: badge.unlocked
                        ? AppColors.secondary.withValues(alpha: 0.5)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Opacity(
                        opacity: badge.unlocked ? 1 : 0.35,
                        child: Text(
                          badge.emoji,
                          style: const TextStyle(fontSize: 44),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              badge.name,
                              style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w900,
                                color: AppColors.text,
                              ),
                            ),
                            Text(
                              badge.how,
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppColors.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        badge.unlocked
                            ? Icons.check_circle_rounded
                            : Icons.lock_rounded,
                        color: badge.unlocked ? AppColors.green : Colors.grey,
                        size: 32,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              const Text(
                'Completed Activities',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 12),
              _activity('🔤 Letters learned', '$learned'),
              _activity('অ বর্ণ শেখা', '$learnedBn'),
              _activity('✏️ Tracing finished', '${progress.tracingDone.value}'),
              _activity('🎮 Games played', '${progress.gamesPlayed.value}'),
              _activity('❓ Quizzes played', '${progress.quizPlayed.value}'),
              _activity(
                '🏆 Best quiz score',
                '${progress.quizBest.value} / 10',
              ),
            ],
          );
        }),
      ),
    );
  }

  Widget _activity(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
