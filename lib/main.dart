import 'package:flutter/material.dart';
import 'screens/my_form.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuestionSelect Demo',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: MyForm(),
    );
  }
}
