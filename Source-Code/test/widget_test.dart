import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servora/app.dart';
import 'package:servora/core/theme/app_colors.dart';
import 'package:servora/core/theme/app_theme.dart';

void main() {
  testWidgets('Servora renders the Home Screen with setup overview', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ServoraApp());

    expect(find.text('Servora'), findsOneWidget);
    expect(find.text('Welcome to Servora'), findsOneWidget);
    expect(find.text('Android Ready'), findsOneWidget);
    expect(find.text('Project Setup'), findsOneWidget);
    expect(find.text('Organized Structure'), findsOneWidget);
    expect(find.text('Android Configuration'), findsOneWidget);
    expect(find.text('Home Screen Ready'), findsOneWidget);
  });

  testWidgets('Servora Home Screen fits compact Android viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ServoraApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  test('AppTheme defines government-services colors, buttons, and cards', () {
    final theme = AppTheme.lightTheme;

    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.secondary, AppColors.secondary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.appBarTheme.backgroundColor, AppColors.primary);
    expect(theme.cardTheme.color, AppColors.surface);
    expect(theme.cardTheme.elevation, 0);
    expect(theme.elevatedButtonTheme.style, isNotNull);
    expect(theme.filledButtonTheme.style, isNotNull);
    expect(theme.outlinedButtonTheme.style, isNotNull);
    expect(theme.textButtonTheme.style, isNotNull);
  });
}
