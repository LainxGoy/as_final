import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tzdata.initializeTimeZones();
    try {
      final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      print("Error getting timezone, defaulting to UTC: $e");
      tz.setLocalLocation(tz.UTC);
    }

    // Android Init
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(initSettings);

    // Create Channel (Android 8+)
    final androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(
          const AndroidNotificationChannel(
        'medication_channel',
        'Recordatorio de Medicamentos',
        description: 'Notificaciones para recordar medicamentos',
        importance: Importance.max,
        playSound: true,
      ));

      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  // ==========================================
  // ⏰ ALARM MANAGER LOGIC (The "Recia" Solution)
  // ==========================================
  
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    // Calculate duration from now
    final now = DateTime.now();
    final duration = scheduledTime.difference(now);

    if (duration.isNegative) {
      print("Time is in the past, ignoring.");
      return;
    }
    
    print("Scheduling alarm [$id] for $scheduledTime (in ${duration.inSeconds} seconds)");

    // Schedule via AlarmManager using relative duration
    await AndroidAlarmManager.oneShot(
      duration,
      id,
      alarmCallback,
      exact: true,
      wakeup: true, // Force wake up
      rescheduleOnReboot: true,
      params: {
        'title': title,
        'body': body,
      },
    );
  }

  Future<void> cancelNotification(int id) async {
    await AndroidAlarmManager.cancel(id);
    await _notificationsPlugin.cancel(id);
  }
}

// -----------------------------------------------------------
// 🌍 TOP-LEVEL CALLBACK (Must be outside the class)
// -----------------------------------------------------------
@pragma('vm:entry-point')
void alarmCallback(int id, Map<String, dynamic> params) async {
  print("⏰ ALARM FIRED! ID: $id");
  final String title = params['title'] ?? 'Recordatorio';
  final String body = params['body'] ?? 'Hora de tu medicamento';

  // We must re-initialize notifications in this background isolate
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');
  const InitializationSettings initSettings =
      InitializationSettings(android: androidSettings);
      
  await flutterLocalNotificationsPlugin.initialize(initSettings);

  await flutterLocalNotificationsPlugin.show(
    id,
    title,
    body,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'medication_channel',
        'Recordatorio de Medicamentos',
        importance: Importance.max,
        priority: Priority.high,
        fullScreenIntent: true,
      ),
    ),
  );
}
