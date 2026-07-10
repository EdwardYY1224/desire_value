import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> init() async {
    if (kIsWeb) {
      debugPrint('[NotificationService] Running on Web. Native notifications disabled.');
      return;
    }
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle when notification is tapped
      },
    );

    _initialized = true;
    debugPrint('[NotificationService] Initialized successfully.');
  }

  static Future<bool> requestPermissions() async {
    if (kIsWeb) return true;

    final androidImplementation = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    if (androidImplementation != null) {
      final granted = await androidImplementation.requestNotificationsPermission();
      return granted ?? false;
    }

    final iosImplementation = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();

    if (iosImplementation != null) {
      final granted = await iosImplementation.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }

    return false;
  }

  static Future<void> scheduleCooldownReminder({
    required int id,
    required String productName,
    required double price,
    required int hours,
  }) async {
    final title = '💡 Cooldown Finished! / 冷靜期結束囉';
    final nameLabel = productName.trim().isEmpty ? 'Untitled purchase' : productName;
    final body = 'Your $hours-hour pause for "$nameLabel" has expired. Return to make your choice! / 您為「$nameLabel」設定的 $hours 小時反思時間已到。回來決定是要購買，還是省下這筆預算吧！';

    if (kIsWeb) {
      debugPrint('[NotificationService] [MOCK Web Notification Scheduled]');
      debugPrint('[NotificationService] ID: $id');
      debugPrint('[NotificationService] Title: $title');
      debugPrint('[NotificationService] Body: $body');
      debugPrint('[NotificationService] Scheduled for: $hours hours from now.');
      return;
    }

    final scheduledTime = tz.TZDateTime.now(tz.local).add(Duration(hours: hours));

    const androidDetails = AndroidNotificationDetails(
      'cooldown_reminders',
      'Cooldown Reminders',
      channelDescription: 'Notifications when a cooldown period ends',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledTime,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      debugPrint('[NotificationService] Scheduled notification #$id for $productName at $scheduledTime');
    } catch (e, stack) {
      debugPrint('[NotificationService] Failed to schedule notification: $e\n$stack');
    }
  }

  static Future<void> cancelNotification(int id) async {
    if (kIsWeb) return;
    await _plugin.cancel(id);
    debugPrint('[NotificationService] Cancelled notification #$id');
  }
}
