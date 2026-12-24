import 'package:flutter/material.dart';

class CalendarEvent {
  final String id;
  final String title;
  final String dateIso; // YYYY-MM-DD
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final String location;
  final int colorValue;
  final bool remindMe;
  final int remindMinutesBefore;

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.dateIso,
    required this.startTime,
    required this.endTime,
    this.location = '',
    this.colorValue = 0xFF7C5CFC,
    this.remindMe = true,
    this.remindMinutesBefore = 15,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateIso': dateIso,
        'startTime': startTime,
        'endTime': endTime,
        'location': location,
        'colorValue': colorValue,
        'remindMe': remindMe,
        'remindMinutesBefore': remindMinutesBefore,
      };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
        id: json['id'] as String,
        title: json['title'] as String,
        dateIso: json['dateIso'] as String,
        startTime: (json['startTime'] as String?) ?? '09:00',
        endTime: (json['endTime'] as String?) ?? '10:00',
        location: (json['location'] as String?) ?? '',
        colorValue: (json['colorValue'] as int?) ?? 0xFF7C5CFC,
        remindMe: (json['remindMe'] as bool?) ?? true,
        remindMinutesBefore: (json['remindMinutesBefore'] as int?) ?? 15,
      );
}

class TodoTask {
  final String id;
  final String title;
  final String dateIso; // YYYY-MM-DD
  final bool isDone;
  final String priority; // 'high', 'medium', 'low'
  final String note;

  const TodoTask({
    required this.id,
    required this.title,
    required this.dateIso,
    this.isDone = false,
    this.priority = 'medium',
    this.note = '',
  });

  TodoTask copyWith({
    String? title,
    String? dateIso,
    bool? isDone,
    String? priority,
    String? note,
  }) {
    return TodoTask(
      id: id,
      title: title ?? this.title,
      dateIso: dateIso ?? this.dateIso,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateIso': dateIso,
        'isDone': isDone,
        'priority': priority,
        'note': note,
      };

  factory TodoTask.fromJson(Map<String, dynamic> json) => TodoTask(
        id: json['id'] as String,
        title: json['title'] as String,
        dateIso: json['dateIso'] as String,
        isDone: (json['isDone'] as bool?) ?? false,
        priority: (json['priority'] as String?) ?? 'medium',
        note: (json['note'] as String?) ?? '',
      );
}

class AppSettings {
  final bool isDarkMode;
  final String wallpaperPreset; // 'starry_night', 'aurora', 'midnight_blue', 'minimal_dark', 'custom'
  final String? customWallpaperPath;
  final bool notifyLunarSpecialDays; // Mùng 1 & Rằm
  final bool notifyHolidays;
  final bool showGoldHighlightForSpecialDays;

  const AppSettings({
    this.isDarkMode = true,
    this.wallpaperPreset = 'starry_night',
    this.customWallpaperPath,
    this.notifyLunarSpecialDays = true,
    this.notifyHolidays = true,
    this.showGoldHighlightForSpecialDays = true,
  });

  AppSettings copyWith({
    bool? isDarkMode,
    String? wallpaperPreset,
    String? customWallpaperPath,
    bool clearCustomWallpaper = false,
    bool? notifyLunarSpecialDays,
    bool? notifyHolidays,
    bool? showGoldHighlightForSpecialDays,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      wallpaperPreset: wallpaperPreset ?? this.wallpaperPreset,
      customWallpaperPath: clearCustomWallpaper
          ? null
          : (customWallpaperPath ?? this.customWallpaperPath),
      notifyLunarSpecialDays:
          notifyLunarSpecialDays ?? this.notifyLunarSpecialDays,
      notifyHolidays: notifyHolidays ?? this.notifyHolidays,
      showGoldHighlightForSpecialDays: showGoldHighlightForSpecialDays ??
          this.showGoldHighlightForSpecialDays,
    );
  }

  Map<String, dynamic> toJson() => {
        'isDarkMode': isDarkMode,
        'wallpaperPreset': wallpaperPreset,
        'customWallpaperPath': customWallpaperPath,
        'notifyLunarSpecialDays': notifyLunarSpecialDays,
        'notifyHolidays': notifyHolidays,
        'showGoldHighlightForSpecialDays': showGoldHighlightForSpecialDays,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
        isDarkMode: (json['isDarkMode'] as bool?) ?? true,
        wallpaperPreset: (json['wallpaperPreset'] as String?) ?? 'starry_night',
        customWallpaperPath: json['customWallpaperPath'] as String?,
        notifyLunarSpecialDays:
            (json['notifyLunarSpecialDays'] as bool?) ?? true,
        notifyHolidays: (json['notifyHolidays'] as bool?) ?? true,
        showGoldHighlightForSpecialDays:
            (json['showGoldHighlightForSpecialDays'] as bool?) ?? true,
      );
}
