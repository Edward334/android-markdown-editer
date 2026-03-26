import 'package:android_markdown_editer/app/theme/app_theme.dart';
import 'package:android_markdown_editer/features/home/home_page.dart';
import 'package:android_markdown_editer/features/settings/controllers/settings_controller.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MarkdownWriterApp extends StatelessWidget {
  const MarkdownWriterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsController>(
      builder: (context, settings, _) {
        return DynamicColorBuilder(
          builder: (lightDynamic, darkDynamic) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: '轻笔',
              themeMode: settings.themeMode.materialMode,
              theme: buildAppTheme(
                brightness: Brightness.light,
                dynamicScheme: lightDynamic,
              ),
              darkTheme: buildAppTheme(
                brightness: Brightness.dark,
                dynamicScheme: darkDynamic,
              ),
              home: const HomePage(),
            );
          },
        );
      },
    );
  }
}
