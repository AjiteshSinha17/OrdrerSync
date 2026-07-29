import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';

abstract class ConflictRepository {
  Future<void> resolveKeepLocal(ConflictItemModel conflict);
  Future<void> resolveKeepServer(ConflictItemModel conflict);
  Future<void> saveConflict(ConflictItemModel conflict);
  List<ConflictItemModel> getConflicts();
  Future<void> clearResolved();
}
