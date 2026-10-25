import 'package:material_ui/material_ui.dart';

import 'component_kit.dart';

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ButtonEmphasis emphasis;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.emphasis = ButtonEmphasis.filled,
  });

  const AppButton.tonal({super.key, required this.label, required this.onPressed, this.icon})
      : emphasis = ButtonEmphasis.tonal;

  const AppButton.text({super.key, required this.label, required this.onPressed, this.icon})
      : emphasis = ButtonEmphasis.text;

  @override
  Widget build(BuildContext context) =>
      ComponentKitScope.of(context).button(label: label, onPressed: onPressed, icon: icon, emphasis: emphasis);
}

class AppFab extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;

  final String? label;

  const AppFab({super.key, required this.icon, required this.onPressed, this.tooltip, this.label});

  @override
  Widget build(BuildContext context) {
    final kit = ComponentKitScope.of(context);
    return label == null
        ? kit.fab(icon: icon, onPressed: onPressed, tooltip: tooltip)
        : kit.extendedFab(icon: icon, label: label!, onPressed: onPressed);
  }
}

class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => ComponentKitScope.of(context).toggle(value: value, onChanged: onChanged);
}

class AppSwitchTile extends StatelessWidget {
  final Widget title;
  final Widget? subtitle;
  final Widget? leading;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final EdgeInsetsGeometry? contentPadding;

  const AppSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) => ListTile(
        leading: leading,
        title: title,
        subtitle: subtitle,
        contentPadding: contentPadding,
        trailing: AppSwitch(value: value, onChanged: onChanged),
        onTap: onChanged == null ? null : () => onChanged!(!value),
      );
}

class AppProgressBar extends StatelessWidget {
  final double? value;
  final Color? color;

  const AppProgressBar({super.key, this.value, this.color});

  @override
  Widget build(BuildContext context) => ComponentKitScope.of(context).progressBar(value: value, color: color);
}

class AppLoading extends StatelessWidget {
  const AppLoading({super.key});

  @override
  Widget build(BuildContext context) => Center(child: ComponentKitScope.of(context).loading());
}

class AppFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final Widget? avatar;

  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.avatar,
  });

  @override
  Widget build(BuildContext context) => ComponentKitScope.of(context)
      .filterChip(label: label, selected: selected, onSelected: onSelected, avatar: avatar);
}
