# 💰 Money Organize

Aplicativo de organização financeira pessoal feito em **Flutter**, pensado para quem trabalha por conta própria e precisa enxergar, em um só lugar, quanto entra, quanto sai e quanto realmente sobra no mês.

Diferente de um controle de gastos comum, o Money Organize trata **receitas e custos recorrentes** (diários, mensais ou anuais) amortizando cada um para o seu impacto mensal real — incluindo juros — para calcular o **lucro mensal consolidado**.

## ✨ Funcionalidades

- **Receitas e custos** com campos personalizados por item financeiro
- **Recorrência flexível**: lançamentos únicos ou recorrentes em dias, meses ou anos, convertidos para o impacto mensal
- **Cálculo de lucro real**: receita mensal − custo operacional mensal, com valores ajustados por juros
- **Resumo de saúde financeira**: cartões de lucro/prejuízo consolidado, receita total e custos totais
- **Gráfico mensal** de acompanhamento (fl_chart)
- **Itens fixos**: tela dedicada aos lançamentos recorrentes
- **Backup portátil**: exportação e importação dos dados em JSON, com compartilhamento pelo sistema
- **Bilíngue**: interface em português (pt-BR) e inglês, com troca de idioma no app
- **Offline-first**: dados salvos localmente em SQLite, sem conta e sem servidor

## 🛠️ Tecnologias

- **Flutter / Dart** (Material 3)
- **Provider** para gerenciamento de estado
- **SQLite** (`sqflite`, com `sqflite_common_ffi` para desktop: Linux, Windows e macOS)
- **fl_chart** para os gráficos
- **intl** e localização nativa do Flutter (pt-BR / en)
- **share_plus** e **file_picker** para backup e restauração

## 📂 Estrutura

```
lib/
├── main.dart              # Entrada do app, providers e temas
├── l10n/                  # Traduções (pt-BR e en)
├── managers/              # Estado: despesas e idioma
├── models/                # ExpenseItem e CustomField (regras de recorrência e lucro)
├── screens/               # Principal, detalhe, itens fixos e resumo financeiro
├── services/              # Persistência SQLite (DatabaseHelper)
└── widgets/               # Cartões de resumo e gráfico mensal
```

## 🚀 Como rodar

Pré-requisito: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado.

```bash
git clone https://github.com/GuDevBot/utilities.money_organnize.git
cd utilities.money_organnize
flutter pub get
flutter run
```

## Desenvolvido por Gustavo Brandi Alves
