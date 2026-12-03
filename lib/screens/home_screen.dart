// =============================================================
// screens/home_screen.dart
// A TELA PRINCIPAL do EcoHábitos. Reúne:
//   - a lista de hábitos (adicionar, concluir, remover);
//   - a PERSISTÊNCIA (salvar e carregar no aparelho);
//   - o DIFERENCIAL CRIATIVO: meta de hábitos, impacto estimado e
//     dica do dia;
//   - a navegação para a segunda tela (detalhes do hábito).
// =============================================================

import 'dart:convert'; // jsonEncode e jsonDecode (dados <-> texto)
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // guarda no aparelho
import '../data/dicas.dart';
import '../models/categoria.dart';
import '../models/habito.dart';
import '../widgets/campo_novo_habito.dart';
import '../widgets/habito_item.dart';
import 'detalhe_habito_screen.dart';

// StatefulWidget porque a tela tem dados que mudam (hábitos e meta).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // A lista de hábitos que aparece na tela.
  final List<Habito> _habitos = [];

  // Meta: quantos hábitos queremos concluir. Começa em 5 e o usuário
  // pode mudar com os botões + e -.
  int _meta = 5;

  // true enquanto estamos lendo os dados salvos. Serve para não
  // mostrar "nenhum hábito" por um instante antes de carregar.
  bool _carregando = true;

  // ===========================================================
  // PERSISTÊNCIA - como os dados ficam salvos mesmo fechando o app
  // ===========================================================
  //
  // Usamos o pacote shared_preferences, que guarda pequenos dados no
  // próprio celular. Ele só aceita tipos simples (texto, número,
  // lista de textos), então fizemos assim:
  //
  // SALVAR (métodos _salvar e _salvarMeta):
  //   1. Cada Habito vira um mapa com o toMap().
  //   2. O jsonEncode transforma esse mapa em um texto (JSON).
  //   3. A lista de textos é gravada com setStringList, na chave
  //      'habitos'. A meta é gravada com setInt, na chave 'meta'.
  //   Chamamos o salvar TODA vez que algo muda (adicionar, concluir,
  //   remover, editar), então nada se perde se o app fechar.
  //
  // CARREGAR (método _carregar):
  //   1. O initState roda uma vez, quando a tela abre, e chama o
  //      _carregar.
  //   2. O _carregar lê a lista de textos com getStringList. Se ainda
  //      não existe nada salvo (primeira vez), usamos uma lista vazia.
  //   3. O jsonDecode transforma cada texto de volta em mapa e o
  //      Habito.fromMap reconstrói o hábito.
  //   4. O setState avisa o Flutter para redesenhar a tela já com os
  //      dados. A meta volta com getInt (se não houver, usa 5).

  // initState roda uma única vez, quando a tela é criada.
  // É o lugar certo para carregar o que estava salvo.
  @override
  void initState() {
    super.initState();
    _carregar();
  }

  // Salva a lista de hábitos no aparelho (chave 'habitos').
  Future<void> _salvar() async {
    final prefs = await SharedPreferences.getInstance();
    final textos = _habitos.map((h) => jsonEncode(h.toMap())).toList();
    await prefs.setStringList('habitos', textos);
  }

  // Salva só a meta (chave 'meta'), com setInt porque é um número.
  Future<void> _salvarMeta() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('meta', _meta);
  }

  // Lê tudo o que foi salvo e devolve para a tela.
  Future<void> _carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final textos = prefs.getStringList('habitos') ?? [];

    final lidos = <Habito>[];
    for (final texto in textos) {
      try {
        lidos.add(Habito.fromMap(jsonDecode(texto) as Map<String, dynamic>));
      } catch (_) {
        // Se algum item salvo estiver estragado, pulamos ele para o
        // app abrir normalmente em vez de travar.
      }
    }

    // Se a tela já foi fechada enquanto líamos, não mexemos nela.
    if (!mounted) return;

    setState(() {
      _habitos
        ..clear()
        ..addAll(lidos);
      _meta = prefs.getInt('meta') ?? 5;
      _carregando = false;
    });
  }

  // ===========================================================
  // AÇÕES DA LISTA - cada uma muda o estado (setState) e salva
  // ===========================================================

  void _adicionar(String titulo, Categoria categoria) {
    setState(() {
      // insert(0, ...) coloca o hábito novo no topo da lista.
      _habitos.insert(0, Habito(titulo: titulo, categoria: categoria));
    });
    _salvar();
  }

  void _alternar(Habito h) {
    setState(() => h.alternar()); // marca ou desmarca como concluído
    _salvar();
  }

  void _remover(Habito h) {
    setState(() => _habitos.remove(h));
    _salvar();
  }

  // NAVEGAÇÃO: o push abre a segunda tela e o await espera ela
  // fechar. Quando o usuário salva, o pop devolve o hábito editado
  // e a gente troca o antigo pelo novo na lista.
  Future<void> _editar(Habito h) async {
    final editado = await Navigator.push<Habito>(
      context,
      MaterialPageRoute(builder: (_) => DetalheHabitoScreen(habito: h)),
    );
    if (!mounted) return;
    if (editado != null) {
      final posicao = _habitos.indexOf(h);
      if (posicao == -1) return;
      setState(() => _habitos[posicao] = editado);
      _salvar();
    }
  }

  // Ajustes da meta (sempre salvando). A meta nunca fica abaixo de 1.
  void _diminuirMeta() {
    if (_meta > 1) {
      setState(() => _meta--);
      _salvarMeta();
    }
  }

  void _aumentarMeta() {
    setState(() => _meta++);
    _salvarMeta();
  }

  // ===========================================================
  // DIFERENCIAL CRIATIVO - impacto estimado
  // ===========================================================

  // Soma o impacto de uma categoria: conta quantos hábitos dela estão
  // concluídos e multiplica pelo impacto de cada um.
  double _impactoDe(Categoria c) {
    final feitos =
        _habitos.where((h) => h.concluido && h.categoria == c).length;
    return feitos * c.impacto;
  }

  // Escolhe a dica do dia: usamos o número do dia do ano, então a
  // dica muda todo dia, mas fica a mesma durante o dia inteiro.
  String _dicaDoDia() {
    final hoje = DateTime.now();
    final diaDoAno = hoje.difference(DateTime(hoje.year, 1, 1)).inDays;
    return dicasSustentaveis[diaDoAno % dicasSustentaveis.length];
  }

  // ===========================================================
  // TELA
  // ===========================================================

  // Cartão da dica do dia.
  Widget _cartaoDica() {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.lightbulb_outline),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dica do dia',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(_dicaDoDia()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Cartão da meta, com barra de progresso.
  Widget _cartaoMeta(int concluidos, double progresso) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Meta: $_meta hábitos concluídos',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  icon: const Icon(Icons.remove),
                  tooltip: 'Diminuir meta',
                  onPressed: _diminuirMeta,
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: 'Aumentar meta',
                  onPressed: _aumentarMeta,
                ),
              ],
            ),
            const SizedBox(height: 8),
            // value vai de 0.0 (vazia) a 1.0 (cheia).
            LinearProgressIndicator(value: progresso),
            const SizedBox(height: 8),
            Text('$concluidos de $_meta'),
            // Só aparece quando a meta é atingida (renderização condicional).
            if (concluidos >= _meta)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Meta atingida! Parabéns pelo planeta.',
                    style: TextStyle(
                        color: Colors.green, fontWeight: FontWeight.bold)),
              ),
          ],
        ),
      ),
    );
  }

  // Cartão do impacto estimado: um "chip" por categoria.
  Widget _cartaoImpacto() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Seu impacto estimado',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final c in Categoria.values)
                  Chip(
                    avatar: Icon(c.icone, size: 18, color: c.cor),
                    label: Text('${formatarNumero(_impactoDe(c))} ${c.unidade}'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Calculado com os hábitos concluídos. São valores aproximados.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Quantos hábitos já foram concluídos.
    final concluidos = _habitos.where((h) => h.concluido).length;

    // Progresso é uma fração de 0.0 a 1.0 (concluídos / meta). O clamp
    // impede passar de 1.0 (100%), mesmo se fizermos mais que a meta.
    final progresso =
        _meta == 0 ? 0.0 : (concluidos / _meta).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      appBar: AppBar(title: const Text('EcoHábitos')),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          // Usamos um ListView para a tela inteira rolar junto (cartões
          // e lista). Assim nada fica espremido em celulares pequenos.
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _cartaoDica(),
                const SizedBox(height: 8),
                _cartaoMeta(concluidos, progresso),
                const SizedBox(height: 8),
                _cartaoImpacto(),
                const SizedBox(height: 16),
                CampoNovoHabito(onAdicionar: _adicionar),
                const SizedBox(height: 12),
                Text('Concluídos: $concluidos de ${_habitos.length}'),
                const SizedBox(height: 8),
                if (_habitos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text('Nenhum hábito ainda. Adicione o primeiro!'),
                    ),
                  )
                else
                  for (final h in _habitos)
                    HabitoItem(
                      habito: h,
                      onAlternar: () => _alternar(h),
                      onRemover: () => _remover(h),
                      onEditar: () => _editar(h),
                    ),
              ],
            ),
    );
  }
}
