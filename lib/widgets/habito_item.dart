// =============================================================
// widgets/habito_item.dart
// Desenha UMA linha da lista (sem estado): checkbox, título,
// categoria com o impacto que o hábito rende e a lixeira.
// Ele não decide nada sozinho: avisa a tela principal pelos toques.
// =============================================================

import 'package:flutter/material.dart';
import '../models/categoria.dart';
import '../models/habito.dart';

class HabitoItem extends StatelessWidget {
  final Habito habito;

  // VoidCallback = função sem parâmetros e sem retorno.
  final VoidCallback onAlternar; // tocar no checkbox (concluir/desmarcar)
  final VoidCallback onRemover; // tocar na lixeira
  final VoidCallback onEditar; // tocar na linha (abre a segunda tela)

  const HabitoItem({
    super.key,
    required this.habito,
    required this.onAlternar,
    required this.onRemover,
    required this.onEditar,
  });

  @override
  Widget build(BuildContext context) {
    final c = habito.categoria;

    return ListTile(
      onTap: onEditar,
      leading: Checkbox(
        value: habito.concluido,
        onChanged: (_) => onAlternar(),
      ),
      title: Text(
        habito.titulo,
        style: TextStyle(
          // Risca o texto quando o hábito já foi cumprido.
          decoration: habito.concluido
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),
      // Embaixo do título: ícone da categoria + quanto esse hábito rende.
      subtitle: Row(
        children: [
          Icon(c.icone, color: c.cor, size: 16),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${c.nome} · +${formatarNumero(c.impacto)} ${c.unidade}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: onRemover,
      ),
    );
  }
}
