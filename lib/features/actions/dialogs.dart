import 'package:material_ui/material_ui.dart';

import '../operations/conflict.dart';
import '../operations/naming.dart';
import '../theming/components/app_components.dart';
import '../../l10n/l10n.dart';

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

void reportErrors(BuildContext context, List<Object> errors, {String? success}) {
  if (errors.isNotEmpty) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.someFailed),
        content: SingleChildScrollView(child: Text(errors.map(ctx.l10n.error).join('\n'))),
        actions: [AppButton.text(label: ctx.l10n.ok, onPressed: () => Navigator.pop(ctx))],
      ),
    );
  } else if (success != null) {
    showMessage(context, success);
  }
}

Future<String?> askFileName(BuildContext context, {required String title, String initial = ''}) {
  final dot = initial.lastIndexOf('.');
  final controller = TextEditingController(text: initial)
    ..selection = TextSelection(baseOffset: 0, extentOffset: dot > 0 ? dot : initial.length);
  NameProblem? error;
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        void submit() {
          final e = validateFileName(controller.text);
          if (e != null) return setState(() => error = e);
          Navigator.pop(ctx, controller.text.trim());
        }

        return AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(errorText: error == null ? null : ctx.l10n.nameProblem(error!)),
            onSubmitted: (_) => submit(),
          ),
          actions: [
            AppButton.text(label: ctx.l10n.cancel, onPressed: () => Navigator.pop(ctx)),
            AppButton(label: ctx.l10n.ok, onPressed: submit),
          ],
        );
      },
    ),
  );
}

Future<bool> confirm(BuildContext context, {required String title, required String message, String? ok}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          AppButton.text(label: ctx.l10n.cancel, onPressed: () => Navigator.pop(ctx, false)),
          AppButton(label: ok ?? ctx.l10n.ok, onPressed: () => Navigator.pop(ctx, true)),
        ],
      ),
    ) ??
    false;

ConflictResolver dialogConflictResolver(BuildContext context) => (name) async {
      var applyToAll = false;
      final action = await showDialog<ConflictAction>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            title: Text(ctx.l10n.itemExists),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ctx.l10n.itemExistsMessage(name)),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: applyToAll,
                  onChanged: (v) => setState(() => applyToAll = v!),
                  title: Text(ctx.l10n.applyToAll),
                ),
              ],
            ),
            actions: [
              AppButton.text(label: ctx.l10n.cancel, onPressed: () => Navigator.pop(ctx, ConflictAction.cancel)),
              AppButton.text(label: ctx.l10n.skip, onPressed: () => Navigator.pop(ctx, ConflictAction.skip)),
              AppButton.text(label: ctx.l10n.keepBoth, onPressed: () => Navigator.pop(ctx, ConflictAction.rename)),
              AppButton(label: ctx.l10n.replace, onPressed: () => Navigator.pop(ctx, ConflictAction.overwrite)),
            ],
          ),
        ),
      );
      return ConflictChoice(action ?? ConflictAction.cancel, applyToAll: applyToAll);
    };
