
enum QuestionStatementType {
  text,
  image,
  video,
  audio,
}

enum QuestionType {
  text,
  int,
  double,
  bool,
  map,
}

typedef IQuestionInput = Map<String, dynamic>;
typedef IQuestionOption = Map<String, dynamic>;
typedef IQuestionFilter = Map<String, dynamic>;
typedef IQuestionSetting = Map<String, dynamic>;
typedef IQuestionRules = Map<String, dynamic>;

typedef QuestionJSON = ({
  String id,
  String statementType,
  String statementValue,
  String type,
  String variant,
  IQuestionSetting? settings,
  IQuestionRules? rules,
});
