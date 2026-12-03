// =============================================================
// screens/detalhe_habito_screen.dart
// A SEGUNDA TELA. Abre ao tocar em um hábito da lista. Ela recebe o
// hábito, deixa editar título, categoria e situação, mostra o impacto
// estimado e DEVOLVE o hábito editado para a tela anterior.
// =============================================================

import 'package:flutter/material.dart';
import '../models/categoria.dart';
import '../models/habito.dart';

class DetalheHabitoScreen extends StatefulWidget {
  // O hábito chega pelo construtor (a "porta de entrada" da tela).
  final Habito habito;

  const DetalheHabitoScreen({super.key, required this.habito});

  @override
  State<DetalheHabitoScreen> createState() => _DetalheHabitoScreenState();
}

class _DetalheHabitoScreenState extends State<DetalheHabitoScreen> {
  // 'late' = vai receber valor logo em seguida, no initState.
  late final TextEditingController _controller;
  late Categoria _categoria;
  late bool _concluido;

  // Copiamos os dados do hábito para variáveis daqui. Assim, se a
  // pessoa desistir e voltar sem salvar, o hábito original não muda.
  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.habito.titulo);
    _categoria = widget.habito.categoria;
    _concluido = widget.habito.concluido;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _salvar() {
    final titulo = _controller.text.trim();
    if (titulo.isEmpty) {
      // Não deixa salvar um hábito sem nome.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escreva um nome para o hábito.')),
      );
      return;
    }
    // pop FECHA esta tela e DEVOLVE o hábito novo para quem a abriu
    // (a tela principal). Mantemos a data de criação original.
    Navigator.pop(
      context,
      Habito(
        titulo: titulo,
        concluido: _concluido,
        categoria: _categoria,
        criadoEm: widget.habito.criadoEm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do hábito')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Hábito',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Categoria', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          // Wrap joga os chips para a linha de baixo se faltar espaço.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in Categoria.values)
                ChoiceChip(
                  avatar: Icon(c.icone, size: 18, color: c.cor),
                  label: Text(c.nome),
                  selected: _categoria == c,
                  onSelected: (_) => setState(() => _categoria = c),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Hábito concluído'),
            value: _concluido,
            onChanged: (v) => setState(() => _concluido = v),
          ),
          // Cartão do diferencial: explica o impacto da categoria escolhida.
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(_categoria.icone, color: _categoria.cor),
                      const SizedBox(width: 8),
                      const Text('Impacto estimado',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Cada vez que este hábito é cumprido, estimamos '
                    '${formatarNumero(_categoria.impacto)} '
                    '${_categoria.descricaoImpacto}.',
                  ),
                  const SizedBox(height: 8),
                  Text('Criado em ${formatarData(widget.habito.criadoEm)}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _salvar, child: const Text('Salvar')),
        ],
      ),
    );
  }
}
