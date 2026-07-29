import 'package:equatable/equatable.dart';
import 'package:test_app/features/sync/conflict/data/models/conflict_item_model.dart';

abstract class ConflictState extends Equatable {
  const ConflictState();

  @override
  List<Object?> get props => [];
}

class ConflictInitial extends ConflictState {}

class ConflictLoading extends ConflictState {}

class ConflictsLoaded extends ConflictState {
  const ConflictsLoaded(this.conflicts);
  final List<ConflictItemModel> conflicts;

  @override
  List<Object?> get props => [conflicts];
}

class ConflictOperationSuccess extends ConflictState {}

class ConflictError extends ConflictState {
  const ConflictError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
