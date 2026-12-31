import '../../services/storage_service.dart';

class LearningRepository {
  final StorageService storage;
  LearningRepository(this.storage);

  int get stars => storage.get<int>('stars', 0);
  set stars(int v) => storage.put('stars', v);

  Set<String> get learned => (storage.get<List<dynamic>>(
    'learned',
    const [],
  )).map((e) => '$e').toSet();
  Future<void> saveLearned(Set<String> v) => storage.put('learned', v.toList());

  Set<String> get learnedBn => (storage.get<List<dynamic>>(
    'learned_bn',
    const [],
  )).map((e) => '$e').toSet();
  Future<void> saveLearnedBn(Set<String> v) =>
      storage.put('learned_bn', v.toList());

  Set<String> get learnedAr => (storage.get<List<dynamic>>(
    'learned_ar',
    const [],
  )).map((e) => '$e').toSet();
  Future<void> saveLearnedAr(Set<String> v) =>
      storage.put('learned_ar', v.toList());

  int get quizBest => storage.get<int>('quiz_best', 0);
  int get quizLast => storage.get<int>('quiz_last', 0);
  int get quizPlayed => storage.get<int>('quiz_played', 0);
  int get gamesPlayed => storage.get<int>('games_played', 0);
  int get tracingDone => storage.get<int>('tracing_done', 0);
  bool get onboardingDone => storage.get<bool>('onboarding_done', false);
}
