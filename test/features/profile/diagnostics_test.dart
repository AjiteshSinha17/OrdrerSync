import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/core/services/connectivity_service.dart';
import 'package:test_app/core/services/theme_service.dart';
import 'package:test_app/core/widgets/performance_monitor_widget.dart';

class MockBox extends Mock implements Box<dynamic> {}

class MockHiveService extends Mock implements HiveService {}

class MockThemeService extends ChangeNotifier implements ThemeService {
  @override
  bool get isDarkMode => false;
  @override
  ThemeMode get themeMode => ThemeMode.light;
  @override
  Future<void> updateThemeMode(ThemeMode mode) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  late MockBox mockOrdersBox;
  late MockBox mockQueueBox;
  late MockBox mockConflictsBox;
  late MockBox mockSettingsBox;
  late MockHiveService mockHiveService;
  late MockThemeService mockThemeService;
  late MockConnectivityService mockConnectivityService;

  setUp(() {
    sl.reset();
    Animate.defaultDuration = Duration.zero;

    PackageInfo.setMockInitialValues(
      appName: 'OrderSync',
      packageName: 'com.ordersync.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );

    mockOrdersBox = MockBox();
    mockQueueBox = MockBox();
    mockConflictsBox = MockBox();
    mockSettingsBox = MockBox();
    mockHiveService = MockHiveService();
    mockThemeService = MockThemeService();
    mockConnectivityService = MockConnectivityService();

    when(() => mockOrdersBox.values).thenReturn([]);
    when(() => mockOrdersBox.watch()).thenAnswer((_) => const Stream.empty());
    when(() => mockQueueBox.length).thenReturn(0);
    when(() => mockQueueBox.values).thenReturn([]);
    when(() => mockQueueBox.watch()).thenAnswer((_) => const Stream.empty());
    when(() => mockConflictsBox.values).thenReturn([]);
    when(
      () => mockConflictsBox.watch(),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => mockSettingsBox.get(
        any<dynamic>(),
        defaultValue: any<dynamic>(named: 'defaultValue'),
      ),
    ).thenReturn('light');
    when(() => mockSettingsBox.watch()).thenAnswer((_) => const Stream.empty());

    when(() => mockHiveService.ordersBox).thenReturn(mockOrdersBox);
    when(() => mockHiveService.pendingQueueBox).thenReturn(mockQueueBox);
    when(() => mockHiveService.conflictsBox).thenReturn(mockConflictsBox);
    when(() => mockHiveService.settingsBox).thenReturn(mockSettingsBox);
    when(
      () => mockConnectivityService.onConnectivityChanged,
    ).thenAnswer((_) => Stream.value(true));

    sl
      ..registerLazySingleton<HiveService>(() => mockHiveService)
      ..registerLazySingleton<ThemeService>(() => mockThemeService)
      ..registerLazySingleton<ConnectivityService>(
        () => mockConnectivityService,
      );
  });

  testWidgets('PerformanceMonitorWidget renders child correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: PerformanceMonitorWidget(
          enabled: false,
          child: Text('Diagnostics Target'),
        ),
      ),
    );

    expect(find.text('Diagnostics Target'), findsOneWidget);
    expect(find.byType(PerformanceMonitorWidget), findsOneWidget);
  });

  testWidgets(
    'PerformanceMonitorWidget displays performance overlay when enabled',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: PerformanceMonitorWidget(child: Text('Diagnostics Active')),
        ),
      );

      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Diagnostics Active'), findsOneWidget);
      expect(find.textContaining('FPS:'), findsOneWidget);
    },
  );
}
