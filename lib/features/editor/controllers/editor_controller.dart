import 'dart:async';

import 'package:android_markdown_editer/core/models/recent_file.dart';
import 'package:android_markdown_editer/core/services/local_file_service.dart';
import 'package:android_markdown_editer/core/services/preferences_service.dart';
import 'package:android_markdown_editer/features/editor/models/editor_document.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

enum EditorViewMode { edit, preview, split }

class EditorController extends ChangeNotifier {
  EditorController({
    required LocalFileService fileService,
    required PreferencesService preferencesService,
  }) : _fileService = fileService,
       _preferencesService = preferencesService {
    textController.addListener(_handleTextChanged);
  }

  final LocalFileService _fileService;
  final PreferencesService _preferencesService;

  final TextEditingController textController = TextEditingController();

  EditorDocument _document = const EditorDocument(title: '未命名', content: '');
  EditorViewMode _viewMode = EditorViewMode.edit;
  List<RecentFile> _recentFiles = const [];
  Timer? _autosaveTimer;
  bool _isLoading = false;
  bool _isSaving = false;
  bool _suspendTextListener = false;

  EditorDocument get document => _document;
  EditorViewMode get viewMode => _viewMode;
  List<RecentFile> get recentFiles => _recentFiles;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasRestorableContent =>
      _document.content.trim().isNotEmpty || _document.hasPath;

  Future<void> loadInitialState() async {
    _recentFiles = _preferencesService.loadRecentFiles();

    final draft = _preferencesService.loadDraft();
    if (draft != null) {
      _document = EditorDocument(
        title: draft['title'] as String? ?? '未命名',
        content: draft['content'] as String? ?? '',
        path: draft['path'] as String?,
        isDirty: true,
      );
      _replaceText(_document.content);
    }

    notifyListeners();
  }

  void updateViewMode(EditorViewMode mode) {
    if (mode == _viewMode) {
      return;
    }

    _viewMode = mode;
    notifyListeners();
  }

  Future<void> createDocument() async {
    _autosaveTimer?.cancel();
    _document = const EditorDocument(title: '未命名', content: '');
    _replaceText('');
    await _preferencesService.clearDraft();
    notifyListeners();
  }

