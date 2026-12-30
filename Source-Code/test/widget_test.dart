import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:servora/app.dart';
import 'package:servora/core/constants/app_constants.dart';
import 'package:servora/core/theme/app_colors.dart';
import 'package:servora/core/theme/app_theme.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/screens/application_form_screen.dart';
import 'package:servora/screens/application_history_screen.dart';
import 'package:servora/screens/application_tracking_screen.dart';
import 'package:servora/screens/community_screen.dart';
import 'package:servora/screens/create_post_screen.dart';
import 'package:servora/screens/login_screen.dart';
import 'package:servora/screens/notifications_screen.dart';
import 'package:servora/screens/profile_screen.dart';
import 'package:servora/screens/service_search_screen.dart';
import 'package:servora/widgets/application_form.dart';
import 'package:servora/screens/register_screen.dart';
import 'package:servora/services/application_service.dart';
import 'package:servora/services/auth_service.dart';
import 'package:servora/services/community_service.dart';
import 'package:servora/storage/application_storage.dart';
import 'package:servora/storage/community_storage.dart';
import 'package:servora/storage/session_storage.dart';
import 'package:servora/storage/user_storage.dart';

void main() {
  setUp(() async {
    AuthService.instance = AuthService(
      storage: InMemoryUserStorage(),
      sessionStorage: InMemorySessionStorage(),
    );
    ApplicationService.instance = ApplicationService(
      storage: InMemoryApplicationStorage(),
    );
    CommunityService.instance = CommunityService(
      storage: InMemoryCommunityStorage(),
    );
  });
  testWidgets(
    'SplashScreen navigates to WelcomeScreen with branding, intro, Login, and Register buttons',
    (WidgetTester tester) async {
      await tester.pumpWidget(const ServoraApp());

      expect(find.byIcon(Icons.account_balance_outlined), findsOneWidget);
      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text(AppConstants.appTagline), findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text(AppConstants.appName), findsOneWidget);
      expect(find.text('Digital Citizen Services'), findsOneWidget);
      expect(find.text(AppConstants.welcomeTitle), findsOneWidget);
      expect(find.text('Explore Services'), findsOneWidget);
      expect(find.text('Track Requests'), findsOneWidget);
      expect(find.text('Trusted Experience'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
      expect(find.widgetWithText(OutlinedButton, 'Register'), findsOneWidget);

      await tester.ensureVisible(find.text('Continue to Home'));
      await tester.tap(find.text('Continue to Home'));
      await tester.pumpAndSettle();

      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Service Categories'), findsOneWidget);
      expect(find.text('Available Services'), findsOneWidget);
    },
  );

  testWidgets('RegisterScreen validates required and matching fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const RegisterScreen()),
    );

    final submitButton = find.widgetWithText(ElevatedButton, 'Create Account');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter a username.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your phone number.'), findsOneWidget);
    expect(find.text('Please enter a password.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Asha Rao',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'asha_rao',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'asha@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '+1 555 010 1234',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'SecurePass123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'DifferentPass',
    );

    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'SecurePass123',
    );
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Account created successfully.'), findsOneWidget);
  });

  testWidgets(
    'LoginScreen validates credentials, shows forgot password feedback, and navigates to HomeScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const LoginScreen()),
      );

      final loginButton = find.widgetWithText(ElevatedButton, 'Login');
      await tester.tap(loginButton);
      await tester.pump();

      expect(find.text('Please enter a username.'), findsOneWidget);
      expect(find.text('Please enter a password.'), findsOneWidget);

      await tester.tap(find.text('Forgot Password?'));
      await tester.pump();
      expect(
        find.text('Password recovery will be available soon.'),
        findsOneWidget,
      );

      await AuthService.instance.register(
        name: 'Asha Rao',
        username: 'asha_rao',
        email: 'asha@example.com',
        phone: '+1 555 010 1234',
        password: 'SecurePass123',
        confirmPassword: 'SecurePass123',
      );
      await AuthService.instance.logout();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Username'),
        'asha_rao',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'SecurePass123',
      );
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Service Categories'), findsOneWidget);
      expect(find.text('Available Services'), findsOneWidget);
    },
  );

  testWidgets(
    'Password visibility toggles work on Login and Register screens',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const LoginScreen()),
      );

      expect(find.byTooltip('Show password'), findsOneWidget);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(find.byTooltip('Hide password'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const RegisterScreen()),
      );

      expect(find.byTooltip('Show password'), findsOneWidget);
      expect(find.byTooltip('Show confirm password'), findsOneWidget);

      await tester.tap(find.byTooltip('Show password'));
      await tester.tap(find.byTooltip('Show confirm password'));
      await tester.pump();

      expect(find.byTooltip('Hide password'), findsOneWidget);
      expect(find.byTooltip('Hide confirm password'), findsOneWidget);
    },
  );

  testWidgets(
    'Password visibility toggles work on Login and Register screens',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const LoginScreen()),
      );

      expect(find.byTooltip('Show password'), findsOneWidget);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pump();
      expect(find.byTooltip('Hide password'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const RegisterScreen()),
      );

      expect(find.byTooltip('Show password'), findsOneWidget);
      expect(find.byTooltip('Show confirm password'), findsOneWidget);

      await tester.tap(find.byTooltip('Show password'));
      await tester.tap(find.byTooltip('Show confirm password'));
      await tester.pump();

      expect(find.byTooltip('Hide password'), findsOneWidget);
      expect(find.byTooltip('Hide confirm password'), findsOneWidget);
    },
  );

  testWidgets(
    'SplashScreen restores active session to HomeScreen and logout returns to WelcomeScreen',
    (WidgetTester tester) async {
      await AuthService.instance.register(
        name: 'Asha Rao',
        username: 'asha_rao',
        email: 'asha@example.com',
        phone: '+1 555 010 1234',
        password: 'SecurePass123',
        confirmPassword: 'SecurePass123',
      );

      await tester.pumpWidget(const ServoraApp());
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Service Categories'), findsOneWidget);
      expect(find.text('Available Services'), findsOneWidget);

      await tester.tap(find.byTooltip('More options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Digital Citizen Services'), findsOneWidget);
      expect(AuthService.instance.currentUser, isNull);
    },
  );

  testWidgets(
    'HomeScreen lists core service categories and navigates to ServiceDetailScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const ServoraApp()),
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Continue to Home'));
      await tester.tap(find.text('Continue to Home'));
      await tester.pumpAndSettle();

      expect(find.text('Identity Services'), findsOneWidget);
      expect(find.text('Certificates'), findsOneWidget);
      expect(find.text('Welfare Schemes'), findsOneWidget);
      expect(find.text('Public Services'), findsOneWidget);
      expect(find.text('Aadhaar Services'), findsOneWidget);
      expect(find.text('PAN Card Services'), findsOneWidget);
      expect(find.text('Voter ID Services'), findsOneWidget);

      await tester.ensureVisible(find.text('Birth Certificate'));
      await tester.tap(find.text('Birth Certificate'));
      await tester.pumpAndSettle();

      expect(find.text('Eligibility'), findsOneWidget);
      expect(find.text('Required Documents'), findsOneWidget);
      expect(find.text('Procedure'), findsOneWidget);
      expect(find.text('Official Link'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Apply Now'), findsOneWidget);

      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Apply Now'),
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Apply Now'));
      await tester.pumpAndSettle();

      expect(find.text('Check Eligibility'), findsOneWidget);
      expect(find.text('Prepare Documents'), findsOneWidget);
      expect(find.text('Application Steps'), findsOneWidget);
    },
  );

  testWidgets('ApplicationFormScreen validates personal details and submits', (
    WidgetTester tester,
  ) async {
    final service = ServiceRepository.services.first;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ApplicationFormScreen(service: service),
      ),
    );

    final submitButton = find.widgetWithText(
      ElevatedButton,
      'Submit Application',
    );
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    expect(find.text('Please enter your full name.'), findsOneWidget);
    expect(find.text('Please enter your date of birth.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your phone number.'), findsOneWidget);
    expect(find.text('Please enter your residential address.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Asha Rao',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Date of Birth'),
      '1995-08-15',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Address'),
      'asha@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone Number'),
      '+91 98765 43210',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Residential Address'),
      '12 MG Road, Bengaluru 560001',
    );

    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('Application Submitted'), findsOneWidget);
    expect(find.text('Reference Number'), findsOneWidget);
    expect(find.textContaining('SRV-'), findsOneWidget);
  });

  testWidgets(
    'ApplicationTrackingScreen displays reference numbers, dates, and demo status',
    (WidgetTester tester) async {
      final submitted = await ApplicationService.instance.submit(
        service: ServiceRepository.services.first,
        formData: const ApplicationFormData(
          fullName: 'Asha Rao',
          dateOfBirth: '1995-08-15',
          email: 'asha@example.com',
          phone: '+91 98765 43210',
          address: '12 MG Road, Bengaluru 560001',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ApplicationTrackingScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Demo Status:'), findsOneWidget);
      expect(find.text('Ref: ${submitted.referenceNumber}'), findsOneWidget);
      expect(find.text('Submitted (Demo)'), findsOneWidget);
      expect(find.textContaining('Submitted: '), findsOneWidget);
    },
  );

  testWidgets(
    'ApplicationHistoryScreen lists saved applications with dates, refs, and statuses',
    (WidgetTester tester) async {
      final saved = await ApplicationService.instance.submit(
        service: ServiceRepository.services.first,
        formData: const ApplicationFormData(
          fullName: 'Asha Rao',
          dateOfBirth: '1995-08-15',
          email: 'asha@example.com',
          phone: '+91 98765 43210',
          address: '12 MG Road, Bengaluru 560001',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ApplicationHistoryScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Application History'), findsOneWidget);
      expect(find.text(saved.serviceTitle), findsOneWidget);
      expect(find.text('Ref: ${saved.referenceNumber}'), findsOneWidget);
      expect(find.text('Submitted'), findsOneWidget);
      expect(find.textContaining('Date: '), findsOneWidget);
    },
  );

  testWidgets(
    'CommunityScreen displays discussions, author details, and post cards',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.lightTheme, home: const CommunityScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Community'), findsOneWidget);
      expect(
        find.text('Tips for faster Aadhaar address update'),
        findsOneWidget,
      );
      expect(find.text('Ananya Nair'), findsOneWidget);
      expect(find.text('12 replies'), findsOneWidget);
    },
  );

  testWidgets('CreatePostScreen validates title and description and submits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const CreatePostScreen()),
    );

    final publishButton = find.widgetWithText(ElevatedButton, 'Publish Post');
    await tester.ensureVisible(publishButton);
    await tester.tap(publishButton);
    await tester.pump();

    expect(find.text('Please enter a post title.'), findsOneWidget);
    expect(find.text('Please enter a description.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Post Title'),
      'Voter ID verification tips',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Keep your address proof ready before the officer visit.',
    );

    await tester.ensureVisible(publishButton);
    await tester.tap(publishButton);
    await tester.pumpAndSettle();

    expect(find.text('Post published to Community.'), findsOneWidget);
  });

  testWidgets('ProfileScreen edits and saves details and logs out', (
    WidgetTester tester,
  ) async {
    await AuthService.instance.register(
      name: 'Asha Rao',
      username: 'asha_rao',
      email: 'asha@example.com',
      phone: '+91 98765 43210',
      password: 'SecurePass123',
      confirmPassword: 'SecurePass123',
    );

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const ProfileScreen()),
    );

    expect(find.text('@asha_rao'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Asha K. Rao',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Profile updated successfully.'), findsOneWidget);
    expect(AuthService.instance.currentUser?.name, 'Asha K. Rao');

    await tester.tap(find.widgetWithText(OutlinedButton, 'Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Digital Citizen Services'), findsOneWidget);
    expect(AuthService.instance.currentUser, isNull);
  });

  testWidgets('NotificationsScreen displays and marks notifications as read', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: const NotificationsScreen(),
      ),
    );

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Welcome to Servora'), findsOneWidget);
    expect(find.text('Mark all read'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pump();

    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets(
    'ServiceSearchScreen filters services and navigates to ServiceDetailScreen',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ServiceSearchScreen(),
        ),
      );

      await tester.enterText(find.byType(TextField), 'PAN');
      await tester.pump();

      expect(find.text('PAN Card Services'), findsOneWidget);
      expect(find.text('Birth Certificate'), findsNothing);

      await tester.tap(find.text('PAN Card Services'));
      await tester.pumpAndSettle();

      expect(find.text('Eligibility'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Apply Now'), findsOneWidget);
    },
  );

  testWidgets('Servora WelcomeScreen fits compact Android viewport', (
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

  testWidgets('HomeScreen and CommunityScreen fit compact Android viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ServoraApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Continue to Home'));
    await tester.tap(find.text('Continue to Home'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Community').last);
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
