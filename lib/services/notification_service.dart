import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();
    final location = tz.getLocation('Asia/Kolkata');
    tz.setLocalLocation(location);
    print("Timezone location = ${tz.local.name}");

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await notifications.initialize(settings);
    
    const AndroidNotificationChannel channel =
    AndroidNotificationChannel(
      'nalam_channel',
      'Nalam Reminders',
      description: 'Medicine reminders',
      importance: Importance.max,
    );
    
    await notifications
    .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
    ?.createNotificationChannel(channel);

    await notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> testNotification() async {
    final now = tz.TZDateTime.now(tz.local);
    print("NOW = $now");

    final scheduledTime = now.add(
      const Duration(minutes: 5),
    );

    print("SCHEDULED = $scheduledTime");

    await notifications.zonedSchedule(
      999,
      '🧪 Scheduled Test',
      'If you see this, scheduling works',
      scheduledTime,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'nalam_channel',
          'Nalam Reminders',
          channelDescription: 'Test',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    final pending = await notifications.pendingNotificationRequests();

    print("Pending count:${pending.length}");

    for (final p in pending){
      print("${p.id} - ${p.title}");
    }
  }

  static Future<void> immediateTest() async {
    await notifications.show(
      1,
      'Immediate Test',
      'Working',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'nalam_channel',
          'Nalam Reminders',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
    );
  }

  static Future<void> checkPendingNotifications() async {
    final pending = await notifications.pendingNotificationRequests();
    print("Pending count: ${pending.length}");
    for (final p in pending) {
      print("${p.id} - ${p.title}");
    }
  }
}