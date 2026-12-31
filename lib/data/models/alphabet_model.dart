enum LearnLanguage { english, bangla, arabic }

extension LearnLanguageInfo on LearnLanguage {
  bool get isBangla => this == LearnLanguage.bangla;
  bool get isArabic => this == LearnLanguage.arabic;
  bool get isEnglish => this == LearnLanguage.english;

  /// UI ভাষা: বাংলা ও আরবি শেখার সময় বাংলা UI, English-এ English UI।
  bool get banglaUi => !isEnglish;
  String get ttsLocale => switch (this) {
    LearnLanguage.bangla => 'bn-BD',
    LearnLanguage.arabic => 'ar-SA',
    LearnLanguage.english => 'en-US',
  };
}

/// Saved choice থাকলে সেটাই; না থাকলে default বাংলা —
/// যাতে app খুললেই বাংলা বর্ণমালা চোখে পড়ে (v2 phone report)।
LearnLanguage languageFromStorage(String? value) => switch (value) {
  'english' => LearnLanguage.english,
  'arabic' => LearnLanguage.arabic,
  _ => LearnLanguage.bangla,
};

class AlphabetItem {
  final String letter;
  final String word;
  final String emoji;

  /// হরফের নাম বাংলায় (আরবি: আলিফ, বা, তা…)।
  final String name;

  /// Word-এর বাংলা অর্থ (আরবি word-এর জন্য)।
  final String meaning;

  /// হরফের নিজের ভাষায় নাম (আরবি: ألف) — TTS-এ বলা হয়।
  final String nativeName;
  const AlphabetItem(
    this.letter,
    this.word,
    this.emoji, {
    this.name = '',
    this.meaning = '',
    this.nativeName = '',
  });
  String get lower => letter.toLowerCase();
  String get spoken => '$letter. $letter is for $word';
  String spokenFor(LearnLanguage language) => switch (language) {
    LearnLanguage.bangla => '$letter। $letter-তে $word',
    LearnLanguage.arabic => '$nativeName. $word',
    LearnLanguage.english => spoken,
  };

  /// Letter button চাপলে যা বলবে (আরবিতে হরফের নাম)।
  String letterSpokenFor(LearnLanguage language) =>
      language.isArabic ? nativeName : letter;
  String displayFor(LearnLanguage language) =>
      language.isEnglish ? '$letter $lower' : letter;
}
