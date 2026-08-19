import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carebridge/main.dart';
import 'package:carebridge/core/theme/theme_provider.dart';
import 'package:carebridge/data/repositories/health_repository.dart';

void main() {
  testWidgets('CareBridge app launches and renders home dashboard elements', (WidgetTester tester) async {
    // Set standard mobile phone viewport
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final themeProvider = ThemeProvider();
    final healthRepository = HealthRepository();

    await tester.pumpWidget(CareBridgeApp(
      themeProvider: themeProvider,
      healthRepository: healthRepository,
    ));
    await tester.pumpAndSettle();

    // Verify App Title and Key CTAs
    expect(find.text('CareBridge'), findsWidgets);
    expect(find.text('Generate Doctor Brief'), findsWidgets);
    expect(find.text('Quick Actions'), findsOneWidget);
    expect(find.text("Today's Medications"), findsOneWidget);
    expect(find.text('Recent Symptoms'), findsOneWidget);
    expect(find.text('Recent Vitals'), findsOneWidget);

    // Verify Bottom Navigation items
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('Health'), findsOneWidget);
    expect(find.text('Doctor Brief'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });
}
