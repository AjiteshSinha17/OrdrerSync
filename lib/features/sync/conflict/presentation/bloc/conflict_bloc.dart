import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_app/features/sync/conflict/domain/repositories/conflict_repository.dart';
import 'package:test_app/features/sync/conflict/presentation/bloc/conflict_event.dart';
import 'package:test_app/features/sync/conflict/presentation/bloc/conflict_state.dart';

class ConflictBloc extends Bloc<ConflictEvent, ConflictState> {
  ConflictBloc({required this.repository}) : super(ConflictInitial()) {
    on<LoadConflicts>(_onLoadConflicts);
    on<ResolveConflictKeepLocal>(_onResolveKeepLocal);
    on<ResolveConflictKeepServer>(_onResolveKeepServer);
    on<ClearResolvedConflicts>(_onClearResolved);
  }
  final ConflictRepository repository;

  void _onLoadConflicts(LoadConflicts event, Emitter<ConflictState> emit) {
    emit(ConflictLoading());
    try {
      final list = repository.getConflicts();
      emit(ConflictsLoaded(list));
    } catch (e) {
      emit(ConflictError(e.toString()));
    }
  }

  Future<void> _onResolveKeepLocal(
    ResolveConflictKeepLocal event,
    Emitter<ConflictState> emit,
  ) async {
    emit(ConflictLoading());
    try {
      await repository.resolveKeepLocal(event.conflict);
      final list = repository.getConflicts();
      emit(ConflictsLoaded(list));
    } catch (e) {
      emit(ConflictError(e.toString()));
    }
  }

  Future<void> _onResolveKeepServer(
    ResolveConflictKeepServer event,
    Emitter<ConflictState> emit,
  ) async {
    emit(ConflictLoading());
    try {
      await repository.resolveKeepServer(event.conflict);
      final list = repository.getConflicts();
      emit(ConflictsLoaded(list));
    } catch (e) {
      emit(ConflictError(e.toString()));
    }
  }

  Future<void> _onClearResolved(
    ClearResolvedConflicts event,
    Emitter<ConflictState> emit,
  ) async {
    emit(ConflictLoading());
    try {
      await repository.clearResolved();
      final list = repository.getConflicts();
      emit(ConflictsLoaded(list));
    } catch (e) {
      emit(ConflictError(e.toString()));
    }
  }
}
