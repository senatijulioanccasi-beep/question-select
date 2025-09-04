import 'package:flutter/material.dart';
import 'package:question_select/utils/display_text.dart';
import 'package:question_select/widgets/question_select.dart';
import '../models/question.dart';

class MyForm extends StatelessWidget {
  final _formKey = GlobalKey<FormState>();

  // TODO: Podría extraerse a un archivo de mocks o fixtures si se reutiliza en más tests/demos.
  final QuestionJSON companyQuestion = (
    id: "q1",
    statementType: "text",
    statementValue: "Selecciona empresa",
    type: "map",
    variant: "multiple", // cambia a "single" si quieres
    settings: {
      "options": [
        "Google",
        "Facebook",
        "Twitter",
        {"label": "Apple", "value": "apple"},
        {"label": "Oracle", "value": "oracle"},
      ],
      "clearable": true,
    },
    rules: null,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Formulario con QuestionSelect")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  QuestionSelect(
                    selectedItemBuilder: (item) => Text(displayText(item)), 
                    question: companyQuestion,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Debes seleccionar al menos una opción";
                      }
                      return null;
                    },
                    onChanged: (val) => print("Seleccionado: $val"),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    child: const Text("Guardar"),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        print("Formulario válido ✅");
                      }
                    },
                  )
                ],
              ),
            ),
        ),
      ),
    );
  }
}
