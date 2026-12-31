class AlphabetItem {
  final String letter;
  final String word;
  final String emoji;
  const AlphabetItem(this.letter, this.word, this.emoji);
  String get lower => letter.toLowerCase();
  String get spoken => '$letter. $letter is for $word';
}
