import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_app/features/profile/data/models/activity_notification_model.dart';
import 'package:test_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:test_app/features/profile/presentation/bloc/notification_bloc.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

final _testFeed = [
  ActivityNotificationModel(
    id: '1',
    title: 'Manual Sync Completed',
    description: 'All 14 pending queue items successfully synchronized.',
    timestamp: DateTime(2026, 1, 1, 10),
    type: NotificationType.sync,
  ),
];

void main() {
  late MockProfileRepository mockRepository;

  setUp(() {
    mockRepository = MockProfileRepository();
    when(
      () => mockRepository.getActivityFeed(),
    ).thenAnswer((_) async => _testFeed);
    when(() => mockRepository.clearActivityFeed()).thenAnswer((_) async {});
  });

  group('NotificationBloc Tests', () {
    test('initial state is NotificationInitial', () {
      final bloc = NotificationBloc(repository: mockRepository);
      expect(bloc.state, NotificationInitial());
      bloc.close();
    });

    blocTest<NotificationBloc, NotificationState>(
      'emits [NotificationLoading, NotificationLoaded] when LoadNotificationsEvent is added',
      build: () => NotificationBloc(repository: mockRepository),
      act: (bloc) => bloc.add(const LoadNotificationsEvent()),
      expect: () => [
        NotificationLoading(),
        NotificationLoaded(notifications: _testFeed),
      ],
    );

    blocTest<NotificationBloc, NotificationState>(
      'emits NotificationLoaded with empty feed when ClearNotificationsEvent is added',
      build: () => NotificationBloc(repository: mockRepository),
      act: (bloc) => bloc.add(const ClearNotificationsEvent()),
      expect: () => [const NotificationLoaded(notifications: [])],
      verify: (_) {
        verify(() => mockRepository.clearActivityFeed()).called(1);
      },
    );
  });
}