  Future<bool> openDocumentPicker() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['md', 'markdown', 'txt'],
    );

    final selectedPath = result?.files.single.path;
    if (selectedPath == null) {
      return false;
    }

    await openPath(selectedPath);
    return true;
  }

  Future<void> openPath(String filePath) async {
    _setLoading(true);

    try {
      final content = await _fileService.readFile(filePath);
      _document = EditorDocument(
        title: _fileService.displayName(filePath),
        content: content,
        path: filePath,
        isDirty: false,
        lastSavedAt: DateTime.now(),
      );
      _replaceText(content);
      await _preferencesService.saveDraft(
        content: content,
        path: filePath,
        title: _document.title,
      );
      await _pushRecentFile(filePath);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> save() async {
    if (_document.hasPath) {
      return _writeToPath(_document.path!);
    }

    return saveAs();
  }

  Future<bool> saveAs() async {
    var targetPath = await FilePicker.platform.saveFile(
      dialogTitle: '保存 Markdown 文件',
      fileName: _suggestedFileName(),
      type: FileType.custom,
      allowedExtensions: const ['md'],
    );

    if (targetPath == null || targetPath.trim().isEmpty) {
      return false;
    }

    if (!targetPath.toLowerCase().endsWith('.md')) {
      targetPath = '$targetPath.md';
    }

    return _writeToPath(targetPath);
  }

  Future<void> removeRecentFile(String filePath) async {
    _recentFiles = _recentFiles.where((file) => file.path != filePath).toList();
    await _preferencesService.saveRecentFiles(_recentFiles);
    notifyListeners();
  }

  Future<void> applyWrap({
    required String prefix,
    required String suffix,
    String placeholder = '文本',
  }) async {
    final selection = textController.selection;
    final text = textController.text;
    final start = selection.start >= 0 ? selection.start : text.length;
    final end = selection.end >= 0 ? selection.end : text.length;
    final selectedText = start == end ? placeholder : text.substring(start, end);
    final replacement = '$prefix$selectedText$suffix';
    final updated =
        text.substring(0, start) + replacement + text.substring(end);

    _replaceText(
      updated,
      selection: TextSelection.collapsed(
        offset: start + replacement.length,
      ),
    );
    await _persistDraftOnly();
  }

  Future<void> applyLinePrefix(String prefix) async {
    final selection = textController.selection;
    final text = textController.text;
    final start = selection.start >= 0 ? selection.start : 0;
    final end = selection.end >= 0 ? selection.end : text.length;

    final lineStart = text.lastIndexOf('\n', start - 1) + 1;
    final lineEndIndex = text.indexOf('\n', end);
    final lineEnd = lineEndIndex == -1 ? text.length : lineEndIndex;
    final block = text.substring(lineStart, lineEnd);

    final updatedBlock = block
        .split('\n')
        .map((line) => '$prefix$line')
        .join('\n');

    final updated =
        text.substring(0, lineStart) + updatedBlock + text.substring(lineEnd);

    _replaceText(
      updated,
      selection: TextSelection(
        baseOffset: lineStart,
        extentOffset: lineStart + updatedBlock.length,
      ),
    );
    await _persistDraftOnly();
  }

  Future<void> insertCodeBlock() async {
    await applyWrap(
      prefix: '```\n',
      suffix: '\n```',
      placeholder: '代码',
    );
  }

  Future<void> insertLink() async {
    await applyWrap(
      prefix: '[',
      suffix: '](https://)',
      placeholder: '链接文字',
    );
  }

  Future<void> autosaveNow() async {
    _autosaveTimer?.cancel();
    if (_document.hasPath) {
      await save();
      return;
    }

    await _persistDraftOnly();
  }

  String statusText() {
    if (_isLoading) {
      return '读取中';
    }

    if (_isSaving) {
      return '保存中';
    }

    if (_document.isDirty) {
      return _document.hasPath ? '未保存修改' : '草稿';
    }

    if (_document.lastSavedAt != null) {
      final time = _document.lastSavedAt!;
      final hh = time.hour.toString().padLeft(2, '0');
      final mm = time.minute.toString().padLeft(2, '0');
      return '已保存 $hh:$mm';
    }

    return '准备开始';
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    textController
      ..removeListener(_handleTextChanged)
      ..dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    if (_suspendTextListener) {
      return;
    }

    _document = _document.copyWith(
      content: textController.text,
      isDirty: true,
      title: _resolvedTitle(),
    );
    notifyListeners();
    _scheduleAutosave();
  }

  void _replaceText(String value, {TextSelection? selection}) {
    _suspendTextListener = true;
    textController.value = TextEditingValue(
      text: value,
      selection:
          selection ?? TextSelection.collapsed(offset: value.length),
    );
    _suspendTextListener = false;
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 900), () async {
      if (_document.hasPath) {
        await save();
      } else {
        await _persistDraftOnly();
      }
    });
  }

  Future<void> _persistDraftOnly() async {
    await _preferencesService.saveDraft(
      content: textController.text,
      path: _document.path,
      title: _resolvedTitle(),
    );
  }

  Future<bool> _writeToPath(String filePath) async {
    _setSaving(true);

    try {
      await _fileService.writeFile(
        filePath: filePath,
        content: textController.text,
      );

      _document = _document.copyWith(
        content: textController.text,
        path: filePath,
        title: _fileService.displayName(filePath),
        isDirty: false,
        lastSavedAt: DateTime.now(),
      );

      await _preferencesService.saveDraft(
        content: textController.text,
        path: filePath,
        title: _document.title,
      );
      await _pushRecentFile(filePath);
      notifyListeners();
      return true;
    } finally {
      _setSaving(false);
    }
  }

  Future<void> _pushRecentFile(String filePath) async {
    final item = RecentFile(
      path: filePath,
      name: _fileService.displayName(filePath),
      openedAt: DateTime.now(),
    );

    _recentFiles = [
      item,
      ..._recentFiles.where((file) => file.path != filePath),
    ].take(8).toList();
    await _preferencesService.saveRecentFiles(_recentFiles);
    notifyListeners();
  }

  String _resolvedTitle() {
    final pathTitle = _fileService.displayName(_document.path);
    if (_document.hasPath) {
      return pathTitle;
    }

    return textController.text.trim().isEmpty ? '未命名' : '草稿';
  }

  String _suggestedFileName() {
    final base = _document.title == '未命名' ? '新文章' : _document.title;
    return base.toLowerCase().endsWith('.md') ? base : '$base.md';
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setSaving(bool value) {
    _isSaving = value;
    notifyListeners();
  }
}
