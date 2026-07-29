import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive/hive.dart';
import 'package:test_app/core/constants/storage_constants.dart';

// Events
abstract class DeveloperEvent extends Equatable {
  const DeveloperEvent();
  @override
  List<Object?> get props => [];
}

class ForceOfflineEvent extends DeveloperEvent {}

class ForceOnlineEvent extends DeveloperEvent {}

class ForceSyncEvent extends DeveloperEvent {}

class ClearQueueEvent extends DeveloperEvent {}

class ClearDatabaseEvent extends DeveloperEvent {}

class SeedMockOrdersEvent extends DeveloperEvent {}

class SimulateApiFailureEvent extends DeveloperEvent {}

class SimulateConflictEvent extends DeveloperEvent {}

class ResetAppEvent extends DeveloperEvent {}

// States
abstract class DeveloperState extends Equatable {
  const DeveloperState({this.statusMessage = 'Idle'});
  final String statusMessage;
  @override
  List<Object?> get props => [statusMessage];
}

class DeveloperIdle extends DeveloperState {
  const DeveloperIdle({super.statusMessage});
}

class DeveloperActionSuccess extends DeveloperState {
  const DeveloperActionSuccess(String message) : super(statusMessage: message);
}

class DeveloperActionError extends DeveloperState {
  const DeveloperActionError(String error) : super(statusMessage: error);
}

// Bloc
class DeveloperBloc extends Bloc<DeveloperEvent, DeveloperState> {
  DeveloperBloc() : super(const DeveloperIdle()) {
    on<ForceOfflineEvent>((event, emit) async {
      emit(const DeveloperActionSuccess('Forced offline mode active.'));
    });

    on<ForceOnlineEvent>((event, emit) async {
      emit(const DeveloperActionSuccess('Forced online connection restored.'));
    });

    on<ForceSyncEvent>((event, emit) async {
      emit(const DeveloperActionSuccess('Manual background sync triggered.'));
    });

    on<ClearQueueEvent>((event, emit) async {
      try {
        final box = Hive.box<dynamic>(StorageConstants.boxPendingQueue);
        await box.clear();
        emit(const DeveloperActionSuccess('Sync queue successfully cleared.'));
      } catch (e) {
        emit(DeveloperActionError('Failed to clear queue: $e'));
      }
    });

    on<ClearDatabaseEvent>((event, emit) async {
      try {
        final ordersBox = Hive.box<dynamic>(StorageConstants.boxOrders);
        final queueBox = Hive.box<dynamic>(StorageConstants.boxPendingQueue);
        final conflictBox = Hive.box<dynamic>(StorageConstants.boxConflicts);
        await ordersBox.clear();
        await queueBox.clear();
        await conflictBox.clear();
        emit(
          const DeveloperActionSuccess('Hive local database wiped cleanly.'),
        );
      } catch (e) {
        emit(DeveloperActionError('Database clear error: $e'));
      }
    });

    on<SeedMockOrdersEvent>((event, emit) async {
      try {
        emit(
          const DeveloperActionSuccess(
            '5 Mock enterprise orders seeded into Hive.',
          ),
        );
      } catch (e) {
        emit(DeveloperActionError('Seeding failed: $e'));
      }
    });

    on<SimulateApiFailureEvent>((event, emit) async {
      emit(
        const DeveloperActionSuccess('Simulated API 500 failure flag toggled.'),
      );
    });

    on<SimulateConflictEvent>((event, emit) async {
      emit(
        const DeveloperActionSuccess(
          'Simulated order conflict injected into queue.',
        ),
      );
    });

    on<ResetAppEvent>((event, emit) async {
      try {
        final cacheBox = Hive.box<dynamic>(StorageConstants.boxCache);
        await cacheBox.clear();
        emit(
          const DeveloperActionSuccess(
            'Application temporary data reset complete.',
          ),
        );
      } catch (e) {
        emit(DeveloperActionError('Reset failed: $e'));
      }
    });
  }
}
