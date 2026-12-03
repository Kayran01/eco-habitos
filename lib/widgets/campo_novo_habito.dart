// =============================================================
// widgets/campo_novo_habito.dart
// O campo onde a pessoa digita o hábito, escolhe a categoria e toca
// em Adicionar. Tem estado porque guarda o texto e a categoria
// escolhida enquanto a pessoa mexe.
// =============================================================

import 'package:flutter/material.dart';
import '../models/categoria.dart';

class CampoNovoHabito extends StatefulWidget {
  // Função que vem da tela principal (callback). Quando o usuário
  // adiciona, este widget só "avisa" a tela principal passando o texto
  // e a categoria; quem guarda e salva é a tela principal.
  final void Function(String titulo, Categoria categoria) onAdicionar;

  const CampoNovoHabito({super.key, required this.onAdicionar});

  @override
  State<CampoNovoHabito> createState() => _CampoNovoHabitoState();
}

class _CampoNovoHabitoState extends State<CampoNovoHabito> {
  // Controla o campo de texto: deixa ler e limpar o que foi digitado.
  final TextEditingController _controller = TextEditingController();

  // Categoria selecionada no menu. Começa em água.
  Categoria _categoria = Categoria.agua;

  void _enviar() {
    final texto = _controller.text.trim(); // tira espaços das pontas
    if (texto.isEmpty) return; // não deixa adicionar hábito vazio
    widget.onAdicionar(texto, _categoria); // avisa a tela principal
    _controller.clear(); // limpa o campo para o próximo hábito
  }

  // Libera o controller da memória quando o widget sai da tela.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: _controller,
          decoration: const InputDecoration(
            labelText: 'Novo hábito sustentável',
            hintText: 'Ex.: Tomar banho de 5 minutos',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (_) => _enviar(), // o "enter" do teclado também adiciona
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            // Expanded faz o menu ocupar o espaço que sobra ao lado do botão.
            Expanded(
              child: DropdownButton<Categoria>(
                value: _categoria,
                isExpanded: true,
                onChanged: (c) {
                  if (c != null) setState(() => _categoria = c);
                },
                // Uma opção para cada categoria, com ícone e nome.
                items: [
                  for (final c in Categoria.values)
                    DropdownMenuItem(
                      value: c,
                      child: Row(
                        children: [
                          Icon(c.icone, color: c.cor, size: 20),
                          const SizedBox(width: 8),
                          Text(c.nome),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(onPressed: _enviar, child: const Text('Adicionar')),
          ],
        ),
      ],
    );
  }
}
