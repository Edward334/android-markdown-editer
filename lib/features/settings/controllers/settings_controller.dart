import 'package:android_markdown_editer/core/models/editor_settings.dart';
import 'package:android_markdown_editer/core/services/preferences_service.dart';
import 'package:flutter/foundation.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._preferencesService);

  final PreferencesService _preferencesService;

  EditorSettings _settings = const EditorSettings();

  EditorSettings get settings => _settings;
  AppThemeMode get themeMode => _settings.themeMode;

  Future<void> load() async {
    _settings = _preferencesService.loadSettings();
    notifyListeners();
  }

  Future<void> updateFontSize(double value) async {
    _settings = _settings.copyWith(fontSize: value);
    notifyListeners();
    await _preferencesService.saveSettings(_settings);
  }

  Future<void> updateLineHeight(double value) async {
    _settings = _settings.copyWith(lineHeight: value);
    notifyListeners();
    await _preferencesService.saveSettings(_settings);
  }

  Future<void> updateWrapText(bool value) async {
    _settings = _settings.copyWith(wrapText: value);
    notifyListeners();
    await _preferencesService.saveSettings(_settings);
  }

  Future<void> updateThemeMode(AppThemeMode value) async {
    _settings = _settings.copyWith(themeMode: value);
    notifyListeners();
    await _preferencesService.saveSettings(_settings);
  }
}
