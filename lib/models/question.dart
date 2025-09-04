
enum QuestionStatementType {
  text,
  image,
  video,
  audio,
  // NOTE: Podrían agregarse más tipos en el futuro (ej: file, html, etc.)
}

enum QuestionType {
  text,
  int,
  double,
  bool,
  map,
  // TODO: Evaluar si conviene separar tipos primitivos de tipos complejos.
  //       Ejemplo: `enum QuestionPrimitiveType { text, int, double, bool }`
}

typedef IQuestionInput = Map<String, dynamic>;
// NOTE: Estos typedefs ayudan a dar semántica, pero no limitan realmente el shape del Map.
//       Podría considerarse definir clases/records más estrictos si se busca tipado fuerte.

typedef IQuestionOption = Map<String, dynamic>;
typedef IQuestionFilter = Map<String, dynamic>;
typedef IQuestionSetting = Map<String, dynamic>;
typedef IQuestionRules = Map<String, dynamic>;

// TODO: Convertir este typedef en una clase inmutable con factory constructor
//       para mejorar la validación y autocompletado.
typedef QuestionJSON = ({
  String id,
  String statementType,
  String statementValue,
  String type,
  String variant,
  IQuestionSetting? settings,
  IQuestionRules? rules,
});
