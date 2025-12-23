import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Organizador Financeiro'**
  String get appTitle;

  /// No description provided for @myActivities.
  ///
  /// In pt, this message translates to:
  /// **'Minhas Atividades'**
  String get myActivities;

  /// No description provided for @generalPerformance.
  ///
  /// In pt, this message translates to:
  /// **'Performance Geral'**
  String get generalPerformance;

  /// No description provided for @realProfit.
  ///
  /// In pt, this message translates to:
  /// **'LUCRO REAL'**
  String get realProfit;

  /// No description provided for @totalRevenue.
  ///
  /// In pt, this message translates to:
  /// **'Receita Total'**
  String get totalRevenue;

  /// No description provided for @costs.
  ///
  /// In pt, this message translates to:
  /// **'Custos'**
  String get costs;

  /// No description provided for @fixedCosts.
  ///
  /// In pt, this message translates to:
  /// **'Custos Fixos'**
  String get fixedCosts;

  /// No description provided for @expense.
  ///
  /// In pt, this message translates to:
  /// **'Despesa'**
  String get expense;

  /// No description provided for @income.
  ///
  /// In pt, this message translates to:
  /// **'Ganho'**
  String get income;

  /// No description provided for @add.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar'**
  String get add;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Salvar'**
  String get save;

  /// No description provided for @create.
  ///
  /// In pt, this message translates to:
  /// **'Criar'**
  String get create;

  /// No description provided for @name.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get name;

  /// No description provided for @value.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get value;

  /// No description provided for @frequency.
  ///
  /// In pt, this message translates to:
  /// **'Frequência'**
  String get frequency;

  /// No description provided for @days.
  ///
  /// In pt, this message translates to:
  /// **'Dias'**
  String get days;

  /// No description provided for @months.
  ///
  /// In pt, this message translates to:
  /// **'Meses'**
  String get months;

  /// No description provided for @years.
  ///
  /// In pt, this message translates to:
  /// **'Anos'**
  String get years;

  /// No description provided for @newActivity.
  ///
  /// In pt, this message translates to:
  /// **'Nova Atividade'**
  String get newActivity;

  /// No description provided for @newActivityHint.
  ///
  /// In pt, this message translates to:
  /// **'Nome (Ex: Uber, Venda de Bolos)'**
  String get newActivityHint;

  /// No description provided for @configurations.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get configurations;

  /// No description provided for @changeLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Mudar Idioma'**
  String get changeLanguage;

  /// No description provided for @financialHealth.
  ///
  /// In pt, this message translates to:
  /// **'Saúde Financeira Geral'**
  String get financialHealth;

  /// No description provided for @consolidatedProfit.
  ///
  /// In pt, this message translates to:
  /// **'Lucro Real Consolidado'**
  String get consolidatedProfit;

  /// No description provided for @consolidatedLoss.
  ///
  /// In pt, this message translates to:
  /// **'Prejuízo Consolidado'**
  String get consolidatedLoss;

  /// No description provided for @totalCosts.
  ///
  /// In pt, this message translates to:
  /// **'Custos Totais'**
  String get totalCosts;

  /// No description provided for @byActivity.
  ///
  /// In pt, this message translates to:
  /// **'Por Atividade:'**
  String get byActivity;

  /// No description provided for @noActivity.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma atividade cadastrada.'**
  String get noActivity;

  /// No description provided for @operationalResult.
  ///
  /// In pt, this message translates to:
  /// **'Resultado Operacional (Este Mês)'**
  String get operationalResult;

  /// No description provided for @immediateAndReserve.
  ///
  /// In pt, this message translates to:
  /// **'Imediato + Reserva'**
  String get immediateAndReserve;

  /// No description provided for @profitAttention.
  ///
  /// In pt, this message translates to:
  /// **'Atenção: A operação está dando prejuízo.'**
  String get profitAttention;

  /// No description provided for @monthTransactions.
  ///
  /// In pt, this message translates to:
  /// **'Movimentações do Mês'**
  String get monthTransactions;

  /// No description provided for @newTransaction.
  ///
  /// In pt, this message translates to:
  /// **'Nova Movimentação'**
  String get newTransaction;

  /// No description provided for @noTransactionMonth.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma movimentação neste mês.'**
  String get noTransactionMonth;

  /// No description provided for @edit.
  ///
  /// In pt, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @renameActivity.
  ///
  /// In pt, this message translates to:
  /// **'Renomear Atividade'**
  String get renameActivity;

  /// No description provided for @fixedItemsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Custos Fixos & Financiamentos'**
  String get fixedItemsTitle;

  /// No description provided for @recurringItems.
  ///
  /// In pt, this message translates to:
  /// **'Itens Recorrentes'**
  String get recurringItems;

  /// No description provided for @recurringDescription.
  ///
  /// In pt, this message translates to:
  /// **'Manutenções, Seguros, Impostos diluídos no tempo.'**
  String get recurringDescription;

  /// No description provided for @recurringExamples.
  ///
  /// In pt, this message translates to:
  /// **'Ex: Prestação da casa (com juros), Seguro Anual...'**
  String get recurringExamples;

  /// No description provided for @noRecurringItems.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum item registrado.'**
  String get noRecurringItems;

  /// No description provided for @baseValue.
  ///
  /// In pt, this message translates to:
  /// **'Valor Base'**
  String get baseValue;

  /// No description provided for @interestRate.
  ///
  /// In pt, this message translates to:
  /// **'Juros/Taxa (%)'**
  String get interestRate;

  /// No description provided for @every.
  ///
  /// In pt, this message translates to:
  /// **'A cada'**
  String get every;

  /// No description provided for @addNew.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar Novo'**
  String get addNew;

  /// No description provided for @transactionType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de Transação'**
  String get transactionType;

  /// No description provided for @fieldName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Campo (Chave)'**
  String get fieldName;

  /// No description provided for @requiredField.
  ///
  /// In pt, this message translates to:
  /// **'Campo obrigatório'**
  String get requiredField;

  /// No description provided for @invalidValue.
  ///
  /// In pt, this message translates to:
  /// **'Valor inválido'**
  String get invalidValue;

  /// No description provided for @fillValues.
  ///
  /// In pt, this message translates to:
  /// **'Preencha os valores'**
  String get fillValues;

  /// No description provided for @monthlyWithTax.
  ///
  /// In pt, this message translates to:
  /// **'/ mês (Já com taxas)'**
  String get monthlyWithTax;

  /// No description provided for @base.
  ///
  /// In pt, this message translates to:
  /// **'Base'**
  String get base;

  /// No description provided for @withInterest.
  ///
  /// In pt, this message translates to:
  /// **'juros'**
  String get withInterest;

  /// No description provided for @profitThisMonth.
  ///
  /// In pt, this message translates to:
  /// **'Lucro este mês:'**
  String get profitThisMonth;

  /// No description provided for @semiannualPerformance.
  ///
  /// In pt, this message translates to:
  /// **'Performance Semestral'**
  String get semiannualPerformance;

  /// No description provided for @month.
  ///
  /// In pt, this message translates to:
  /// **'mês'**
  String get month;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
