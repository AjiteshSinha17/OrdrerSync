import 'package:equatable/equatable.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';

abstract class ConflictEvent extends Equatable {
  const ConflictEvent();

  @override
  List<Object?> get props => [];
}

class LoadConflicts extends ConflictEvent {}

class ResolveConflictKeepLocal extends ConflictEvent {
  const ResolveConflictKeepLocal(this.conflict);
  final ConflictItemModel conflict;

  @override
  List<Object?> get props => [conflict];
}

class ResolveConflictKeepServer extends ConflictEvent {
  const ResolveConflictKeepServer(this.conflict);
  final ConflictItemModel conflict;

  @override
  List<Object?> get props => [conflict];
}

class ClearResolvedConflicts extends ConflictEvent {}
