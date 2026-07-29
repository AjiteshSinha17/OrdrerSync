import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_app/core/config/injection_container.dart';
import 'package:test_app/core/database/hive_service.dart';
import 'package:test_app/features/orders/presentation/pages/analytics_page.dart';

class MockBox extends Mock implements Box<dynamic> {}

class MockHiveService extends Mock implements HiveService {}

void main() {
  late MockBox mockOrdersBox;
  late MockBox mockQueueBox;
  late MockHiveService mockHiveService;

  setUp(() {
    sl.reset();
    Animate.defaultDuration = Duration.zero;

    mockOrdersBox = MockBox();
    mockQueueBox = MockBox();
    mockHiveService = MockHiveService();

    when(() => mockOrdersBox.values).thenReturn([]);
    when(() => mockOrdersBox.watch()).thenAnswer((_) => const Stream.empty());
    when(() => mockQueueBox.values).thenReturn([]);
    when(() => mockQueueBox.watch()).thenAnswer((_) => const Stream.empty());

    when(() => mockHiveService.ordersBox).thenReturn(mockOrdersBox);
    when(() => mockHiveService.pendingQueueBox).thenReturn(mockQueueBox);

    sl
      ..registerLazySingleton<HiveService>(() => mockHiveService)
      ..registerLazySingleton<Box<dynamic>>(() => mockOrdersBox);
  });

  testWidgets('AnalyticsPage renders sections and empty chart state cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AnalyticsPage()));

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Enterprise Analytics'), findsOneWidget);
    expect(find.text('Key Metrics Overview'), findsOneWidget);
    expect(find.text('No orders to visualize'), findsOneWidget);
  });
}
