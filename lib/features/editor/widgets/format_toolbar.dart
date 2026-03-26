import 'package:android_markdown_editer/features/editor/controllers/editor_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FormatToolbar extends StatelessWidget {
  const FormatToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<EditorController>();
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _ToolbarButton(
            icon: Icons.title_rounded,
            label: 'H1',
            onPressed: () => controller.applyLinePrefix('# '),
          ),
          _ToolbarButton(
            icon: Icons.format_bold_rounded,
            label: '加粗',
            onPressed: () => controller.applyWrap(prefix: '**', suffix: '**'),
          ),
          _ToolbarButton(
            icon: Icons.format_italic_rounded,
            label: '斜体',
            onPressed: () => controller.applyWrap(prefix: '*', suffix: '*'),
          ),
          _ToolbarButton(
            icon: Icons.link_rounded,
            label: '链接',
            onPressed: controller.insertLink,
          ),
          _ToolbarButton(
            icon: Icons.code_rounded,
            label: '代码',
            onPressed: controller.insertCodeBlock,
          ),
          _ToolbarButton(
            icon: Icons.format_list_bulleted_rounded,
            label: '列表',
            onPressed: () => controller.applyLinePrefix('- '),
          ),
          _ToolbarButton(
            icon: Icons.format_quote_rounded,
            label: '引用',
            onPressed: () => controller.applyLinePrefix('> '),
          ),
          Container(
            width: 1,
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: colorScheme.outlineVariant,
          ),
          _ToolbarButton(
            icon: Icons.save_outlined,
            label: '保存',
            onPressed: () async {
              await controller.save();
            },
          ),
        ],
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Future<void> Function()? onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilledButton.tonalIcon(
        onPressed: onPressed == null ? null : () => onPressed!.call(),
        icon: Icon(icon, size: 18),
        label: Text(label),
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          minimumSize: const Size(0, 40),
        ),
      ),
    );
  }
}
