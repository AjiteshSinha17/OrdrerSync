import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:test_app/features/profile/data/models/activity_notification_model.dart';
import 'package:test_app/features/profile/domain/repositories/profile_repository.dart';

// Events
abstract class NotificationEvent extends Equatable {
  const NotificationEvent();
  @override
  List<Object?> get props => [];
}

class LoadNotificationsEvent extends NotificationEvent {
  const LoadNotificationsEvent();
}

class AddNotificationEvent extends NotificationEvent {
  const AddNotificationEvent(this.notification);
  final ActivityNotificationModel notification;
  @override
  List<Object?> get props => [notification];
}

class ClearNotificationsEvent extends NotificationEvent {
  const ClearNotificationsEvent();
}

// State
abstract class NotificationState extends Equatable {
  const NotificationState();
  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  const NotificationLoaded({required this.notifications});
  final List<ActivityNotificationModel> notifications;

  @override
  List<Object?> get props => [notifications];
}

// Bloc
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc({required this.repository}) : super(NotificationInitial()) {
    on<LoadNotificationsEvent>(_onLoadNotifications);
    on<AddNotificationEvent>(_onAddNotification);
    on<ClearNotificationsEvent>(_onClearNotifications);
  }
  final ProfileRepository repository;

  Future<void> _onLoadNotifications(
    LoadNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    try {
      final feed = await repository.getActivityFeed();
      emit(NotificationLoaded(notifications: feed));
    } catch (_) {
      emit(const NotificationLoaded(notifications: []));
    }
  }

  Future<void> _onAddNotification(
    AddNotificationEvent event,
    Emitter<NotificationState> emit,
  ) async {
    await repository.addActivityNotification(event.notification);
    final feed = await repository.getActivityFeed();
    emit(NotificationLoaded(notifications: feed));
  }

  Future<void> _onClearNotifications(
    ClearNotificationsEvent event,
    Emitter<NotificationState> emit,
  ) async {
    await repository.clearActivityFeed();
    emit(const NotificationLoaded(notifications: []));
  }
}
