import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart' hide CornerRounding, RoundedPolygon;

import 'component_kit.dart';

M3EThemeData m3eThemeData(Brightness brightness, Color? seed) => brightness == Brightness.dark
    ? M3EThemeData.dark(seedColor: seed)
    : M3EThemeData.light(seedColor: seed);

class ExpressiveKit implements ComponentKit {
  const ExpressiveKit();

  @override
  Widget scope({required Widget child, required Brightness brightness, Color? seed}) =>
      M3ETheme(data: m3eThemeData(brightness, seed), child: child);

  @override
  Widget button({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    ButtonEmphasis emphasis = ButtonEmphasis.filled,
  }) =>
      M3EButton(
        onPressed: onPressed,
        enabled: onPressed != null,
        label: Text(label),
        icon: icon == null ? null : Icon(icon),
        style: switch (emphasis) {
          ButtonEmphasis.filled => M3EButtonStyle.filled,
          ButtonEmphasis.tonal => M3EButtonStyle.tonal,
          ButtonEmphasis.text => M3EButtonStyle.text,
        },
      );

  @override
  Widget fab({required IconData icon, required VoidCallback? onPressed, String? tooltip}) =>
      M3EFab(icon: Icon(icon), onPressed: onPressed, tooltip: tooltip, size: M3EFabSize.regular);

  @override
  Widget extendedFab({required IconData icon, required String label, required VoidCallback? onPressed}) =>
      M3EExtendedFab(label: label, icon: Icon(icon), onPressed: onPressed);

  @override
  Widget toggle({required bool value, required ValueChanged<bool>? onChanged}) =>
      M3ESwitch(value: value, onChanged: onChanged);

  @override
  Widget progressBar({double? value, Color? color}) => M3EProgressIndicator.linear(value: value, color: color);

  @override
  Widget loading() => const M3EExpressiveLoadingIndicator();

  @override
  Widget filterChip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
    Widget? avatar,
  }) =>
      M3EChip(label: label, type: M3EChipType.filter, selected: selected, onPressed: onSelected, avatar: avatar);
}
