// =============================================================
// models/habito.dart
// O "molde" de cada hábito sustentável. Guarda os dados e sabe se
// transformar em mapa (para SALVAR) e voltar de um mapa (para
// CARREGAR). Essa conversão é a base da persistência do app.
// =============================================================

import 'categoria.dart';

class Habito {
  // O que a pessoa vai fazer (ex.: "Tomar banho de 5 minutos").
  String titulo;

  // true quando o hábito já foi cumprido.
  bool concluido;

  // Em qual categoria o hábito entra (define o impacto).
  Categoria categoria;

  // Quando o hábito foi criado. Definido uma vez só, por isso final.
  final DateTime criadoEm;

  // Só o título é obrigatório; o resto tem valor padrão.
  Habito({
    required this.titulo,
    this.concluido = false,
    this.categoria = Categoria.agua,
    DateTime? criadoEm,
  }) : criadoEm = criadoEm ?? DateTime.now(); // se não veio data, usa agora

  // Marca ou desmarca (inverte o valor atual).
  void alternar() => concluido = !concluido;

  // SALVAR, passo 1: o shared_preferences não guarda objetos, só
  // texto, números e listas simples. Então primeiro transformamos o
  // hábito em um mapa (chave: valor). A categoria vira o número da
  // posição no enum, e a data vira texto.
  Map<String, dynamic> toMap() => {
        'titulo': titulo,
        'concluido': concluido,
        'categoria': categoria.index,
        'criadoEm': criadoEm.toIso8601String(),
      };

  // CARREGAR, passo 3: o caminho de volta. Pega o mapa lido do
  // aparelho e reconstrói o hábito. Usamos "??" para ter um valor
  // padrão caso algum campo não esteja lá.
  factory Habito.fromMap(Map<String, dynamic> mapa) {
    // Se por algum motivo o número da categoria for inválido, usamos
    // a primeira, para o app não quebrar.
    final indice = (mapa['categoria'] as int?) ?? 0;
    final categoria = indice >= 0 && indice < Categoria.values.length
        ? Categoria.values[indice]
        : Categoria.agua;

    return Habito(
      titulo: mapa['titulo'] as String,
      concluido: (mapa['concluido'] as bool?) ?? false,
      categoria: categoria,
      criadoEm: DateTime.tryParse((mapa['criadoEm'] as String?) ?? ''),
    );
  }
}

// Escreve a data como dd/mm/aaaa (padLeft coloca o zero à esquerda,
// para sair 05/03 e não 5/3).
String formatarData(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '$dia/$mes/${data.year}';
}
