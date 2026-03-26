import 'dart:convert';

import 'package:android_markdown_editer/core/models/editor_settings.dart';
import 'package:android_markdown_editer/core/models/recent_file.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  PreferencesService(this._sharedPreferences);

  final SharedPreferences _sharedPreferences;

  static const _settingsKey = 'editor_settings';
  static const _recentFilesKey = 'recent_files';
  static const _draftKey = 'draft_state';

  Future<void> saveSettings(EditorSettings settings) async {
    await _sharedPreferences.setString(
      _settingsKey,
      jsonEncode(settings.toJson()),
    );
  }

  EditorSettings loadSettings() {
    final rawValue = _sharedPreferences.getString(_settingsKey);
    if (rawValue == null) {
      return const EditorSettings();
    }

    return EditorSettings.fromJson(
      Map<String, Object?>.from(jsonDecode(rawValue) as Map),
    );
  }

  Future<void> saveRecentFiles(List<RecentFile> files) async {
    final rawValue = files.map((file) => file.toJson()).toList();
    await _sharedPreferences.setString(_recentFilesKey, jsonEncode(rawValue));
  }

  List<RecentFile> loadRecentFiles() {
    final rawValue = _sharedPreferences.getString(_recentFilesKey);
    if (rawValue == null) {
      return const [];
    }

    final parsed = jsonDecode(rawValue) as List<dynamic>;
    return parsed
        .map((item) => Map<String, Object?>.from(item as Map))
        .map(RecentFile.fromJson)
        .where((file) => file.path.isNotEmpty)
        .toList();
  }

  Future<void> saveDraft({
    required String content,
    String? path,
    required String title,
  }) async {
    final payload = {
      'content': content,
      'path': path,
      'title': title,
      'savedAt': DateTime.now().toIso8601String(),
    };

    await _sharedPreferences.setString(_draftKey, jsonEncode(payload));
  }

  Map<String, Object?>? loadDraft() {
    final rawValue = _sharedPreferences.getString(_draftKey);
    if (rawValue == null) {
      return null;
    }

    return Map<String, Object?>.from(jsonDecode(rawValue) as Map);
  }

  Future<void> clearDraft() async {
    await _sharedPreferences.remove(_draftKey);
  }
}
