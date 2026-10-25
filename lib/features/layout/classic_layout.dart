import 'package:material_ui/material_ui.dart';

import '../drawer/classic_drawer.dart';
import '../home/classic_home_view.dart';
import '../theming/app_layout.dart';

class ClassicLayout implements AppLayout {
  const ClassicLayout();

  @override
  Widget drawer() => const ClassicDrawer();

  @override
  Widget home() => const ClassicHomeView();
}
