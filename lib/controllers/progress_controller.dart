import 'package:get/get.dart';
import '../data/data_sources/alphabet_data.dart';
import '../data/models/alphabet_model.dart';
import '../data/repositories/learning_repository.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';

class BadgeInfo {
  final String name;
  final String emoji;
  final String how;
  final bool unlocked;
  const BadgeInfo(this.name, this.emoji, this.how, this.unlocked);
}

class ProgressController extends GetxController {
  final StorageService storage;
  final AudioService audio;
  late final LearningRepository repo;
  ProgressController(this.storage, this.audio) {
    repo = LearningRepository(storage);
  }

  final RxInt stars = 0.obs;
  final RxSet<String> learned = <String>{}.obs;
  final RxSet<String> learnedBn = <String>{}.obs;
  final Rx<LearnLanguage> language = LearnLanguage.english.obs;
  final RxInt quizBest = 0.obs;
  final RxInt quizLast = 0.obs;
  final RxInt quizPlayed = 0.obs;
  final RxInt gamesPlayed = 0.obs;
  final RxInt tracingDone = 0.obs;

  final RxBool soundOn = true.obs;
  final RxBool musicOn = true.obs;
  final RxBool voiceOn = true.obs;
  final RxBool animationOn = true.obs;
  final RxDouble voiceRate = 0.45.obs;

  @override
  void onInit() {
    super.onInit();
    stars.value = repo.stars;
    learned.assignAll(repo.learned);
    learnedBn.assignAll(repo.learnedBn);
    language.value = languageFromStorage(
      storage.get<String>('learn_language', 'english'),
    );
    quizBest.value = repo.quizBest;
    quizLast.value = repo.quizLast;
    quizPlayed.value = repo.quizPlayed;
    gamesPlayed.value = repo.gamesPlayed;
    tracingDone.value = repo.tracingDone;
    soundOn.value = storage.get<bool>('sound_on', true);
    musicOn.value = storage.get<bool>('music_on', true);
    voiceOn.value = storage.get<bool>('voice_on', true);
    animationOn.value = storage.get<bool>('animation_on', true);
    voiceRate.value = storage.get<double>('voice_rate', 0.45);
    _syncAudio();
  }

  void _syncAudio() {
    audio.soundOn = soundOn.value;
    audio.musicOn = musicOn.value;
    audio.voiceOn = voiceOn.value;
    audio.voiceRate = voiceRate.value;
  }

  bool get onboardingDone => repo.onboardingDone;
  Future<void> completeOnboarding() => storage.put('onboarding_done', true);

  double get progress => learned.length / 26;

  bool get bangla => language.value.isBangla;

  void setLanguage(LearnLanguage lang) {
    language.value = lang;
    storage.put('learn_language', lang.name);
  }

  RxSet<String> learnedFor(LearnLanguage lang) =>
      lang.isBangla ? learnedBn : learned;

  int totalForLanguage(LearnLanguage lang) => totalFor(lang);

  double progressFor(LearnLanguage lang) =>
      learnedFor(lang).length / totalFor(lang);

  void addStars(int n) {
    if (n <= 0) return;
    stars.value += n;
    repo.stars = stars.value;
  }

  /// Returns true when this letter was newly learned (star awarded).
  /// English আর বাংলা progress আলাদা, star একসাথে যোগ হয়।
  bool markLearned(String letter, [LearnLanguage? lang]) {
    final target = lang ?? language.value;
    final set = learnedFor(target);
    if (set.contains(letter)) return false;
    set.add(letter);
    if (target.isBangla) {
      repo.saveLearnedBn(set.toSet());
    } else {
      repo.saveLearned(set.toSet());
    }
    addStars(1);
    return true;
  }

  void recordQuiz(int score, int total) {
    quizLast.value = score;
    quizPlayed.value += 1;
    if (score > quizBest.value) quizBest.value = score;
    storage.put('quiz_last', quizLast.value);
    storage.put('quiz_best', quizBest.value);
    storage.put('quiz_played', quizPlayed.value);
    addStars(score);
  }

  void recordGame(int earnedStars) {
    gamesPlayed.value += 1;
    storage.put('games_played', gamesPlayed.value);
    addStars(earnedStars);
  }

  void recordTracing() {
    tracingDone.value += 1;
    storage.put('tracing_done', tracingDone.value);
    addStars(2);
  }

  List<BadgeInfo> get badges => [
    BadgeInfo(
      'First Letter Learned',
      '🌟',
      'Learn your first letter / প্রথম বর্ণ শেখো',
      learned.isNotEmpty || learnedBn.isNotEmpty,
    ),
    BadgeInfo(
      'Alphabet Explorer',
      '🧭',
      'Learn 13 letters or 25 বর্ণ',
      learned.length >= 13 || learnedBn.length >= 25,
    ),
    BadgeInfo(
      'Quiz Champion',
      '🏆',
      'Score 8 or more in a quiz',
      quizBest.value >= 8,
    ),
    BadgeInfo('ABC Master', '👑', 'Learn all 26 letters', learned.length >= 26),
    BadgeInfo(
      'বর্ণমালা মাস্টার',
      '👑',
      'সব ৫০ বর্ণ শেখো',
      learnedBn.length >= 50,
    ),
  ];

  void setSound(bool v) {
    soundOn.value = v;
    storage.put('sound_on', v);
    _syncAudio();
  }

  void setMusic(bool v) {
    musicOn.value = v;
    storage.put('music_on', v);
    _syncAudio();
    audio.applyMusicSetting();
  }

  void setVoice(bool v) {
    voiceOn.value = v;
    storage.put('voice_on', v);
    _syncAudio();
  }

  void setAnimation(bool v) {
    animationOn.value = v;
    storage.put('animation_on', v);
  }

  void setVoiceRate(double v) {
    voiceRate.value = v;
    storage.put('voice_rate', v);
    _syncAudio();
  }

  Future<void> resetProgress() async {
    stars.value = 0;
    learned.clear();
    learnedBn.clear();
    quizBest.value = 0;
    quizLast.value = 0;
    quizPlayed.value = 0;
    gamesPlayed.value = 0;
    tracingDone.value = 0;
    await repo.saveLearned(<String>{});
    await repo.saveLearnedBn(<String>{});
    repo.stars = 0;
    for (final k in [
      'quiz_best',
      'quiz_last',
      'quiz_played',
      'games_played',
      'tracing_done',
    ]) {
      await storage.put(k, 0);
    }
  }
}
