import '../entities/trash_item.dart';

abstract interface class TrashRepository {
  bool isTrashPath(String path);

  Future<void> moveToTrash(List<String> paths);
  Future<List<TrashItem>> list();

  Future<String> restore(TrashItem item);
  Future<void> deleteForever(TrashItem item);
}
