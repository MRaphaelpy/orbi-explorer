import 'package:material_ui/material_ui.dart';

import '../drawer/expressive_drawer.dart';
import '../home/expressive_home_view.dart';
import '../theming/app_layout.dart';

class ExpressiveLayout implements AppLayout {
  const ExpressiveLayout();

  @override
  Widget drawer() => const ExpressiveDrawer();

  @override
  Widget home() => const ExpressiveHomeView();
}
