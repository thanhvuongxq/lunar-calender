import 'dart:io';
import 'package:home_widget/home_widget.dart';
import '../models/calendar_models.dart';
import 'lunar_helper.dart';
import 'storage_service.dart';

class WidgetService {
  static const String androidSmallProvider = 'LichAmSmallWidgetProvider';
  static const String androidMediumProvider = 'LichAmMediumWidgetProvider';
  static const String androidLargeProvider = 'LichAmLargeWidgetProvider';

  static Future<void> updateAllWidgets({
    required List<CalendarEvent> events,
    required List<TodoTask> tasks,
  }) async {
    if (!Platform.isAndroid) return;
    final now = DateTime.now();
    final lunar = LunarHelper.solarToLunar(now.day, now.month, now.year);
    final canChi = LunarHelper.getCanChiYear(lunar.year);
    final holiday = LunarHelper.getLocalHoliday(now, lunar);
    final todayIso = StorageService.formatIso(now);

    const weekdays = [
      'Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'Chủ Nhật',
    ];
    final weekdayName = weekdays[now.weekday - 1];

    final todayEvents = events.where((e) => e.dateIso == todayIso).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final pendingTasks =
        tasks.where((t) => t.dateIso == todayIso && !t.isDone).toList();

    final summary1 = todayEvents.isNotEmpty
        ? '${todayEvents[0].startTime} ${todayEvents[0].title}'
        : (holiday ?? 'Không có sự kiện hôm nay');
    final summary2 = todayEvents.length > 1
        ? '${todayEvents[1].startTime} ${todayEvents[1].title}'
        : (pendingTasks.isNotEmpty
            ? 'Việc cần làm: ${pendingTasks.first.title}'
            : 'Chạm để mở Lịch Âm');
    final summary3 = todayEvents.length > 2
        ? '${todayEvents[2].startTime} ${todayEvents[2].title}'
        : 'Còn ${pendingTasks.length} công việc hôm nay';

    try {
      await Future.wait([
        HomeWidget.saveWidgetData('solar_day', '${now.day}'),
        HomeWidget.saveWidgetData(
            'solar_month_year', 'Tháng ${now.month}, ${now.year}'),
        HomeWidget.saveWidgetData('weekday_name', weekdayName),
        HomeWidget.saveWidgetData(
            'lunar_date_short', '${lunar.day}/${lunar.month} Âm lịch'),
        HomeWidget.saveWidgetData('lunar_canchi', 'Năm $canChi'),
        HomeWidget.saveWidgetData('holiday_text', holiday ?? ''),
        HomeWidget.saveWidgetData('event_line_1', summary1),
        HomeWidget.saveWidgetData('event_line_2', summary2),
        HomeWidget.saveWidgetData('event_line_3', summary3),
      ]);

      await HomeWidget.updateWidget(androidName: androidSmallProvider);
      await HomeWidget.updateWidget(androidName: androidMediumProvider);
      await HomeWidget.updateWidget(androidName: androidLargeProvider);
    } catch (_) {}
  }

  static Future<bool> isPinSupported() async {
    if (!Platform.isAndroid) return false;
    try {
      return (await HomeWidget.isRequestPinWidgetSupported()) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> pinWidget(String androidProviderName) async {
    if (!Platform.isAndroid) return;
    try {
      await HomeWidget.requestPinWidget(
        name: androidProviderName,
        androidName: androidProviderName,
      );
    } catch (_) {}
  }
}
