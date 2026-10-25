import 'package:material_ui/material_ui.dart';

abstract interface class AppLayout {
  Widget drawer();
  Widget home();
}

class AppLayoutScope extends InheritedWidget {
  final AppLayout layout;

  const AppLayoutScope({super.key, required this.layout, required super.child});

  static AppLayout of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLayoutScope>();
    assert(scope != null, 'AppLayoutScope missing: it is created in app/app.dart');
    return scope!.layout;
  }

  @override
  bool updateShouldNotify(AppLayoutScope old) => !identical(layout, old.layout);
}
