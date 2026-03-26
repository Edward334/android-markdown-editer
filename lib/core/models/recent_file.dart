class RecentFile {
  const RecentFile({
    required this.path,
    required this.name,
    required this.openedAt,
  });

  final String path;
  final String name;
  final DateTime openedAt;

  Map<String, Object> toJson() {
    return {
      'path': path,
      'name': name,
      'openedAt': openedAt.toIso8601String(),
    };
  }

  factory RecentFile.fromJson(Map<String, Object?> json) {
    return RecentFile(
      path: json['path'] as String? ?? '',
      name: json['name'] as String? ?? '未命名',
      openedAt:
          DateTime.tryParse(json['openedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
