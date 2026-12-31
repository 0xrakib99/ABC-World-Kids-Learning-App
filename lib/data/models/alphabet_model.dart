enum LearnLanguage { english, bangla }

extension LearnLanguageInfo on LearnLanguage {
  bool get isBangla => this == LearnLanguage.bangla;
  String get ttsLocale => isBangla ? 'bn-BD' : 'en-US';
}

LearnLanguage languageFromStorage(String? value) =>
    value == 'bangla' ? LearnLanguage.bangla : LearnLanguage.english;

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
