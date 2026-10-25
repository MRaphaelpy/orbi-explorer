import 'package:material_ui/material_ui.dart';

enum ButtonEmphasis { filled, tonal, text }

abstract interface class ComponentKit {
  Widget scope({required Widget child, required Brightness brightness, Color? seed});

  Widget button({required String label, required VoidCallback? onPressed, IconData? icon, ButtonEmphasis emphasis});

  Widget fab({required IconData icon, required VoidCallback? onPressed, String? tooltip});

  Widget extendedFab({required IconData icon, required String label, required VoidCallback? onPressed});

  Widget toggle({required bool value, required ValueChanged<bool>? onChanged});

  Widget progressBar({double? value, Color? color});

  Widget loading();

  Widget filterChip({required String label, required bool selected, required VoidCallback onSelected, Widget? avatar});
}

class ComponentKitScope extends InheritedWidget {
  final ComponentKit kit;

  const ComponentKitScope({super.key, required this.kit, required super.child});

  static ComponentKit of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ComponentKitScope>();
    assert(scope != null, 'ComponentKitScope missing: it is created in app/app.dart');
    return scope!.kit;
  }

  @override
  bool updateShouldNotify(ComponentKitScope old) => !identical(kit, old.kit);
}
