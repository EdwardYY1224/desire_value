import 'package:desire_value/app/app.dart';
import 'package:desire_value/core/notifications/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize timezone database
  tz.initializeTimeZones();
  try {
    // Set default local location to Asia/Taipei, fallback to UTC
    tz.setLocalLocation(tz.getLocation('Asia/Taipei'));
  } catch (_) {
    tz.setLocalLocation(tz.UTC);
  }

  // Initialize notifications service
  await NotificationService.init();

  runApp(const ProviderScope(child: DesireValueApp()));
}
