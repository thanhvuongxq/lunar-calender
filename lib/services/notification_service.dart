import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/calendar_models.dart';
import 'lunar_helper.dart';
import 'vn_holidays.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));
      } catch (_) {}

      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(initSettings);

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _initialized = true;
    } catch (_) {
      // Không để lỗi khởi tạo notification làm crash app
    }
  }

  static Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    await init();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'lich_am_general',
        'Nhắc nhở Lịch Âm',
        channelDescription: 'Thông báo sự kiện và ngày Âm lịch quan trọng',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
    );
  }

  static Future<void> rescheduleAll({
    required List<CalendarEvent> events,
    required AppSettings settings,
  }) async {
    try {
      await init();
      if (!_initialized) return;
      await _plugin.cancelAll();

    const eventDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'lich_am_events',
        'Sự kiện lịch trình',
        channelDescription: 'Nhắc nhở trước giờ diễn ra sự kiện',
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    const lunarDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'lich_am_lunar',
        'Ngày Mùng 1 & Rằm',
        channelDescription: 'Nhắc nhở ngày Mùng 1, Rằm và ngày lễ',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );

    final now = DateTime.now();

    // 1. Lên lịch thông báo cho các sự kiện sắp tới
    int idCounter = 100;
    for (final ev in events) {
      if (!ev.remindMe) continue;
      final dateParts = ev.dateIso.split('-');
      final timeParts = ev.startTime.split(':');
      if (dateParts.length != 3 || timeParts.length != 2) continue;
      final dt = DateTime(
        int.parse(dateParts[0]),
        int.parse(dateParts[1]),
        int.parse(dateParts[2]),
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      ).subtract(Duration(minutes: ev.remindMinutesBefore));

      if (dt.isAfter(now)) {
        try {
          await _plugin.zonedSchedule(
            idCounter++,
            'Sắp diễn ra: ${ev.title}',
            '${ev.startTime} - ${ev.endTime}${ev.location.isNotEmpty ? ' • ${ev.location}' : ''}',
            tz.TZDateTime.from(dt, tz.local),
            eventDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        } catch (_) {}
      }
    }

    // 2. Lên lịch nhắc Mùng 1, Rằm và ngày lễ trong 45 ngày tới lúc 07:30 sáng
    if (settings.notifyLunarSpecialDays || settings.notifyHolidays) {
      final start = DateTime(now.year, now.month, now.day);
      for (int i = 0; i <= 45; i++) {
        final d = start.add(Duration(days: i));
        final lunar = LunarHelper.solarToLunar(d.day, d.month, d.year);
        final holiday = LunarHelper.getLocalHoliday(d, lunar);
        final makeup = VnHolidays.makeupWorkday(d);
        final isMung1OrRam = lunar.day == 1 || lunar.day == 15;

        String? title;
        String? body;
        if (settings.notifyHolidays && holiday != null) {
          final off = VnHolidays.dayOff(d);
          title = off != null ? '${off.tag}: $holiday' : 'Hôm nay là $holiday';
          body = 'Dương lịch ${d.day}/${d.month} • Âm lịch ${lunar.fullLabel}';
        } else if (settings.notifyHolidays && makeup != null) {
          title = 'Hôm nay là ngày đi làm bù';
          body = makeup;
        } else if (settings.notifyLunarSpecialDays && isMung1OrRam) {
          title = lunar.day == 1
              ? 'Hôm nay là Mùng 1 tháng ${lunar.month} Âm lịch'
              : 'Hôm nay là Rằm tháng ${lunar.month} Âm lịch';
          body = 'Dương lịch ${d.day}/${d.month}/${d.year}';
        }

        if (title != null && body != null) {
          final notifyAt = DateTime(d.year, d.month, d.day, 7, 30);
          if (notifyAt.isAfter(now)) {
            try {
              await _plugin.zonedSchedule(
                idCounter++,
                title,
                body,
                tz.TZDateTime.from(notifyAt, tz.local),
                lunarDetails,
                androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
                uiLocalNotificationDateInterpretation:
                    UILocalNotificationDateInterpretation.absoluteTime,
              );
            } catch (_) {}
          }
        }
      }
    }
    } catch (_) {}
  }
}
