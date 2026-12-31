class QuizQuestion {
  final String prompt;
  final String bigText;
  final List<String> options;
  final String answer;
  const QuizQuestion(this.prompt, this.bigText, this.options, this.answer);
  bool isCorrect(String choice) => choice == answer;
}
