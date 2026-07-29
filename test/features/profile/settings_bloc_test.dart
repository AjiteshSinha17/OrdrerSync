import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_app/core/services/theme_service.dart';
import 'package:test_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:test_app/features/profile/presentation/bloc/settings_bloc.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

class MockThemeService extends Mock implements ThemeService {}

void main() {
  late MockProfileRepository mockRepository;
  late MockThemeService mockThemeService;

  setUpAll(() {
    registerFallbackValue(ThemeMode.system);
  });

  setUp(() {
    mockRepository = MockProfileRepository();
    mockThemeService = MockThemeService();

    when(() => mockRepository.getThemeMode()).thenAnswer((_) async => 'system');
    when(
      () => mockRepository.getLanguage(),
    ).thenAnswer((_) => Future.value('English'));
    when(
      () => mockRepository.getDevMode(),
    ).thenAnswer((_) => Future.value(false));
    when(
      () => mockRepository.getNotificationsEnabled(),
    ).thenAnswer((_) => Future.value(true));
    when(
      () => mockRepository.getAutoSyncEnabled(),
    ).thenAnswer((_) => Future.value(true));
    when(
      () => mockRepository.getSyncMobileData(),
    ).thenAnswer((_) => Future.value(true));

    when(() => mockRepository.setThemeMode(any())).thenAnswer((_) async {});
    when(() => mockRepository.setLanguage(any())).thenAnswer((_) async {});
    when(() => mockRepository.setDevMode(any())).thenAnswer((_) async {});
    when(
      () => mockRepository.setNotificationsEnabled(any()),
    ).thenAnswer((_) async {});
    when(
      () => mockRepository.setAutoSyncEnabled(any()),
    ).thenAnswer((_) async {});
    when(
      () => mockRepository.setSyncMobileData(any()),
    ).thenAnswer((_) async {});
    when(
      () => mockThemeService.updateThemeMode(any()),
    ).thenAnswer((_) async {});
  });

  group('SettingsBloc Tests', () {
    test('initial state has default settings', () {
      final bloc = SettingsBloc(
        repository: mockRepository,
        themeService: mockThemeService,
      );
      expect(bloc.state, const SettingsState());
      bloc.close();
    });

    blocTest<SettingsBloc, SettingsState>(
      'emits updated SettingsState when LoadSettingsEvent is added',
      build: () => SettingsBloc(
        repository: mockRepository,
        themeService: mockThemeService,
      ),
      act: (bloc) => bloc.add(const LoadSettingsEvent()),
      expect: () => [const SettingsState()],
    );

    blocTest<SettingsBloc, SettingsState>(
      'emits new themeMode when ChangeThemeEvent is added',
      build: () => SettingsBloc(
        repository: mockRepository,
        themeService: mockThemeService,
      ),
      act: (bloc) => bloc.add(const ChangeThemeEvent(ThemeMode.dark)),
      expect: () => [const SettingsState(themeMode: ThemeMode.dark)],
      verify: (_) {
        verify(() => mockRepository.setThemeMode('dark')).called(1);
        verify(
          () => mockThemeService.updateThemeMode(ThemeMode.dark),
        ).called(1);
      },
    );

    blocTest<SettingsBloc, SettingsState>(
      'emits new devMode state when ToggleDevModeEvent is added',
      build: () => SettingsBloc(
        repository: mockRepository,
        themeService: mockThemeService,
      ),
      act: (bloc) => bloc.add(const ToggleDevModeEvent(true)),
      expect: () => [const SettingsState(devModeEnabled: true)],
      verify: (_) {
        verify(() => mockRepository.setDevMode(true)).called(1);
      },
    );
  });
}
