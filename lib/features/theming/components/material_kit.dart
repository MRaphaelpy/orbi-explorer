import 'package:material_ui/material_ui.dart';

import 'component_kit.dart';

class MaterialKit implements ComponentKit {
  const MaterialKit();

  @override
  Widget scope({required Widget child, required Brightness brightness, Color? seed}) => child;

  @override
  Widget button({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    ButtonEmphasis emphasis = ButtonEmphasis.filled,
  }) {
    final text = Text(label);
    final leading = icon == null ? null : Icon(icon);
    return switch (emphasis) {
      ButtonEmphasis.filled => leading == null
          ? FilledButton(onPressed: onPressed, child: text)
          : FilledButton.icon(onPressed: onPressed, icon: leading, label: text),
      ButtonEmphasis.tonal => leading == null
          ? FilledButton.tonal(onPressed: onPressed, child: text)
          : FilledButton.tonalIcon(onPressed: onPressed, icon: leading, label: text),
      ButtonEmphasis.text => leading == null
          ? TextButton(onPressed: onPressed, child: text)
          : TextButton.icon(onPressed: onPressed, icon: leading, label: text),
    };
  }

  @override
  Widget fab({required IconData icon, required VoidCallback? onPressed, String? tooltip}) =>
      FloatingActionButton(heroTag: null, tooltip: tooltip, onPressed: onPressed, child: Icon(icon));

  @override
  Widget extendedFab({required IconData icon, required String label, required VoidCallback? onPressed}) =>
      FloatingActionButton.extended(heroTag: null, onPressed: onPressed, icon: Icon(icon), label: Text(label));

  @override
  Widget toggle({required bool value, required ValueChanged<bool>? onChanged}) =>
      Switch(value: value, onChanged: onChanged);

  @override
  Widget progressBar({double? value, Color? color}) =>
      LinearProgressIndicator(value: value, color: color, borderRadius: BorderRadius.circular(4));

  @override
  Widget loading() => const CircularProgressIndicator();

  @override
  Widget filterChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
    Widget? avatar,
  }) =>
      ChoiceChip(label: Text(label), avatar: avatar, selected: selected, onSelected: (_) => onSelected());
}
