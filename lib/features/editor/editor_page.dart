import 'package:android_markdown_editer/core/models/editor_settings.dart';
import 'package:android_markdown_editer/features/editor/controllers/editor_controller.dart';
import 'package:android_markdown_editer/features/editor/widgets/format_toolbar.dart';
import 'package:android_markdown_editer/features/editor/widgets/markdown_preview.dart';
import 'package:android_markdown_editer/features/settings/controllers/settings_controller.dart';
import 'package:android_markdown_editer/features/settings/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class EditorPage extends StatelessWidget {
  const EditorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<EditorController, SettingsController>(
      builder: (context, editor, settingsController, _) {
        final settings = settingsController.settings;
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(editor.document.title),
                Text(
                  editor.statusText(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: SegmentedButton<EditorViewMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: EditorViewMode.edit,
                      icon: Icon(Icons.edit_outlined),
                      tooltip: '编辑',
                    ),
                    ButtonSegment(
                      value: EditorViewMode.preview,
                      icon: Icon(Icons.visibility_outlined),
                      tooltip: '预览',
                    ),
                    ButtonSegment(
                      value: EditorViewMode.split,
                      icon: Icon(Icons.splitscreen_outlined),
                      tooltip: '分屏',
                    ),
                  ],
                  selected: {editor.viewMode},
                  onSelectionChanged: (value) {
                    editor.updateViewMode(value.first);
                  },
                ),
              ),
              IconButton(
                tooltip: '保存',
                onPressed: () async {
                  final success = await editor.save();
                  if (context.mounted && success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('已保存')),
                    );
                  }
                },
                icon: const Icon(Icons.save_outlined),
              ),
              PopupMenuButton<_EditorMenuAction>(
                onSelected: (action) async {
                  switch (action) {
                    case _EditorMenuAction.newFile:
                      await editor.createDocument();
                      break;
                    case _EditorMenuAction.openFile:
                      await editor.openDocumentPicker();
                      break;
                    case _EditorMenuAction.settings:
                      if (!context.mounted) {
                        return;
                      }
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SettingsPage(),
                        ),
                      );
                      break;
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _EditorMenuAction.newFile,
                    child: Text('新建'),
                  ),
                  PopupMenuItem(
                    value: _EditorMenuAction.openFile,
                    child: Text('打开'),
                  ),
                  PopupMenuItem(
                    value: _EditorMenuAction.settings,
                    child: Text('设置'),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              const FormatToolbar(),
              Divider(
                height: 1,
                thickness: 1,
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
              Expanded(
                child: switch (editor.viewMode) {
                  EditorViewMode.edit => _EditorTextPane(
                    settings: settings,
                    controller: editor,
                  ),
                  EditorViewMode.preview => MarkdownPreview(
                    content: editor.textController.text,
                    fontSize: settings.fontSize,
                    lineHeight: settings.lineHeight,
                  ),
                  EditorViewMode.split => Column(
                    children: [
                      Expanded(
                        child: _EditorTextPane(
                          settings: settings,
                          controller: editor,
                        ),
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: theme.colorScheme.outlineVariant
                            .withValues(alpha: 0.5),
                      ),
                      Expanded(
                        child: MarkdownPreview(
                          content: editor.textController.text,
                          fontSize: settings.fontSize,
                          lineHeight: settings.lineHeight,
                        ),
                      ),
                    ],
                  ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EditorTextPane extends StatelessWidget {
  const _EditorTextPane({
    required this.settings,
    required this.controller,
  });

  final EditorSettings settings;
  final EditorController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: TextField(
        controller: controller.textController,
        maxLines: null,
        expands: true,
        keyboardType: TextInputType.multiline,
        textAlignVertical: TextAlignVertical.top,
        textCapitalization: TextCapitalization.sentences,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontFamily: 'monospace',
          fontSize: settings.fontSize,
          height: settings.lineHeight,
        ),
        decoration: const InputDecoration(
          hintText: '开始写作',
        ),
      ),
    );
  }
}

enum _EditorMenuAction { newFile, openFile, settings }
