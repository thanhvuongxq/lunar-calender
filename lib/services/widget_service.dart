import 'dart:convert';
import 'dart:io';
import 'package:home_widget/home_widget.dart';
import '../models/calendar_models.dart';
import 'lunar_helper.dart';
import 'storage_service.dart';
import 'vn_holidays.dart';

/// Toàn bộ nội dung chữ mà widget màn hình chính hiển thị cho 1 ngày.
/// Được dùng chung cho cả widget Android thật lẫn bản xem trước trong app,
/// nhờ vậy 2 nơi luôn hiển thị giống hệt nhau.
class WidgetDayData {
  final String solarDay;
  final String weekdayName;
  final String weekdayShort;
  final String monthYear;
  final String lunarDateShort;
  final String lunarCanChiShort;
  final String lunarCanChi;
  final String todayShortHeader;
  final String nextHeader;
  final String ev1Time;
  final String ev1Title;
  final String ev1Short;
  final String ev2Time;
  final String ev2Title;
  final String ev3Time;
  final String ev3Title;
  final String extra;

  const WidgetDayData({
    required this.solarDay,
    required this.weekdayName,
    required this.weekdayShort,
    required this.monthYear,
    required this.lunarDateShort,
    required this.lunarCanChiShort,
    required this.lunarCanChi,
    required this.todayShortHeader,
    required this.nextHeader,
    required this.ev1Time,
    required this.ev1Title,
    required this.ev1Short,
    required this.ev2Time,
    required this.ev2Title,
    required this.ev3Time,
    required this.ev3Title,
    required this.extra,
  });

  /// Khóa trùng với khóa mà phía Kotlin đọc.
  Map<String, String> toJson() => {
        'solar_day': solarDay,
        'weekday_name': weekdayName,
        'weekday_short': weekdayShort,
        'solar_month_year': monthYear,
        'lunar_date_short': lunarDateShort,
        'lunar_canchi_short': lunarCanChiShort,
        'lunar_canchi': lunarCanChi,
        'today_short_header': todayShortHeader,
        'next_event_header': nextHeader,
        'event_1_time': ev1Time,
        'event_1_title': ev1Title,
        'event_1_short': ev1Short,
        'event_2_time': ev2Time,
        'event_2_title': ev2Title,
        'event_3_time': ev3Time,
        'event_3_title': ev3Title,
        'events_extra': extra,
      };
}

/// Một ô trong lịch tháng mini của widget lớn.
/// flag: 0 thường, 1 ngày đặc biệt (lễ/mùng 1/rằm), 2 ngày nghỉ (lễ/bù), 3 ngày đi làm bù.
class WidgetMonthCell {
  final String lunarLabel;
  final int flag;
  const WidgetMonthCell(this.lunarLabel, this.flag);
}

class WidgetService {
  static const String androidSmallProvider = 'LichAmSmallWidgetProvider';
  static const String androidMediumProvider = 'LichAmMediumWidgetProvider';
  static const String androidLargeProvider = 'LichAmLargeWidgetProvider';

  /// Số ngày dữ liệu được tính trước để widget tự sang ngày mới đúng
  /// kể cả khi không mở app.
  static const int _daysAhead = 60;

  static const _weekdays = [
    'Thứ Hai',
    'Thứ Ba',
    'Thứ Tư',
    'Thứ Năm',
    'Thứ Sáu',
    'Thứ Bảy',
    'Chủ Nhật',
  ];

