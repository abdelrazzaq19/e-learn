import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc_template/resource/generated/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  english('en', 'English (US)'),
  indonesian('id', 'Bahasa Indonesia');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;

  Locale get locale => Locale(code);
}

/// Menyimpan pilihan bahasa pengguna dan memberi tahu aplikasi saat berubah.
class LocaleController extends ChangeNotifier {
  LocaleController._();

  static final LocaleController instance = LocaleController._();

  static const _storageKey = 'app_language';

  AppLanguage _language = AppLanguage.english;

  AppLanguage get language => _language;

  Locale get locale => _language.locale;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_storageKey);
      _language = AppLanguage.values.firstWhere((e) => e.code == saved,
          orElse: () => AppLanguage.english);
    } catch (_) {
      _language = AppLanguage.english;
    }
    await initializeDateFormatting(_language.code);
    await S.load(_language.locale);
  }

  Future<void> setLanguage(AppLanguage value) async {
    if (value == _language) return;
    _language = value;
    // Muat data tanggal dan teks bahasa baru dulu supaya `S.current` dan format
    // tanggal sudah benar saat UI dibangun ulang.
    await initializeDateFormatting(value.code);
    await S.load(value.locale);
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, value.code);
    } catch (_) {}
  }
}
