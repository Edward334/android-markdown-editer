import 'dart:io';

import 'package:path/path.dart' as path;

class LocalFileService {
  Future<String> readFile(String filePath) async {
    return File(filePath).readAsString();
  }

  Future<void> writeFile({
    required String filePath,
    required String content,
  }) async {
    final file = File(filePath);
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  String displayName(String? filePath) {
    if (filePath == null || filePath.isEmpty) {
      return '未命名';
    }

    return path.basename(filePath);
  }
}
