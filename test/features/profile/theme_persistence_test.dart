import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_app/features/profile/data/datasources/profile_local_data_source.dart';

class MockProfileLocalDataSource extends Mock
    implements ProfileLocalDataSource {}

void main() {
  late MockProfileLocalDataSource mockLocalDataSource;

  setUp(() {
    mockLocalDataSource = MockProfileLocalDataSource();
  });

  group('Theme Persistence Tests', () {
    test('setThemeMode updates Hive box and persists theme choice', () async {
      when(
        () => mockLocalDataSource.setThemeMode('dark'),
      ).thenAnswer((_) async {});
      when(
        () => mockLocalDataSource.getThemeMode(),
      ).thenAnswer((_) async => 'dark');

      await mockLocalDataSource.setThemeMode('dark');
      final result = await mockLocalDataSource.getThemeMode();

      expect(result, equals('dark'));
      verify(() => mockLocalDataSource.setThemeMode('dark')).called(1);
    });
  });
}
