import '../models/alphabet_model.dart';
import 'arabic_data.dart';
import 'bangla_data.dart';

const alphabetData = <AlphabetItem>[
  AlphabetItem('A', 'Apple', '🍎'),
  AlphabetItem('B', 'Ball', '⚽'),
  AlphabetItem('C', 'Cat', '🐱'),
  AlphabetItem('D', 'Dog', '🐶'),
  AlphabetItem('E', 'Elephant', '🐘'),
  AlphabetItem('F', 'Fish', '🐟'),
  AlphabetItem('G', 'Grapes', '🍇'),
  AlphabetItem('H', 'Horse', '🐴'),
  AlphabetItem('I', 'Ice Cream', '🍦'),
  AlphabetItem('J', 'Juice', '🧃'),
  AlphabetItem('K', 'Kite', '🪁'),
  AlphabetItem('L', 'Lion', '🦁'),
  AlphabetItem('M', 'Monkey', '🐵'),
  AlphabetItem('N', 'Nose', '👃'),
  AlphabetItem('O', 'Orange', '🍊'),
  AlphabetItem('P', 'Penguin', '🐧'),
  AlphabetItem('Q', 'Queen', '👸'),
  AlphabetItem('R', 'Rabbit', '🐰'),
  AlphabetItem('S', 'Sun', '☀️'),
  AlphabetItem('T', 'Tiger', '🐯'),
  AlphabetItem('U', 'Umbrella', '☂️'),
  AlphabetItem('V', 'Violin', '🎻'),
  AlphabetItem('W', 'Whale', '🐳'),
  AlphabetItem('X', 'Xylophone', '🎼'),
  AlphabetItem('Y', 'Yo-Yo', '🪀'),
  AlphabetItem('Z', 'Zebra', '🦓'),
];

List<AlphabetItem> itemsFor(LearnLanguage language) => switch (language) {
  LearnLanguage.bangla => banglaData,
  LearnLanguage.arabic => arabicData,
  LearnLanguage.english => alphabetData,
};

int totalFor(LearnLanguage language) => itemsFor(language).length;
