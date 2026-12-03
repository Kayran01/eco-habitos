# EcoHábitos (Flutter)

App de hábitos sustentáveis feito para a OAT de Desenvolvimento Mobile Híbrido.
O usuário monta uma lista de hábitos (água, energia, lixo e reciclagem, transporte),
marca o que cumpriu e vê uma meta com barra de progresso e o impacto estimado.

## O que o app tem

- **Lista**: adicionar, concluir (checkbox) e remover (lixeira) hábitos.
- **Persistência**: hábitos e meta ficam salvos no aparelho (`shared_preferences`).
- **Segunda tela**: tocar em um hábito abre "Detalhes do hábito" (editar nome, categoria e situação).
- **Diferencial criativo**: meta com barra de progresso, impacto estimado por categoria e dica do dia.

## Como rodar

Esta pasta traz só o código (`lib/`, `test/`, `pubspec.yaml`). Gere as pastas de plataforma uma vez:

    flutter create --project-name eco_habitos --platforms android .
    flutter pub get
    flutter run

## Como gerar o APK

    flutter build apk

O arquivo fica em `build/app/outputs/flutter-apk/app-release.apk`.

## Estrutura

    lib/
      main.dart                          ponto de entrada e tema
      data/dicas.dart                    lista da "Dica do dia"
      models/categoria.dart              categorias e impacto estimado
      models/habito.dart                 classe Habito (toMap / fromMap)
      screens/home_screen.dart           tela principal, estado e persistência
      screens/detalhe_habito_screen.dart segunda tela (detalhes/edição)
      widgets/campo_novo_habito.dart     campo de adicionar + categoria
      widgets/habito_item.dart           uma linha da lista
