import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CurrencyOption {
  final String code;
  final String symbol;
  final String label;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.label,
  });
}

class AppSettings extends ChangeNotifier {
  AppSettings._();
  static final AppSettings instance = AppSettings._();

  static const List<CurrencyOption> supportedCurrencies = [
    CurrencyOption(code: 'PHP', symbol: '₱', label: 'Philippine Peso (₱)'),
    CurrencyOption(code: 'USD', symbol: '\$', label: 'US Dollar (\$)'),
    CurrencyOption(code: 'EUR', symbol: '€', label: 'Euro (€)'),
    CurrencyOption(code: 'JPY', symbol: '¥', label: 'Japanese Yen (¥)'),
  ];

  static const List<double> _textScaleFactors = [0.90, 1.00, 1.15];
  static const List<String> textScaleLabels = ['Small', 'Default', 'Large'];

  bool _isDarkMode = false; // Light mode by default
  String _currencyCode = 'PHP';
  double _defaultRate = 12.0;
  int _textScaleIndex = 1;

  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  String get currencyCode => _currencyCode;
  double get defaultRate => _defaultRate;
  int get textScaleIndex => _textScaleIndex;

  double get textScaleFactor => _textScaleFactors[_textScaleIndex];
  String get textScaleLabel => textScaleLabels[_textScaleIndex];

  CurrencyOption get currentCurrency => supportedCurrencies.firstWhere(
        (c) => c.code == _currencyCode,
        orElse: () => supportedCurrencies.first,
      );

  String get currencySymbol => currentCurrency.symbol;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('setting_dark_mode') ?? false;
    _currencyCode = prefs.getString('setting_currency') ?? 'PHP';
    _defaultRate = prefs.getDouble('setting_default_rate') ?? 12.0;
    _textScaleIndex = (prefs.getInt('setting_text_scale') ?? 1).clamp(0, 2);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('setting_dark_mode', value);
  }

  Future<void> setCurrencyCode(String code) async {
    if (_currencyCode == code) return;
    _currencyCode = code;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('setting_currency', code);
  }

  Future<void> setDefaultRate(double rate) async {
    if (rate <= 0) return;
    _defaultRate = rate;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('setting_default_rate', rate);
  }

  Future<void> setTextScaleIndex(int index) async {
    final clamped = index.clamp(0, 2);
    if (_textScaleIndex == clamped) return;
    _textScaleIndex = clamped;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('setting_text_scale', clamped);
  }
}