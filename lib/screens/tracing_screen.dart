import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app/theme/app_colors.dart';
import '../controllers/progress_controller.dart';
import '../data/data_sources/alphabet_data.dart';
import '../data/models/alphabet_model.dart';
import '../services/audio_service.dart';
import '../widgets/common_widgets.dart';

class TracingScreen extends StatefulWidget {
  const TracingScreen({super.key});
  @override
  State<TracingScreen> createState() => _TracingState();
}

class _TracingState extends State<TracingScreen> {
  int _index = 0;
  bool _upper = true;
  final List<List<Offset>> _strokes = [];
  List<Offset> _current = [];
  bool _done = false;

  LearnLanguage get lang => Get.find<ProgressController>().language.value;
  List<AlphabetItem> get items => itemsFor(lang);
  bool get bn => lang.banglaUi;

  int get _points => _strokes.fold(0, (a, s) => a + s.length) + _current.length;

  void _reset() {
    setState(() {
      _strokes.clear();
      _current = [];
      _done = false;
    });
  }

  void _checkDone() {
    if (_done || _points < 60) return;
    _done = true;
    final audio = Get.find<AudioService>();
    audio.star();
    audio.speak(
      bn ? 'বাহ! দারুণ লিখেছো!' : 'Great tracing!',
      locale: bn ? 'bn-BD' : lang.ttsLocale,
    );
    Get.find<ProgressController>().recordTracing();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final item = items[_index];
    final letter = bn ? item.letter : (_upper ? item.letter : item.lower);
    final color = AppColors.forIndex(_index);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          lang.isArabic
              ? 'হরফ লেখা ✏️'
              : bn
              ? 'বর্ণ লেখা ✏️'
              : 'Letter Tracing ✏️',
        ),
      ),
      body: Stack(
        children: [
          KidBackground(
            child: Column(
              children: [
                SizedBox(
                  height: 64,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final selected = i == _index;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          key: Key('trace_chip_${items[i].letter}'),
                          label: Text(
                            items[i].letter,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: selected ? Colors.white : AppColors.text,
                            ),
                          ),
                          selected: selected,
                          selectedColor: AppColors.forIndex(i),
                          onSelected: (_) {
                            setState(() => _index = i);
                            _reset();
                          },
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!bn) ...[
                      ChoiceChip(
                        key: const Key('trace_upper'),
                        label: const Text(
                          'ABC',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        selected: _upper,
                        selectedColor: AppColors.secondary,
                        onSelected: (_) {
                          setState(() => _upper = true);
                          _reset();
                        },
                      ),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        key: const Key('trace_lower'),
                        label: const Text(
                          'abc',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        selected: !_upper,
                        selectedColor: AppColors.secondary,
                        onSelected: (_) {
                          setState(() => _upper = false);
                          _reset();
                        },
                      ),
                      const SizedBox(width: 16),
                    ],
                    Text(
                      '${item.emoji} ${item.word}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: color, width: 4),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(28),
                        child: GestureDetector(
                          key: const Key('trace_canvas'),
                          onPanStart: (d) =>
                              setState(() => _current = [d.localPosition]),
                          onPanUpdate: (d) => setState(
                            () => _current = [..._current, d.localPosition],
                          ),
                          onPanEnd: (_) {
                            setState(() {
                              if (_current.isNotEmpty) _strokes.add(_current);
                              _current = [];
                            });
                            _checkDone();
                          },
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: _TracingPainter(
                              letter,
                              color,
                              _strokes,
                              _current,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _done
                      ? (bn
                            ? 'বাহ! ২টা star পেয়েছো ⭐⭐'
                            : 'Amazing! You earned 2 stars ⭐⭐')
                      : (bn
                            ? '$letter বর্ণটি আঙুল দিয়ে লেখো!'
                            : 'Trace the letter $letter with your finger!'),
                  key: const Key('trace_feedback'),
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('trace_clear'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.red,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: () {
                            Get.find<AudioService>().click();
                            _reset();
                          },
                          icon: const Icon(Icons.delete_rounded),
                          label: Text(
                            bn ? 'মুছো' : 'Clear',
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          key: const Key('trace_next'),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.green,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          onPressed: () {
                            setState(
                              () => _index = (_index + 1) % items.length,
                            );
                            _reset();
                          },
                          icon: const Icon(Icons.arrow_forward_rounded),
                          label: Text(
                            lang.isArabic
                                ? 'পরের হরফ'
                                : bn
                                ? 'পরের বর্ণ'
                                : 'Next Letter',
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_done) const Positioned.fill(child: Celebration()),
        ],
      ),
    );
  }
}

class _TracingPainter extends CustomPainter {
  final String letter;
  final Color color;
  final List<List<Offset>> strokes;
  final List<Offset> current;
  _TracingPainter(this.letter, this.color, this.strokes, this.current);

  @override
  void paint(Canvas canvas, Size size) {
    // Dotted guide: big outlined letter, drawn as rows of dots inside it.
    final guide = TextPainter(
      text: TextSpan(
        text: letter,
        style: TextStyle(
          fontSize: size.height * 0.72,
          fontWeight: FontWeight.w900,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = color.withValues(alpha: 0.45),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    guide.paint(
      canvas,
      Offset((size.width - guide.width) / 2, (size.height - guide.height) / 2),
    );

    final dotPaint = Paint()..color = color.withValues(alpha: 0.25);
    for (var x = 24.0; x < size.width; x += 36) {
      for (var y = 24.0; y < size.height; y += 36) {
        canvas.drawCircle(Offset(x, y), 3, dotPaint);
      }
    }

    final pen = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in [...strokes, current]) {
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 7, Paint()..color = AppColors.primary);
      } else if (stroke.length > 1) {
        final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
        for (final p in stroke.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(path, pen);
      }
    }
  }

  @override
  bool shouldRepaint(_TracingPainter old) =>
      old.letter != letter ||
      old.strokes.length != strokes.length ||
      old.current.length != current.length;
}
