import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:fleet_manager/services/notification_service.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const int documentBase = 100000;
  static const int maintenanceBase = 2000000;
  static const List<int> _daysBefore = [30, 7, 0];

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'fleet_reminders',
      'Rappels',
      channelDescription: "Rappels d'échéance des documents et des entretiens",
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    _ready = true;
  }

  Future<void> scheduleReminders({
    required int baseId,
    required String title,
    required String body,
    required DateTime dueDate,
  }) async {
    try {
      await init();
      await cancelReminders(baseId);
      final now = DateTime.now();
      for (var i = 0; i < _daysBefore.length; i++) {
        final days = _daysBefore[i];
        final when = DateTime(
          dueDate.year,
          dueDate.month,
          dueDate.day,
          9,
        ).subtract(Duration(days: days));
        if (!when.isAfter(now)) continue;
        await _plugin.zonedSchedule(
          id: baseId + i,
          title: title,
          body: days == 0 ? body : '$body (dans $days jours)',
          scheduledDate: tz.TZDateTime.from(when, tz.UTC),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Erreur de rappel : $e');
    }
  }

  Future<void> cancelReminders(int baseId) async {
    try {
      await init();
      for (var i = 0; i < _daysBefore.length; i++) {
        await _plugin.cancel(id: baseId + i);
      }
    } catch (e) {
      debugPrint('Erreur d\'annulation : $e');
    }
  }

  // Affiche une notification immédiate pour tester que tout fonctionne
  Future<void> showTest() async {
    await init();
    await _plugin.show(
      id: 999999,
      title: 'Test de rappel',
      body: 'Les notifications fonctionnent.',
      notificationDetails: _details,
    );
  }
}
