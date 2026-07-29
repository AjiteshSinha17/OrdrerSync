import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_app/features/profile/presentation/bloc/developer_bloc.dart';

void main() {
  late DeveloperBloc developerBloc;

  setUp(() {
    developerBloc = DeveloperBloc();
  });

  tearDown(() {
    developerBloc.close();
  });

  group('DeveloperBloc Tests', () {
    test('initial state is DeveloperIdle', () {
      expect(developerBloc.state, const DeveloperIdle());
    });

    blocTest<DeveloperBloc, DeveloperState>(
      'emits DeveloperActionSuccess when ForceOfflineEvent is added',
      build: () => developerBloc,
      act: (bloc) => bloc.add(ForceOfflineEvent()),
      expect: () => [
        const DeveloperActionSuccess('Forced offline mode active.'),
      ],
    );

    blocTest<DeveloperBloc, DeveloperState>(
      'emits DeveloperActionSuccess when SeedMockOrdersEvent is added',
      build: () => developerBloc,
      act: (bloc) => bloc.add(SeedMockOrdersEvent()),
      expect: () => [
        const DeveloperActionSuccess(
          '5 Mock enterprise orders seeded into Hive.',
        ),
      ],
    );
  });
}