  static String _toHexColor(int colorValue) {
    final hex = (colorValue & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    return '#$hex';
  }

  static WidgetDayData buildDay(
    DateTime day,
    List<CalendarEvent> events,
    List<TodoTask> tasks,
  ) {
    final lunar = LunarHelper.solarToLunar(day.day, day.month, day.year);
    final canChi = LunarHelper.getCanChiYear(lunar.year);
    final holiday = LunarHelper.getLocalHoliday(day, lunar);
    final off = VnHolidays.dayOff(day);
    final makeup = VnHolidays.makeupWorkday(day);
    final String? tag = off?.tag ?? (makeup != null ? 'Làm bù' : null);
    final iso = StorageService.formatIso(day);
    final weekdayName = _weekdays[day.weekday - 1];

    final dayEvents = events.where((e) => e.dateIso == iso).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final upcomingEvents = events
        .where((e) => e.dateIso.compareTo(iso) > 0)
        .toList()
      ..sort((a, b) {
        final d = a.dateIso.compareTo(b.dateIso);
        return d != 0 ? d : a.startTime.compareTo(b.startTime);
      });
    final pendingTasks =
        tasks.where((t) => t.dateIso == iso && !t.isDone).toList();

    String shortDate(String dateIso) {
      final parts = dateIso.split('-');
      if (parts.length == 3) return '${parts[2]}/${parts[1]}';
      return dateIso;
    }

    final ev1Time = dayEvents.isNotEmpty
        ? '${dayEvents[0].startTime} - ${dayEvents[0].endTime}'
        : (tag ??
            (holiday != null
                ? 'Hôm nay'
                : (upcomingEvents.isNotEmpty
                    ? '${shortDate(upcomingEvents[0].dateIso)} • ${upcomingEvents[0].startTime}'
                    : 'Lịch trình')));
    final ev1Title = dayEvents.isNotEmpty
        ? dayEvents[0].title
        : (holiday ??
            (makeup != null
                ? 'Ngày đi làm bù'
                : (upcomingEvents.isNotEmpty
                    ? upcomingEvents[0].title
                    : 'Chưa có sự kiện')));
    final ev1Short = dayEvents.isNotEmpty
        ? '${dayEvents[0].startTime}: ${dayEvents[0].title}'
        : (holiday ??
            (makeup != null
                ? 'Ngày đi làm bù'
                : (upcomingEvents.isNotEmpty
                    ? '${shortDate(upcomingEvents[0].dateIso)}: ${upcomingEvents[0].title}'
                    : 'Không có sự kiện')));

    final usedFirstUpcoming =
        dayEvents.isEmpty && holiday == null && makeup == null && upcomingEvents.isNotEmpty;
    final nextUp = usedFirstUpcoming
        ? (upcomingEvents.length > 1 ? upcomingEvents[1] : null)
        : (upcomingEvents.isNotEmpty ? upcomingEvents[0] : null);

    final ev2Time = dayEvents.length > 1
        ? '${dayEvents[1].startTime} - ${dayEvents[1].endTime}'
        : (pendingTasks.isNotEmpty
            ? 'Công việc'
            : (nextUp != null
                ? '${shortDate(nextUp.dateIso)} • ${nextUp.startTime}'
                : 'Ghi chú'));
    final ev2Title = dayEvents.length > 1
        ? dayEvents[1].title
        : (pendingTasks.isNotEmpty
            ? pendingTasks.first.title
            : (nextUp != null ? nextUp.title : 'Chạm để thêm sự kiện'));

    final ev3Time =
        dayEvents.length > 2 ? dayEvents[2].startTime : 'Công việc';
    final ev3Title = dayEvents.length > 2
        ? dayEvents[2].title
        : 'Còn ${pendingTasks.length} việc hôm nay';

    final extra = dayEvents.length > 2
        ? '+${dayEvents.length - 2} sự kiện lúc ${dayEvents[2].startTime}'
        : (pendingTasks.isNotEmpty
            ? 'Còn ${pendingTasks.length} công việc hôm nay'
            : (upcomingEvents.isNotEmpty
                ? '${upcomingEvents.length} sự kiện sắp tới'
                : 'Còn 0 công việc hôm nay'));

    String nextHeader;
    if (dayEvents.isNotEmpty && holiday != null) {
      nextHeader = '${tag ?? 'Hôm nay'}: $holiday';
    } else if (dayEvents.isNotEmpty) {
      nextHeader = 'Sự kiện tiếp theo • ${dayEvents[0].startTime}';
    } else if (upcomingEvents.isNotEmpty && holiday == null && makeup == null) {
      nextHeader = 'Sắp tới • ${shortDate(upcomingEvents[0].dateIso)}';
    } else {
      nextHeader = 'Sự kiện tiếp theo';
    }

    String headerPrefix;
    final todayNow = DateTime.now();
    if (day.year == todayNow.year &&
        day.month == todayNow.month &&
        day.day == todayNow.day) {
      headerPrefix = 'Hôm nay';
    } else {
      headerPrefix = weekdayName;
    }

    return WidgetDayData(
      solarDay: '${day.day}',
      weekdayName: weekdayName,
      weekdayShort: '$weekdayName • ${day.day} Th${day.month}',
      monthYear: 'Tháng ${day.month}, ${day.year}',
      lunarDateShort:
          '${lunar.day}/${lunar.month}${lunar.isLeap ? 'N' : ''} Âm lịch',
      lunarCanChiShort:
          '${lunar.day}/${lunar.month}${lunar.isLeap ? 'N' : ''} Âm lịch • $canChi',
      lunarCanChi: 'Năm $canChi',
      todayShortHeader:
          '$headerPrefix • ${day.day}/${day.month} (${lunar.day}/${lunar.month} Âm)${tag != null ? ' • $tag' : ''}',
      nextHeader: nextHeader,
      ev1Time: ev1Time,
      ev1Title: ev1Title,
      ev1Short: ev1Short,
      ev2Time: ev2Time,
      ev2Title: ev2Title,
      ev3Time: ev3Time,
      ev3Title: ev3Title,
      extra: extra,
    );
  }

  static List<WidgetMonthCell> buildMonthCells(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return List.generate(daysInMonth, (i) {
      final date = DateTime(year, month, i + 1);
      final l = LunarHelper.solarToLunar(date.day, date.month, date.year);
      final h = LunarHelper.getLocalHoliday(date, l);
      int flag = 0;
      if (VnHolidays.dayOff(date) != null) {
        flag = 2;
      } else if (VnHolidays.makeupWorkday(date) != null) {
        flag = 3;
      } else if (h != null || l.day == 1 || l.day == 15) {
        flag = 1;
      }
      return WidgetMonthCell(l.shortLabel, flag);
    });
  }

  static String _encodeMonth(List<WidgetMonthCell> cells) =>
      cells.map((c) => '${c.lunarLabel}:${c.flag}').join(',');

  static String _monthKey(int year, int month) =>
      'month_map_$year-${month.toString().padLeft(2, '0')}';

  static Future<void> updateAllWidgets({
    required List<CalendarEvent> events,
    required List<TodoTask> tasks,
    WidgetStyleSettings style = const WidgetStyleSettings(),
  }) async {
    if (!Platform.isAndroid) return;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final today = buildDay(start, events, tasks);

    // Tính dữ liệu từ đầu tháng hiện tại đến 60 ngày sau để bấm chọn
    // bất kỳ ngày nào trong tháng trên widget đều có đủ sự kiện/công việc.
    final monthStart = DateTime(now.year, now.month, 1);
    final end = DateTime(start.year, start.month, start.day + _daysAhead);
    final days = <String, Map<String, String>>{};
    for (var d = monthStart;
        !d.isAfter(end);
        d = DateTime(d.year, d.month, d.day + 1)) {
      days[StorageService.formatIso(d)] = buildDay(d, events, tasks).toJson();
    }

    final saves = <Future<bool?>>[
      // Dữ liệu "phẳng" của hôm nay (dự phòng cho phía Kotlin)
      ...today.toJson().entries.map((e) => HomeWidget.saveWidgetData(e.key, e.value)),
      HomeWidget.saveWidgetData('widget_days_json', jsonEncode(days)),
      HomeWidget.saveWidgetData(
          'month_lunar_map', _encodeMonth(buildMonthCells(now.year, now.month))),
      HomeWidget.saveWidgetData('widget_bg_style', style.bgStyle),
      HomeWidget.saveWidgetData(
          'widget_text_color_hex', _toHexColor(style.textColorValue)),
      HomeWidget.saveWidgetData(
          'widget_accent_color_hex', _toHexColor(style.accentColorValue)),
      HomeWidget.saveWidgetData('widget_font_scale', style.fontScale),
      HomeWidget.saveWidgetData('widget_font_family', style.fontFamily),
      HomeWidget.saveWidgetData('widget_snow_enabled', style.snowEnabled),
    ];
    for (int m = 0; m < 3; m++) {
      final month = DateTime(now.year, now.month + m);
      saves.add(HomeWidget.saveWidgetData(
        _monthKey(month.year, month.month),
        _encodeMonth(buildMonthCells(month.year, month.month)),
      ));
    }

    try {
      await Future.wait(saves);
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
