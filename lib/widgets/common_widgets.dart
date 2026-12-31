import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/theme/app_colors.dart';
import '../controllers/progress_controller.dart';
import '../data/models/alphabet_model.dart';
import '../services/audio_service.dart';

class Bounce extends StatefulWidget {
  final Widget child;
  final double amount;
  final Duration period;
  const Bounce({
    super.key,
    required this.child,
    this.amount = 8,
    this.period = const Duration(milliseconds: 1400),
  });
  @override
  State<Bounce> createState() => _BounceState();
}

class _BounceState extends State<Bounce> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
  )..repeat(reverse: true);
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = Get.find<ProgressController>();
    return Obx(() {
      final on = progress.animationOn.value;
      if (!on) return widget.child;
      return AnimatedBuilder(
        animation: _c,
        builder: (_, child) => Transform.translate(
          offset: Offset(
            0,
            -widget.amount * Curves.easeInOut.transform(_c.value),
          ),
          child: child,
        ),
        child: widget.child,
      );
    });
  }
}

/// Soft colorful background with floating letters.
class KidBackground extends StatelessWidget {
  final Widget child;
  const KidBackground({super.key, required this.child});
  @override
  Widget build(BuildContext context) {
    const letters = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFFFF3D6),
                  AppColors.background,
                  Color(0xFFEDE7FF),
                ],
              ),
            ),
          ),
        ),
        for (var i = 0; i < letters.length; i++)
          Positioned(
            left: (i % 4) * 95.0 + 8,
            top: (i ~/ 4) * 420.0 + 30 + (i.isEven ? 0 : 60),
            child: Opacity(
              opacity: 0.13,
              child: Text(
                letters[i],
                style: TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.w900,
                  color: AppColors.forIndex(i),
                ),
              ),
            ),
          ),
        SafeArea(child: child),
      ],
    );
  }
}

class BigButton extends StatelessWidget {
  final String label;
  final String emoji;
  final Color color;
  final VoidCallback onTap;
  final Key? buttonKey;
  const BigButton({
    super.key,
    required this.label,
    required this.emoji,
    required this.color,
    required this.onTap,
    this.buttonKey,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(28),
        elevation: 4,
        shadowColor: color.withValues(alpha: 0.45),
        child: InkWell(
          key: buttonKey,
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: Row(
              children: [
                Text(emoji, style: const TextStyle(fontSize: 38)),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StarCounter extends StatelessWidget {
  final VoidCallback? onTap;
  const StarCounter({super.key, this.onTap});
  @override
  Widget build(BuildContext context) {
    final progress = Get.find<ProgressController>();
    return Obx(() {
      final stars = progress.stars.value;
      return Material(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(30),
        child: InkWell(
          key: const Key('star_counter'),
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('⭐', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 6),
                Text(
                  '$stars',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

/// Celebration overlay: falling stars drawn with CustomPainter.
class Celebration extends StatefulWidget {
  const Celebration({super.key});
  @override
  State<Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends State<Celebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = Get.find<ProgressController>();
    if (!progress.animationOn.value) return const SizedBox.shrink();
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => CustomPaint(
          size: MediaQuery.sizeOf(context),
          painter: _StarPainter(_c.value),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  final double t;
  _StarPainter(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    for (var i = 0; i < 40; i++) {
      final x = rnd.nextDouble() * size.width;
      final speed = 0.5 + rnd.nextDouble();
      final y = ((rnd.nextDouble() + t * speed) % 1.0) * size.height;
      final paint = Paint()
        ..color = AppColors.forIndex(i).withValues(alpha: 0.85);
      canvas.drawCircle(Offset(x, y), 5 + rnd.nextDouble() * 6, paint);
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.t != t;
}

/// বড়, স্পষ্ট language choice: অ আ বাংলা / ABC English / ا ب العربية।
/// শুধু Home-এর 🌐 popup-এ থাকে (এক জায়গায়)।
class LanguageChoiceRow extends StatelessWidget {
  final String keyPrefix;
  final VoidCallback? onSelected;
  const LanguageChoiceRow({super.key, this.keyPrefix = 'lang', this.onSelected});

  Widget _choice(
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
        elevation: selected ? 5 : 1,
        child: InkWell(
          key: key,
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            Get.find<AudioService>().click();
            progress.setLanguage(lang);
            onSelected?.call();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.blue,
                width: 3,
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 24,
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
    return Obx(
      () => Row(
        children: [
          _choice(
            progress,
            LearnLanguage.bangla,
            'অ আ বাংলা',
            Key('${keyPrefix}_bangla'),
          ),
          const SizedBox(width: 12),
          _choice(
            progress,
            LearnLanguage.english,
            'ABC English',
            Key('${keyPrefix}_english'),
          ),
          const SizedBox(width: 12),
          _choice(
            progress,
            LearnLanguage.arabic,
            'ا ب العربية',
            Key('${keyPrefix}_arabic'),
          ),
        ],
      ),
    );
  }
}
