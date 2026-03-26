import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class MarkdownPreview extends StatelessWidget {
  const MarkdownPreview({
    super.key,
    required this.content,
    required this.fontSize,
    required this.lineHeight,
  });

  final String content;
  final double fontSize;
  final double lineHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Markdown(
      data: content.isEmpty ? '# 开始写作\n\n这里会显示预览内容。' : content,
      selectable: true,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
        p: theme.textTheme.bodyLarge?.copyWith(
          fontSize: fontSize,
          height: lineHeight,
        ),
        h1: theme.textTheme.headlineMedium,
        h2: theme.textTheme.headlineSmall,
        codeblockDecoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.5,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        blockquoteDecoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}
