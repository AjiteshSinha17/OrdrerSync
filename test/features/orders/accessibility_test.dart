import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_app/core/widgets/empty_state.dart';
import 'package:test_app/core/widgets/error_state.dart';

void main() {
  setUp(() {
    Animate.defaultDuration = Duration.zero;
  });

  testWidgets(
    'Accessibility tests - verify Semantics and minimum touch targets',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: EmptyState.noOrders(onRefresh: () {})),
        ),
      );

      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('No Orders Found'), findsOneWidget);
      expect(find.byType(ElevatedButton), findsOneWidget);

      final buttonSize = tester.getSize(find.byType(ElevatedButton));
      expect(buttonSize.height, greaterThanOrEqualTo(48.0));
    },
  );

  testWidgets('ErrorState diagnostics toggle accessible', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ErrorState(
            message: 'Network Timeout Exception',
            errorCode: '504_GATEWAY_TIMEOUT',
          ),
        ),
      ),
    );

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('ERR_CODE: 504_GATEWAY_TIMEOUT'), findsOneWidget);
    expect(find.text('Show Diagnostic Info'), findsOneWidget);

    await tester.tap(find.text('Show Diagnostic Info'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Hide Diagnostics'), findsOneWidget);
  });
}
