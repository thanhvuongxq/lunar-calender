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

    final ev1Time = todayEvents.isNotEmpty
        ? '${todayEvents[0].startTime} - ${todayEvents[0].endTime}'
        : (holiday != null ? 'Hôm nay' : 'Lịch trình');
    final ev1Title = todayEvents.isNotEmpty
        ? todayEvents[0].title
        : (holiday ?? 'Chưa có sự kiện');
    final ev1Short = todayEvents.isNotEmpty
        ? '${todayEvents[0].startTime}: ${todayEvents[0].title}'
        : (holiday ?? 'Không có sự kiện');

    final ev2Time = todayEvents.length > 1
        ? '${todayEvents[1].startTime} - ${todayEvents[1].endTime}'
        : (pendingTasks.isNotEmpty ? 'Công việc' : 'Ghi chú');
    final ev2Title = todayEvents.length > 1
        ? todayEvents[1].title
        : (pendingTasks.isNotEmpty
            ? pendingTasks.first.title
            : 'Chạm để thêm sự kiện');

    final ev3Time = todayEvents.length > 2
        ? todayEvents[2].startTime
        : 'Công việc';
    final ev3Title = todayEvents.length > 2
        ? todayEvents[2].title
        : 'Còn ${pendingTasks.length} việc hôm nay';

    final extraText = todayEvents.length > 2
        ? '+${todayEvents.length - 2} sự kiện lúc ${todayEvents[2].startTime}'
        : 'Còn ${pendingTasks.length} công việc hôm nay';

    final nextHeader = todayEvents.isNotEmpty
        ? 'Sự kiện tiếp theo • ${todayEvents[0].startTime}'
        : 'Sự kiện tiếp theo';

    // Tạo chuỗi ngày Âm cho từng ngày trong tháng hiện tại (dùng cho lịch mini 4x3)
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final lunarList = List.generate(daysInMonth, (i) {
      final d = i + 1;
      final l = LunarHelper.solarToLunar(d, now.month, now.year);
      final h = LunarHelper.getLocalHoliday(DateTime(now.year, now.month, d), l);
      final special = (h != null || l.day == 1 || l.day == 15) ? '1' : '0';
      return '${l.shortLabel}:$special';
    }).join(',');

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
        HomeWidget.saveWidgetData(
            'lunar_canchi_short', '${lunar.day}/${lunar.month} Âm lịch • $canChi'),
        HomeWidget.saveWidgetData('lunar_canchi', 'Năm $canChi'),
        HomeWidget.saveWidgetData('today_short_header',
            'Hôm nay • ${now.day}/${now.month} (${lunar.day}/${lunar.month} Âm)'),
        HomeWidget.saveWidgetData('next_event_header', nextHeader),
        HomeWidget.saveWidgetData('event_1_time', ev1Time),
        HomeWidget.saveWidgetData('event_1_title', ev1Title),
        HomeWidget.saveWidgetData('event_1_short', ev1Short),
        HomeWidget.saveWidgetData('event_2_time', ev2Time),
        HomeWidget.saveWidgetData('event_2_title', ev2Title),
        HomeWidget.saveWidgetData('event_3_time', ev3Time),
        HomeWidget.saveWidgetData('event_3_title', ev3Title),
        HomeWidget.saveWidgetData('events_extra', extraText),
        HomeWidget.saveWidgetData('month_lunar_map', lunarList),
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
