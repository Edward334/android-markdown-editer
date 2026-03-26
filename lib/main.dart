import 'package:android_markdown_editer/app/app.dart';
import 'package:android_markdown_editer/core/services/local_file_service.dart';
import 'package:android_markdown_editer/core/services/preferences_service.dart';
import 'package:android_markdown_editer/features/editor/controllers/editor_controller.dart';
import 'package:android_markdown_editer/features/settings/controllers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final sharedPreferences = await SharedPreferences.getInstance();
  final preferencesService = PreferencesService(sharedPreferences);
  final settingsController = SettingsController(preferencesService);
  await settingsController.load();

  final editorController = EditorController(
    fileService: LocalFileService(),
    preferencesService: preferencesService,
  );
  await editorController.loadInitialState();

  runApp(
    MultiProvider(
      providers: [
        Provider<PreferencesService>.value(value: preferencesService),
        ChangeNotifierProvider<SettingsController>.value(
          value: settingsController,
        ),
        ChangeNotifierProvider<EditorController>.value(value: editorController),
      ],
      child: const MarkdownWriterApp(),
    ),
  );
}
