import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:service/app/service_app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows onboarding flow content', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    expect(find.text('Welcome to\nMobile Service'), findsOneWidget);
    expect(find.text('Next >'), findsOneWidget);
  });

  testWidgets('navigates to login from final onboarding screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
  });

  testWidgets('login button opens user screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    expect(find.text('Hello, Alex'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);
  });

  testWidgets('admin credentials open admin screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    expect(find.text('Admin Panel'), findsOneWidget);
    expect(find.text('Overview'), findsOneWidget);
  });

  testWidgets('admin screen shows bottom navigation tabs', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsWidgets);
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Team'), findsOneWidget);
    expect(find.text('Support'), findsOneWidget);
  });

  testWidgets('admin can switch to bookings and support tabs', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Bookings Queue'), findsOneWidget);
    expect(find.text('Assign Tech'), findsWidgets);

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    expect(find.text('Support Oversight'), findsOneWidget);
    expect(find.text('Send Reply'), findsWidgets);
  });

  testWidgets('admin booking queue opens booking control screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assign Tech').first);
    await tester.pumpAndSettle();

    expect(find.text('Booking Control'), findsOneWidget);
    expect(find.text('Assign Technician'), findsOneWidget);
    expect(find.text('Update Status'), findsOneWidget);
  });

  testWidgets('admin support tab opens support ticket control screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Reply').first);
    await tester.pumpAndSettle();

    expect(find.text('Support Ticket Control'), findsOneWidget);
    expect(find.text('Reply to Customer'), findsOneWidget);
  });

  testWidgets('admin overview opens analytics screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();

    expect(find.text('Admin Analytics'), findsOneWidget);
    expect(find.text('Service Distribution'), findsOneWidget);
  });

  testWidgets('admin team tab opens technician management screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Team'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Technician Management'));
    await tester.pumpAndSettle();

    expect(find.text('Technician Management'), findsOneWidget);
    expect(find.text('Assign Job'), findsWidgets);
  });

  testWidgets('technician management opens technician detail screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Team'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Technician Management'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Details').first);
    await tester.pumpAndSettle();

    expect(find.text('Technician Detail'), findsOneWidget);
    expect(find.text('Update Availability'), findsOneWidget);
  });

  testWidgets('customer management opens customer detail screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Customers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View History').first);
    await tester.pumpAndSettle();

    expect(find.text('Customer Detail'), findsOneWidget);
    expect(find.text('Admin Notes'), findsOneWidget);
  });

  testWidgets('admin header opens settings screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Admin Settings'), findsOneWidget);
    expect(find.text('Urgent Alerts'), findsOneWidget);
  });

  testWidgets('admin support detail shows priority control', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send Reply').first);
    await tester.pumpAndSettle();

    expect(find.text('Priority Control'), findsOneWidget);
    expect(find.text('High'), findsWidgets);
  });

  testWidgets('admin header opens alerts screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.notifications_active_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Admin Alerts'), findsOneWidget);
    expect(find.text('Open Tickets'), findsOneWidget);
  });

  testWidgets('admin bookings tab filters by completed status', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'admin@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'admin@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();

    expect(find.text('OnePlus 11'), findsOneWidget);
  });

  testWidgets('logout returns user to login screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.logout_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('forgot password screen opens from login', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(find.text('Forgot Password?'), findsOneWidget);
    expect(find.text('Send Reset Link'), findsOneWidget);
  });

  testWidgets('user screen shows bottom navigation tabs', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Bookings'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('book service action opens booking screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book Service'));
    await tester.pumpAndSettle();

    expect(find.text('Book Service'), findsWidgets);
    expect(find.text('Confirm Booking'), findsOneWidget);
  });

  testWidgets('confirm booking flows through payment to details', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book Service'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Confirm Booking'));
    await tester.pumpAndSettle();

    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('UPI / Wallet'), findsOneWidget);
    await tester.tap(find.textContaining('Pay Rs'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Successful'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Confirmed'), findsOneWidget);
  });

  testWidgets('tracking card opens live tracking screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Screen replacement in progress'));
    await tester.pumpAndSettle();

    expect(find.text('Live Tracking'), findsOneWidget);
    expect(find.text('Current Status'), findsOneWidget);
  });

  testWidgets('profile edit screen opens from user profile tab', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Save Changes'), findsOneWidget);
  });

  testWidgets('payment history opens from profile tab', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payment History'));
    await tester.pumpAndSettle();

    expect(find.text('Payment History'), findsOneWidget);
  });

  testWidgets('support screen opens from quick actions', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();

    expect(find.text('Support Center'), findsOneWidget);
    expect(find.text('Live Chat'), findsOneWidget);
  });

  testWidgets('support ticket screen opens from support center', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Raise Ticket'));
    await tester.pumpAndSettle();

    expect(find.text('Raise Ticket'), findsWidgets);
    expect(find.text('Submit Ticket'), findsOneWidget);
  });

  testWidgets('submitting ticket returns to support center with history', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Raise Ticket'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Ticket'));
    await tester.pumpAndSettle();

    expect(find.text('Ticket History'), findsOneWidget);
    expect(find.textContaining('TCK-'), findsWidgets);
  });

  testWidgets('notifications screen opens from profile tab', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Booking Confirmed'), findsOneWidget);
  });

  testWidgets('mark all read updates notification summary', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();

    expect(find.textContaining('unread updates'), findsOneWidget);
    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text('0 unread updates'), findsOneWidget);
  });

  testWidgets('ticket history opens ticket details timeline', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('TCK-').first);
    await tester.pumpAndSettle();

    expect(find.text('Ticket Details'), findsOneWidget);
    expect(find.text('Status Timeline'), findsOneWidget);
  });

  testWidgets('completed booking can open review history from profile', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review History'));
    await tester.pumpAndSettle();

    expect(find.text('Review History'), findsOneWidget);
    expect(find.text('OnePlus 11'), findsOneWidget);
  });

  testWidgets('settings screen opens from profile tab', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Push Notifications'), findsOneWidget);
  });

  testWidgets('change password screen opens from settings', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change Password'));
    await tester.pumpAndSettle();

    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Update Password'), findsOneWidget);
  });

  testWidgets('change password validates and shows success message', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change Password'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), 'newpass1');
    await tester.enterText(find.byType(TextField).at(2), 'newpass1');
    await tester.tap(find.text('Update Password'));
    await tester.pumpAndSettle();

    expect(find.text('Password updated successfully.'), findsOneWidget);
  });

  testWidgets('notification opens invoice when tapped', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payment Success'));
    await tester.pumpAndSettle();

    expect(find.text('Invoice'), findsOneWidget);
  });

  testWidgets('payment failure screen can be opened from payment flow', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book Service'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm Booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simulate Failure'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Failed'), findsOneWidget);
    expect(find.text('Retry Payment'), findsOneWidget);
  });

  testWidgets('support ticket detail allows sending reply', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('TCK-').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'Please update me today.');
    await tester.tap(find.text('Send Reply'));
    await tester.pumpAndSettle();

    expect(find.text('Please update me today.'), findsOneWidget);
  });

  testWidgets('completed booking can rebook service', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Bookings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OnePlus 11'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rebook Service'));
    await tester.pumpAndSettle();

    expect(find.text('Booking Details'), findsOneWidget);
    expect(find.text('Tomorrow, 10 AM'), findsOneWidget);
  });

  testWidgets('profile shows notification badge count', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
  });

  testWidgets('support screen filters and reopens ticket', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Closed'));
    await tester.pumpAndSettle();

    expect(find.text('Reopen'), findsOneWidget);

    await tester.tap(find.text('Reopen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Close'), findsOneWidget);
    expect(find.text('High Priority'), findsOneWidget);
  });

  testWidgets('notification can be deleted from notifications screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();

    final countBefore = tester.widgetList(find.byIcon(Icons.delete_outline_rounded)).length;
    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pumpAndSettle();
    final countAfter = tester.widgetList(find.byIcon(Icons.delete_outline_rounded)).length;

    expect(countAfter, lessThan(countBefore));
  });

  testWidgets('invoice screen shows payment details section', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payment History'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('iPhone 14 Pro'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Details'), findsOneWidget);
    expect(find.text('Share Invoice'), findsOneWidget);
  });

  testWidgets('saved device shortcut opens booking screen with device selected', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('iPhone 14 Pro'));
    await tester.pumpAndSettle();

    expect(find.text('Book Service'), findsWidgets);
    expect(find.text('iPhone 14 Pro'), findsWidgets);
  });

  testWidgets('tracking screen opens technician contact screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Screen replacement in progress'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Contact Technician'));
    await tester.pumpAndSettle();

    expect(find.text('Technician Contact'), findsOneWidget);
    expect(find.text('Call'), findsOneWidget);
  });

  testWidgets('saved devices screen opens from profile tab', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saved Devices'));
    await tester.pumpAndSettle();

    expect(find.text('Saved Devices'), findsOneWidget);
    expect(find.text('Quick Book'), findsWidgets);
  });

  testWidgets('saved device booking screen shows smart service guide', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('iPhone 14 Pro'));
    await tester.pumpAndSettle();

    expect(find.text('Smart Service Guide'), findsOneWidget);
    expect(find.text('Repair Priority'), findsOneWidget);
    expect(find.text('Estimated Turnaround'), findsOneWidget);
  });

  testWidgets('tracking screen shows live service milestones', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Screen replacement in progress'));
    await tester.pumpAndSettle();

    expect(find.text('Live Service Milestones'), findsOneWidget);
    expect(find.text('Technician Notes'), findsOneWidget);
    expect(find.text('Repair bench active'), findsOneWidget);
  });

  testWidgets('service history opens from profile tab', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Service History'));
    await tester.pumpAndSettle();

    expect(find.text('Service History'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
  });

  testWidgets('notifications screen can clear read items', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Success'), findsOneWidget);
    await tester.tap(find.text('Clear read'));
    await tester.pumpAndSettle();

    expect(find.text('Payment Success'), findsNothing);
  });

  testWidgets('edit profile shows photo placeholder action', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Profile Photo'), findsOneWidget);
    expect(find.text('Update Photo'), findsOneWidget);
  });

  testWidgets('support screen opens live chat screen', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Live Chat'));
    await tester.pumpAndSettle();

    expect(find.text('Live Support Chat'), findsOneWidget);
    expect(find.text('Send'), findsOneWidget);
  });

  testWidgets('invoice screen opens refund request flow', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Payment History'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('iPhone 14 Pro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request Refund'));
    await tester.pumpAndSettle();

    expect(find.text('Refund Request'), findsOneWidget);
    expect(find.text('Submit Refund Request'), findsOneWidget);
  });

  testWidgets('booking screen shows device photo upload placeholder', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Book Service'));
    await tester.pumpAndSettle();

    expect(find.text('Device Photos'), findsOneWidget);
    expect(find.text('Add Device Photos'), findsOneWidget);
  });

  testWidgets('booking cancellation asks for confirmation', (tester) async {
    await tester.pumpWidget(const ServiceApp());

    await tester.drag(find.byType(PageView), const Offset(-1200, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'user@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'user@123');
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Repairing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('iPhone 14 Pro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Cancel Booking?'), findsOneWidget);
    expect(find.text('Keep Booking'), findsOneWidget);
  });
}
