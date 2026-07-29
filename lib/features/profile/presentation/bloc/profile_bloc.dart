import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_app/features/profile/domain/entities/employee_profile.dart';
import 'package:test_app/features/profile/domain/repositories/profile_repository.dart';

// Events
abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class LoadProfileEvent extends ProfileEvent {
  const LoadProfileEvent();
}

class RefreshProfileStatsEvent extends ProfileEvent {
  const RefreshProfileStatsEvent({
    required this.total,
    required this.completed,
    required this.pending,
    required this.todaysDeliveries,
  });
  final int total;
  final int completed;
  final int pending;
  final int todaysDeliveries;

  @override
  List<Object?> get props => [total, completed, pending, todaysDeliveries];
}

// States
abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  const ProfileLoaded({required this.profile});
  final EmployeeProfile profile;

  @override
  List<Object?> get props => [profile];
}

class ProfileError extends ProfileState {
  const ProfileError({required this.message});
  final String message;

  @override
  List<Object?> get props => [message];
}

// Bloc
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({required this.repository}) : super(ProfileInitial()) {
    on<LoadProfileEvent>(_onLoadProfile);
    on<RefreshProfileStatsEvent>(_onRefreshProfileStats);
  }
  final ProfileRepository repository;

  Future<void> _onLoadProfile(
    LoadProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      final profile = await repository.getEmployeeProfile();
      emit(ProfileLoaded(profile: profile));
    } catch (e) {
      emit(ProfileError(message: e.toString()));
    }
  }

  Future<void> _onRefreshProfileStats(
    RefreshProfileStatsEvent event,
    Emitter<ProfileState> emit,
  ) async {
    if (state is ProfileLoaded) {
      final current = (state as ProfileLoaded).profile;
      final updated = EmployeeProfile(
        employeeId: current.employeeId,
        name: current.name,
        designation: current.designation,
        role: current.role,
        photoUrl: current.photoUrl,
        email: current.email,
        phone: current.phone,
        assignedRegion: current.assignedRegion,
        shift: current.shift,
        joinDate: current.joinDate,
        isOnline: current.isOnline,
        totalAssignedOrders: event.total,
        completedOrders: event.completed,
        pendingOrders: event.pending,
        todaysDeliveries: event.todaysDeliveries,
      );
      await repository.updateEmployeeProfile(updated);
      emit(ProfileLoaded(profile: updated));
    }
  }
}
