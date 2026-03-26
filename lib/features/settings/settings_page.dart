import 'package:android_markdown_editer/core/models/editor_settings.dart';
import 'package:android_markdown_editer/features/settings/controllers/settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SettingsController>(
      builder: (context, controller, _) {
        final settings = controller.settings;
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: const Text('设置'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('主题', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 16),
                      SegmentedButton<AppThemeMode>(
                        showSelectedIcon: false,
                        multiSelectionEnabled: false,
                        segments: AppThemeMode.values
                            .map(
                              (mode) => ButtonSegment<AppThemeMode>(
                                value: mode,
                                label: Text(mode.label),
                              ),
                            )
                            .toList(),
                        selected: {settings.themeMode},
                        onSelectionChanged: (selection) {
                          controller.updateThemeMode(selection.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('编辑器', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 20),
                      Text('字体大小 ${settings.fontSize.toStringAsFixed(0)}'),
                      Slider(
                        value: settings.fontSize,
                        min: 14,
                        max: 22,
                        divisions: 8,
                        onChanged: controller.updateFontSize,
                      ),
                      const SizedBox(height: 8),
                      Text('行高 ${settings.lineHeight.toStringAsFixed(1)}'),
                      Slider(
                        value: settings.lineHeight,
                        min: 1.3,
                        max: 2.0,
                        divisions: 7,
                        onChanged: controller.updateLineHeight,
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: settings.wrapText,
                        title: const Text('自动换行'),
                        subtitle: const Text('适合手机单栏写作'),
                        onChanged: controller.updateWrapText,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
