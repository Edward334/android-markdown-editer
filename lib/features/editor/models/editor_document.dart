class EditorDocument {
  const EditorDocument({
    required this.title,
    required this.content,
    this.path,
    this.isDirty = false,
    this.lastSavedAt,
  });

  final String title;
  final String content;
  final String? path;
  final bool isDirty;
  final DateTime? lastSavedAt;

  bool get hasPath => path != null && path!.isNotEmpty;

  EditorDocument copyWith({
    String? title,
    String? content,
    String? path,
    bool? isDirty,
    DateTime? lastSavedAt,
    bool clearPath = false,
    bool clearLastSavedAt = false,
  }) {
    return EditorDocument(
      title: title ?? this.title,
      content: content ?? this.content,
      path: clearPath ? null : path ?? this.path,
      isDirty: isDirty ?? this.isDirty,
      lastSavedAt:
          clearLastSavedAt ? null : lastSavedAt ?? this.lastSavedAt,
    );
  }
}
