import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servora/app.dart';
import 'package:servora/core/constants/app_constants.dart';
import 'package:servora/core/theme/app_colors.dart';
import 'package:servora/core/theme/app_theme.dart';

void main() {
  testWidgets(
    'SplashScreen shows logo, app name, tagline, then navigates to WelcomeScreen and HomeScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ServoraApp());

      expect(find.byIcon(Icons.account_balance_outlined), findsOneWidget);
      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text(AppConstants.appTagline), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text(AppConstants.welcomeTitle), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(find.text('Project Setup'), findsOneWidget);
      expect(find.text('Organized Structure'), findsOneWidget);
      expect(find.text('Android Configuration'), findsOneWidget);
      expect(find.text('Home Screen Ready'), findsOneWidget);
    },
  );

  testWidgets('Servora screens fit compact Android viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ServoraApp());
    await tester.pump(const Duration(seconds: 2));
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
