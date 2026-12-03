// =============================================================
// main.dart
// Ponto de entrada do EcoHábitos. O Dart sempre começa pela
// função main(), então é aqui que o app "liga".
// =============================================================

import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  // runApp coloca o nosso widget raiz na tela.
  runApp(const MeuApp());
}

// Widget raiz, sem estado: só define o tema (verde, combinando com o
// assunto do app) e qual é a primeira tela.
class MeuApp extends StatelessWidget {
  const MeuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EcoHábitos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green, useMaterial3: true),
      home: const HomeScreen(), // a tela principal, com a lista de hábitos
    );
  }
}
