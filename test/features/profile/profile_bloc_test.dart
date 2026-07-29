import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_app/features/profile/data/models/employee_profile_model.dart';
import 'package:test_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:test_app/features/profile/presentation/bloc/profile_bloc.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockProfileRepository mockRepository;
  late ProfileBloc profileBloc;

  setUpAll(() {
    registerFallbackValue(EmployeeProfileModel.defaultProfile);
  });

  setUp(() {
    mockRepository = MockProfileRepository();
    when(
      () => mockRepository.getEmployeeProfile(),
    ).thenAnswer((_) async => EmployeeProfileModel.defaultProfile);
    when(
      () => mockRepository.updateEmployeeProfile(any()),
    ).thenAnswer((_) async {});

    profileBloc = ProfileBloc(repository: mockRepository);
  });

  tearDown(() {
    profileBloc.close();
  });

  group('ProfileBloc Tests', () {
    test('initial state is ProfileInitial', () {
      expect(profileBloc.state, ProfileInitial());
    });

    blocTest<ProfileBloc, ProfileState>(
      'emits [ProfileLoading, ProfileLoaded] when LoadProfileEvent is added',
      build: () => profileBloc,
      act: (bloc) => bloc.add(const LoadProfileEvent()),
      expect: () => [
        ProfileLoading(),
        const ProfileLoaded(profile: EmployeeProfileModel.defaultProfile),
      ],
      verify: (_) {
        verify(() => mockRepository.getEmployeeProfile()).called(1);
      },
    );
  });
}
