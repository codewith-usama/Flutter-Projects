import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as timezone_data;
import 'package:timezone/timezone.dart' as timezone;

import '../domain/contracts.dart';
import '../domain/models.dart';

final class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    timezone_data.initializeTimeZones();
    try {
      final localZone = await FlutterTimezone.getLocalTimezone();
      timezone.setLocalLocation(timezone.getLocation(localZone.identifier));
    } catch (_) {
      // UTC remains a safe fallback on unsupported desktop/test platforms.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await initialize();
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.requestNotificationsPermission() ??
          true;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >()
              ?.requestPermissions(alert: true, badge: false, sound: true) ??
          true;
    }
    return true;
  }

  @override
  Future<void> schedule(ExpiryItem item, Iterable<Reminder> reminders) async {
    await initialize();
    for (final reminder in reminders) {
      await _plugin.cancel(id: reminder.notificationId);
      if (!reminder.enabled || item.isArchived) continue;
      final date = item.expiryDate.subtractDays(reminder.offsetDays);
      final scheduled = timezone.TZDateTime(
        timezone.local,
        date.year,
        date.month,
        date.day,
        reminder.hour,
        reminder.minute,
      );
      if (!scheduled.isAfter(timezone.TZDateTime.now(timezone.local))) continue;
      final timing = switch (reminder.offsetDays) {
        0 => 'today',
        1 => 'in 1 day',
        final days => 'in $days days',
      };
      await _plugin.zonedSchedule(
        id: reminder.notificationId,
        title: 'ExpiryBox reminder',
        body: '${item.title} expires $timing',
        payload: item.id,
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'expiry_reminders',
            'Expiry reminders',
            channelDescription: 'Reminders for tracked expiry dates',
            importance: Importance.high,
            priority: Priority.high,
            visibility: NotificationVisibility.private,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> cancelForItem(
    String itemId,
    Iterable<Reminder> reminders,
  ) async {
    await initialize();
    for (final reminder in reminders) {
      await _plugin.cancel(id: reminder.notificationId);
    }
  }
}
