import 'package:flutter/material.dart';

class LanguageManager extends ChangeNotifier {
  // Começa com Português por padrão
  Locale _currentLocale = const Locale('pt', 'BR');

  Locale get currentLocale => _currentLocale;

  void changeLanguage(Locale newLocale) {
    _currentLocale = newLocale;
    notifyListeners();
  }
}