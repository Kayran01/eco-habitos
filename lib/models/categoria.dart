// =============================================================
// models/categoria.dart
// As categorias de hábito sustentável do nosso app e o impacto
// estimado de cada uma. É daqui que sai o DIFERENCIAL CRIATIVO:
// cada hábito concluído "vale" uma quantidade de economia.
// =============================================================

import 'package:flutter/material.dart';

// enum = lista fechada de opções. Preferimos isso a usar texto solto
// ("agua", "Agua", "água"...), porque evita erro de digitação.
enum Categoria { agua, energia, lixo, transporte }

// extension = "pendura" informações extras no enum, sem precisar criar
// uma classe separada. Assim cada categoria sabe seu nome, ícone, cor
// e quanto economiza.
extension CategoriaInfo on Categoria {
  // Nome que aparece para o usuário.
  String get nome {
    switch (this) {
      case Categoria.agua:
        return 'Água';
      case Categoria.energia:
        return 'Energia';
      case Categoria.lixo:
        return 'Lixo e reciclagem';
      case Categoria.transporte:
        return 'Transporte';
    }
  }

  IconData get icone {
    switch (this) {
      case Categoria.agua:
        return Icons.water_drop;
      case Categoria.energia:
        return Icons.bolt;
      case Categoria.lixo:
        return Icons.recycling;
      case Categoria.transporte:
        return Icons.directions_bike;
    }
  }

  Color get cor {
    switch (this) {
      case Categoria.agua:
        return Colors.blue;
      case Categoria.energia:
        return Colors.orange;
      case Categoria.lixo:
        return Colors.teal;
      case Categoria.transporte:
        return Colors.brown;
    }
  }

  // Impacto ESTIMADO de cumprir o hábito uma vez. São valores
  // aproximados, usados só para dar uma ideia de grandeza (não são
  // medições exatas). Dá para ajustar aqui, num lugar só.
  double get impacto {
    switch (this) {
      case Categoria.agua:
        return 15; // litros (ex.: banho mais curto, torneira fechada)
      case Categoria.energia:
        return 0.4; // kWh (ex.: apagar luzes, desligar da tomada)
      case Categoria.lixo:
        return 0.5; // kg de resíduo que deixa de ir para o lixo comum
      case Categoria.transporte:
        return 1.5; // kg de CO2 evitados (ex.: ir a pé, de bike ou carona)
    }
  }

  // Unidade curta, usada nos totais (ex.: "45 L").
  String get unidade {
    switch (this) {
      case Categoria.agua:
        return 'L';
      case Categoria.energia:
        return 'kWh';
      case Categoria.lixo:
        return 'kg';
      case Categoria.transporte:
        return 'kg de CO₂';
    }
  }

  // Frase completa, usada na segunda tela para explicar o impacto.
  String get descricaoImpacto {
    switch (this) {
      case Categoria.agua:
        return 'litros de água economizados';
      case Categoria.energia:
        return 'kWh de energia economizados';
      case Categoria.lixo:
        return 'kg de lixo reciclado';
      case Categoria.transporte:
        return 'kg de CO₂ evitados';
    }
  }
}

// Mostra números sem casa decimal quando for inteiro (15, e não 15.0)
// e com vírgula quando não for (0,4), do jeito brasileiro.
String formatarNumero(double valor) {
  if (valor == valor.roundToDouble()) {
    return valor.toInt().toString();
  }
  return valor.toStringAsFixed(1).replaceAll('.', ',');
}
