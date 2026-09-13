import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../domain/ports/storage.dart';
import '../features/storage/volumes_controller.dart';
import '../features/theming/components/app_components.dart';
import '../l10n/l10n.dart';

class PermissionGate extends StatefulWidget {
  final Widget child;
  const PermissionGate({super.key, required this.child});

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> with WidgetsBindingObserver {
  bool? _granted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final ok = await context.read<StoragePermission>().isGranted();
    if (ok && mounted) await context.read<VolumesController>().refresh();
    if (mounted) setState(() => _granted = ok);
  }

  @override
  Widget build(BuildContext context) {
    final granted = _granted;
    if (granted == null) return const Scaffold(body: AppLoading());
    if (granted) return widget.child;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.folder_open_rounded, size: 88, color: theme.colorScheme.primary),
              const SizedBox(height: 24),
              Text(context.l10n.appName, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(
                context.l10n.permissionMessage,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              AppButton(
                label: context.l10n.grantAccess,
                icon: Icons.lock_open_rounded,
                onPressed: context.read<StoragePermission>().request,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
