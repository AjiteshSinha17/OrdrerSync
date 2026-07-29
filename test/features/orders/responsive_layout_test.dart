import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:test_app/core/widgets/responsive_layout.dart';

void main() {
  testWidgets(
    'ResponsiveLayout selects phone, tablet, desktop widgets based on screen width',
    (WidgetTester tester) async {
      // 1. Phone width (400)
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveLayout(
            phone: Text('Phone Layout'),
            tablet: Text('Tablet Layout'),
            desktop: Text('Desktop Layout'),
          ),
        ),
      );

      expect(find.text('Phone Layout'), findsOneWidget);
      expect(find.text('Tablet Layout'), findsNothing);
      expect(find.text('Desktop Layout'), findsNothing);

      // 2. Tablet width (700)
      tester.view.physicalSize = const Size(700, 1000);
      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveLayout(
            phone: Text('Phone Layout'),
            tablet: Text('Tablet Layout'),
            desktop: Text('Desktop Layout'),
          ),
        ),
      );

      expect(find.text('Tablet Layout'), findsOneWidget);
      expect(find.text('Phone Layout'), findsNothing);

      // 3. Desktop width (1200)
      tester.view.physicalSize = const Size(1200, 1000);
      await tester.pumpWidget(
        const MaterialApp(
          home: ResponsiveLayout(
            phone: Text('Phone Layout'),
            tablet: Text('Tablet Layout'),
            desktop: Text('Desktop Layout'),
          ),
        ),
      );

      expect(find.text('Desktop Layout'), findsOneWidget);
    },
  );
}
