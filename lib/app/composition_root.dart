import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/android/android_app_catalog.dart';
import '../data/android/android_media_store.dart';
import '../data/android/android_storage.dart';
import '../data/android/native_channel.dart';
import '../data/local/composite_file_system.dart';
import '../data/local/folder_trash_repository.dart';
import '../data/local/local_file_system.dart';
import '../data/system/plugin_file_launcher.dart';
import '../data/system/shared_prefs_store.dart';
import '../domain/entities/storage_volume.dart';
import '../domain/ports/app_catalog.dart';
import '../domain/ports/file_launcher.dart';
import '../domain/ports/file_system.dart';
import '../domain/ports/storage.dart';
import '../domain/ports/trash_repository.dart';
import '../features/actions/builtin_actions.dart';
import '../features/actions/file_action.dart';
import '../features/analyzer/storage_analyzer.dart';
import '../features/layout/classic_layout.dart';
import '../features/layout/expressive_layout.dart';
import '../features/library/category_repository.dart';
import '../features/navigation/window_manager.dart';
import '../features/operations/clipboard.dart';
import '../features/operations/file_operations.dart';
import '../features/operations/services/archive_service.dart';
import '../features/operations/services/delete_service.dart';
import '../features/operations/services/transfer_service.dart';
import '../features/search/search_service.dart';
import '../features/search/strategies/es_style_planner.dart';
import '../features/search/strategies/file_walk_source.dart';
import '../features/search/strategies/media_index_source.dart';
import '../features/settings/app_settings.dart';
import '../features/storage/volumes_controller.dart';
import '../features/theming/app_theme.dart';
import '../features/theming/classic_es_theme.dart';
import '../features/theming/material_expressive_theme.dart';
import '../features/theming/orbi_theme.dart';
import '../features/viewers/file_opener.dart';
import '../features/viewers/openers.dart';

Future<List<SingleChildWidget>> buildProviders() async {
  const native = NativeChannel();
  final settings = AppSettings(SharedPrefsStore(await SharedPreferences.getInstance()));
  final cacheDir = (await getApplicationSupportDirectory()).path;

  const storage = AndroidStorage(native);
  final volumes = VolumesController(storage);
  List<StorageVolume> getVolumes() => volumes.list;

  const FileSystemProvider fs = CompositeFileSystem([LocalFileSystem()]);
  final mediaStore = AndroidMediaStore(native, getVolumes);
  final trash = FolderTrashRepository(getVolumes);
  const launcher = PluginFileLauncher();
  const archive = ArchiveService();

  final walk = FileWalkSource(excludedDirNames: const [FolderTrashRepository.dirName]);
  final search = SearchService(
    EsStylePlanner(mediaStore, indexSource: MediaIndexSource(mediaStore), walkSource: walk),
    exclude: trash.isTrashPath,
  );

  final ops = FileOperations(
    fs: fs,
    transfer: const TransferService(fs),
    delete: DeleteService(fs, trash),
    archive: archive,
    trash: trash,
    scanner: mediaStore,
  );
  final clipboard = FileClipboard();
  final windows = WindowManager();

  final openers = OpenerRegistry(
    const [ImageOpener(), MediaOpener(), TextOpener(), ArchiveOpener()],
    fallback: const ExternalOpener(launcher),
  );

  final actions = ActionRegistry([
    CopyAction(clipboard),
    CutAction(clipboard),
    DeleteAction(ops, settings),
    RenameAction(ops),
    const SelectAllAction(),
    const ShareAction(launcher),
    CompressAction(ops, fs),
    ExtractAction(ops, fs),
    OpenAsAction(openers),
    FavoriteAction(settings),
    OpenInNewWindowAction(windows),
    const CopyPathAction(),
    const PropertiesAction(fs),
  ]);

  return [
    Provider<FileSystemProvider>.value(value: fs),
    Provider<StoragePermission>.value(value: storage),
    Provider<TrashRepository>.value(value: trash),
    Provider<AppCatalog>.value(value: AndroidAppCatalog(native)),
    Provider<FileLauncher>.value(value: launcher),
    Provider<ArchiveService>.value(value: archive),
    Provider<SearchService>.value(value: search),
    Provider<CategoryRepository>.value(value: CategoryRepository(search, fs, cacheDir)),
    Provider<StorageAnalyzer>.value(value: const StorageAnalyzer(excludedDirNames: [FolderTrashRepository.dirName])),
    Provider<OpenerRegistry>.value(value: openers),
    Provider<ActionRegistry>.value(value: actions),
    Provider<ThemeRegistry>.value(
      value: const ThemeRegistry([
        OrbiTheme(layout: ClassicLayout()),
        ClassicEsTheme(layout: ClassicLayout()),
        MaterialExpressiveTheme(layout: ExpressiveLayout()),
      ]),
    ),
    ChangeNotifierProvider.value(value: settings),
    ChangeNotifierProvider.value(value: volumes),
    ChangeNotifierProvider.value(value: windows),
    ChangeNotifierProvider.value(value: clipboard),
    ChangeNotifierProvider.value(value: ops),
  ];
}
