import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/entities/file_entry.dart';
import '../../domain/ports/file_system.dart';
import '../actions/dialogs.dart';
import '../operations/file_operations.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

class TextEditorPage extends StatefulWidget {
  static const editableLimit = 2 * 1024 * 1024;
  static const readLimit = 8 * 1024 * 1024;

  final FileEntry entry;
  const TextEditorPage({super.key, required this.entry});

  @override
  State<TextEditorPage> createState() => _TextEditorPageState();
}

class _TextEditorPageState extends State<TextEditorPage> {
  final _text = TextEditingController();
  String _saved = '';
  bool _loading = true;
  bool _editing = false;
  String Function(AppLocalizations)? _error;

  bool get _dirty => _text.text != _saved;
  bool get _canEdit => widget.entry.size <= TextEditorPage.editableLimit;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (widget.entry.size > TextEditorPage.readLimit) {
      setState(() {
        _loading = false;
        _error = (l) => l.fileTooLarge;
      });
      return;
    }
    try {
      final bytes = await context
          .read<FileSystemProvider>()
          .openRead(widget.entry.path)
          .fold<List<int>>(<int>[], (acc, chunk) => acc..addAll(chunk));
      final content = utf8.decode(bytes, allowMalformed: true);
      _text.text = content;
      _saved = content;
    } on Exception catch (e) {
      _error = (l) => l.readFailed('$e');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final content = _text.text;
    await context.read<FileSystemProvider>().write(widget.entry.path, Stream.value(utf8.encode(content)));
    if (!mounted) return;
    context.read<FileOperations>().changed([widget.entry.path]);
    setState(() => _saved = content);
    showMessage(context, context.l10n.saved);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await confirm(context, title: context.l10n.unsavedChanges, message: context.l10n.leaveWithoutSaving, ok: context.l10n.leave);
        if (discard && context.mounted) {
          _text.text = _saved;
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry.name, overflow: TextOverflow.ellipsis),
          actions: [
            if (!_loading && _error == null && _canEdit)
              IconButton(
                tooltip: _editing ? context.l10n.readOnly : context.l10n.edit,
                icon: Icon(_editing ? Icons.visibility_rounded : Icons.edit_rounded),
                onPressed: () => setState(() => _editing = !_editing),
              ),
            if (_dirty) IconButton(tooltip: context.l10n.save, icon: const Icon(Icons.save_rounded), onPressed: _save),
          ],
        ),
        body: _loading
            ? const AppLoading()
            : _error != null
                ? Center(child: Text(_error!(context.l10n)))
                : TextField(
                    controller: _text,
                    readOnly: !_editing,
                    maxLines: null,
                    expands: true,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
                    decoration: const InputDecoration(border: InputBorder.none, contentPadding: EdgeInsets.all(12)),
                  ),
      ),
    );
  }
}
