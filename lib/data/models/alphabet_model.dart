enum LearnLanguage { english, bangla }

extension LearnLanguageInfo on LearnLanguage {
  bool get isBangla => this == LearnLanguage.bangla;
  String get ttsLocale => isBangla ? 'bn-BD' : 'en-US';
}

/// Saved choice থাকলে সেটাই; না থাকলে default বাংলা —
/// যাতে app খুললেই বাংলা বর্ণমালা চোখে পড়ে (v2 phone report)।
LearnLanguage languageFromStorage(String? value) =>
    value == 'english' ? LearnLanguage.english : LearnLanguage.bangla;

class AlphabetItem {
  final String letter;
  final String word;
  final String emoji;
  const AlphabetItem(this.letter, this.word, this.emoji);
  String get lower => letter.toLowerCase();
  String get spoken => '$letter. $letter is for $word';
  String spokenFor(LearnLanguage language) =>
      language.isBangla ? '$letter। $letter-তে $word' : spoken;
  String displayFor(LearnLanguage language) =>
      language.isBangla ? letter : '$letter $lower';
}
