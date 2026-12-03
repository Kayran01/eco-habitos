// Teste simples: o app abre e mostra a tela principal.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:eco_habitos/main.dart';

void main() {
  testWidgets('abre a tela principal', (tester) async {
    // Simula um aparelho sem nada salvo ainda.
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MeuApp());
    await tester.pumpAndSettle();
    expect(find.text('EcoHábitos'), findsOneWidget);
    expect(find.text('Nenhum hábito ainda. Adicione o primeiro!'),
        findsOneWidget);
  });
}
