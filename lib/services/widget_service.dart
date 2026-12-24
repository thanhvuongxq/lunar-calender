import 'dart:io';
import 'package:home_widget/home_widget.dart';
import '../models/calendar_models.dart';
import 'lunar_helper.dart';
import 'storage_service.dart';

class WidgetService {
  static const String androidSmallProvider = 'LichAmSmallWidgetProvider';
  static const String androidMediumProvider = 'LichAmMediumWidgetProvider';
  static const String androidLargeProvider = 'LichAmLargeWidgetProvider';

  static String _toHexColor(int colorValue) {
    final hex = (colorValue & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    return '#$hex';
  }

  static Future<void> updateAllWidgets({
    required List<CalendarEvent> events,
    required List<TodoTask> tasks,
    WidgetStyleSettings style = const WidgetStyleSettings(),
  }) async {
    if (!Platform.isAndroid) return;
    final now = DateTime.now();
    final lunar = LunarHelper.solarToLunar(now.day, now.month, now.year);
    final canChi = LunarHelper.getCanChiYear(lunar.year);
    final holiday = LunarHelper.getLocalHoliday(now, lunar);
    final todayIso = StorageService.formatIso(now);

    const weekdays = [
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật',
    ];
    final weekdayName = weekdays[now.weekday - 1];

    final todayEvents = events.where((e) => e.dateIso == todayIso).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final pendingTasks =
        tasks.where((t) => t.dateIso == todayIso && !t.isDone).toList();

    final line1 = todayEvents.isNotEmpty
        ? '${todayEvents[0].startTime} - ${todayEvents[0].endTime}  ${todayEvents[0].title}'
        : (holiday ?? 'Không có sự kiện hôm nay');
    final line2 = todayEvents.length > 1
        ? '${todayEvents[1].startTime} - ${todayEvents[1].endTime}  ${todayEvents[1].title}'
        : (pendingTasks.isNotEmpty
            ? 'Việc cần làm: ${pendingTasks.first.title}'
            : 'Chạm để mở Lịch Âm');
    final line3 = todayEvents.length > 2
        ? '${todayEvents[2].startTime} - ${todayEvents[2].endTime}  ${todayEvents[2].title}'
        : 'Còn ${pendingTasks.length} công việc hôm nay';

    try {
      await Future.wait([
        HomeWidget.saveWidgetData('solar_day', '${now.day}'),
        HomeWidget.saveWidgetData(
            'solar_month_year', 'Tháng ${now.month}, ${now.year}'),
        HomeWidget.saveWidgetData('weekday_name', weekdayName),
        HomeWidget.saveWidgetData(
            'weekday_short', '$weekdayName • ${now.day} Th${now.month}'),
        HomeWidget.saveWidgetData(
            'lunar_date_short', '${lunar.day}/${lunar.month} Âm lịch'),
        HomeWidget.saveWidgetData('lunar_canchi', 'Năm $canChi'),
        HomeWidget.saveWidgetData('holiday_text', holiday ?? ''),
        HomeWidget.saveWidgetData('event_line_1', line1),
        HomeWidget.saveWidgetData('event_line_2', line2),
        HomeWidget.saveWidgetData('event_line_3', line3),
        HomeWidget.saveWidgetData('widget_bg_style', style.bgStyle),
        HomeWidget.saveWidgetData(
            'widget_text_color_hex', _toHexColor(style.textColorValue)),
        HomeWidget.saveWidgetData(
            'widget_accent_color_hex', _toHexColor(style.accentColorValue)),
        HomeWidget.saveWidgetData('widget_font_scale', style.fontScale),
        HomeWidget.saveWidgetData('widget_font_family', style.fontFamily),
        HomeWidget.saveWidgetData('widget_snow_enabled', style.snowEnabled),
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
