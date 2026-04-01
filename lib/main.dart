import 'package:flutter/widgets.dart';
import 'package:service/app/service_app.dart';
import 'package:service/features/user/data/user_booking_store.dart';
import 'package:service/features/user/data/user_notification_store.dart';
import 'package:service/features/user/data/user_profile_store.dart';
import 'package:service/features/user/data/user_review_store.dart';
import 'package:service/features/user/data/user_support_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Future.wait([
    UserBookingStore.instance.load(),
    UserNotificationStore.instance.load(),
    UserReviewStore.instance.load(),
    UserSupportStore.instance.load(),
    UserProfileStore.instance.load(),
  ]);

  try {
    await UserBookingStore.instance.loadFromApi();
  } catch (_) {}

  runApp(const ServiceApp());
}
