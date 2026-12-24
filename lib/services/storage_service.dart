import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calendar_models.dart';

class StorageService {
  static const _eventsKey = 'lich_am_events_v2';
  static const _tasksKey = 'lich_am_tasks_v2';
  static const _settingsKey = 'lich_am_settings_v2';
  static const _countdownsKey = 'lich_am_countdowns_v2';
  static const _widgetStyleKey = 'lich_am_widget_style_v2';

  static Future<List<CalendarEvent>> loadEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_eventsKey);
    if (raw == null || raw.isEmpty) {
      return _seedDefaultEvents();
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _seedDefaultEvents();
    }
  }

  static Future<void> saveEvents(List<CalendarEvent> events) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _eventsKey,
      jsonEncode(events.map((e) => e.toJson()).toList()),
    );
  }

  static Future<List<TodoTask>> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_tasksKey);
    if (raw == null || raw.isEmpty) {
      return _seedDefaultTasks();
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => TodoTask.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _seedDefaultTasks();
    }
  }

  static Future<void> saveTasks(List<TodoTask> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _tasksKey,
      jsonEncode(tasks.map((e) => e.toJson()).toList()),
    );
  }

  static Future<List<CountdownItem>> loadCountdowns() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_countdownsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => CountdownItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveCountdowns(List<CountdownItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _countdownsKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  static Future<WidgetStyleSettings> loadWidgetStyle() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_widgetStyleKey);
    if (raw == null || raw.isEmpty) return const WidgetStyleSettings();
    try {
      return WidgetStyleSettings.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const WidgetStyleSettings();
    }
  }

  static Future<void> saveWidgetStyle(WidgetStyleSettings style) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_widgetStyleKey, jsonEncode(style.toJson()));
  }

  static Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings();
    }
  }

  static Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  static String formatIso(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  static List<CalendarEvent> _seedDefaultEvents() {
    final today = formatIso(DateTime.now());
    return [
      CalendarEvent(
        id: 'seed_1',
        title: 'Họp giao ban đầu tuần',
        dateIso: today,
        startTime: '09:00',
        endTime: '10:30',
        location: 'Phòng họp lớn • 4 người tham gia',
        colorValue: 0xFF7C5CFC,
      ),
      CalendarEvent(
        id: 'seed_2',
        title: 'Review dự án & Thiết kế UI',
        dateIso: today,
        startTime: '14:00',
        endTime: '15:30',
        location: 'Trực tuyến qua Google Meet',
        colorValue: 0xFF29B6F6,
      ),
    ];
  }

  static List<TodoTask> _seedDefaultTasks() {
    final today = formatIso(DateTime.now());
    return [
      TodoTask(
        id: 'task_1',
        title: 'Kiểm tra lịch trình hôm nay',
        dateIso: today,
        isDone: false,
        priority: 'high',
      ),
      TodoTask(
        id: 'task_2',
        title: 'Chuẩn bị tài liệu họp',
        dateIso: today,
        isDone: true,
        priority: 'medium',
      ),
    ];
  }
}
