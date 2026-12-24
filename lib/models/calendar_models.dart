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

class CountdownItem {
  final String id;
  final String title;
  final String dateIso; // YYYY-MM-DD
  final bool isPinned;
  final int colorValue;

  const CountdownItem({
    required this.id,
    required this.title,
    required this.dateIso,
    this.isPinned = false,
    this.colorValue = 0xFF7C5CFC,
  });

  Color get color => Color(colorValue);

  CountdownItem copyWith({
    String? title,
    String? dateIso,
    bool? isPinned,
    int? colorValue,
  }) {
    return CountdownItem(
      id: id,
      title: title ?? this.title,
      dateIso: dateIso ?? this.dateIso,
      isPinned: isPinned ?? this.isPinned,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dateIso': dateIso,
        'isPinned': isPinned,
        'colorValue': colorValue,
      };

  factory CountdownItem.fromJson(Map<String, dynamic> json) => CountdownItem(
        id: json['id'] as String,
        title: json['title'] as String,
        dateIso: json['dateIso'] as String,
        isPinned: (json['isPinned'] as bool?) ?? false,
        colorValue: (json['colorValue'] as int?) ?? 0xFF7C5CFC,
      );
}

class WidgetStyleSettings {
  final String bgStyle; // 'glass_dark', 'oled_black', 'purple_night', 'light_glass', 'christmas_snow'
  final int textColorValue;
  final int accentColorValue;
  final String fontScale; // 'small', 'medium', 'large'
  final String fontFamily; // 'sans', 'serif', 'monospace', 'cursive'
  final bool snowEnabled;

  const WidgetStyleSettings({
    this.bgStyle = 'glass_dark',
    this.textColorValue = 0xFFFFFFFF,
    this.accentColorValue = 0xFFE0A94E,
    this.fontScale = 'medium',
    this.fontFamily = 'sans',
    this.snowEnabled = true,
  });

  WidgetStyleSettings copyWith({
    String? bgStyle,
    int? textColorValue,
    int? accentColorValue,
    String? fontScale,
    String? fontFamily,
    bool? snowEnabled,
  }) {
    return WidgetStyleSettings(
      bgStyle: bgStyle ?? this.bgStyle,
      textColorValue: textColorValue ?? this.textColorValue,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      fontScale: fontScale ?? this.fontScale,
      fontFamily: fontFamily ?? this.fontFamily,
      snowEnabled: snowEnabled ?? this.snowEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'bgStyle': bgStyle,
        'textColorValue': textColorValue,
        'accentColorValue': accentColorValue,
        'fontScale': fontScale,
        'fontFamily': fontFamily,
        'snowEnabled': snowEnabled,
      };

  factory WidgetStyleSettings.fromJson(Map<String, dynamic> json) =>
      WidgetStyleSettings(
        bgStyle: (json['bgStyle'] as String?) ?? 'glass_dark',
        textColorValue: (json['textColorValue'] as int?) ?? 0xFFFFFFFF,
        accentColorValue: (json['accentColorValue'] as int?) ?? 0xFFE0A94E,
        fontScale: (json['fontScale'] as String?) ?? 'medium',
        fontFamily: (json['fontFamily'] as String?) ?? 'sans',
        snowEnabled: (json['snowEnabled'] as bool?) ?? true,
      );
}

class AppSettings {
  final bool isDarkMode;
  final String wallpaperPreset; // 'starry_night', 'aurora', 'midnight_blue', 'minimal_dark', 'custom'
  final String? customWallpaperPath;
  final bool notifyLunarSpecialDays;
  final bool notifyHolidays;
  final bool showGoldHighlightForSpecialDays;
  final bool pinTetCountdown;
  final bool enableSnowfall;
  final String appFontFamily; // 'sans', 'serif', 'monospace', 'cursive'

  const AppSettings({
    this.isDarkMode = true,
    this.wallpaperPreset = 'starry_night',
    this.customWallpaperPath,
    this.notifyLunarSpecialDays = true,
    this.notifyHolidays = true,
    this.showGoldHighlightForSpecialDays = true,
    this.pinTetCountdown = true,
    this.enableSnowfall = true,
    this.appFontFamily = 'sans',
  });

  AppSettings copyWith({
    bool? isDarkMode,
    String? wallpaperPreset,
    String? customWallpaperPath,
    bool clearCustomWallpaper = false,
    bool? notifyLunarSpecialDays,
    bool? notifyHolidays,
    bool? showGoldHighlightForSpecialDays,
    bool? pinTetCountdown,
    bool? enableSnowfall,
    String? appFontFamily,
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
      pinTetCountdown: pinTetCountdown ?? this.pinTetCountdown,
      enableSnowfall: enableSnowfall ?? this.enableSnowfall,
      appFontFamily: appFontFamily ?? this.appFontFamily,
    );
  }

  Map<String, dynamic> toJson() => {
        'isDarkMode': isDarkMode,
        'wallpaperPreset': wallpaperPreset,
        'customWallpaperPath': customWallpaperPath,
        'notifyLunarSpecialDays': notifyLunarSpecialDays,
        'notifyHolidays': notifyHolidays,
        'showGoldHighlightForSpecialDays': showGoldHighlightForSpecialDays,
        'pinTetCountdown': pinTetCountdown,
        'enableSnowfall': enableSnowfall,
        'appFontFamily': appFontFamily,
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
        pinTetCountdown: (json['pinTetCountdown'] as bool?) ?? true,
        enableSnowfall: (json['enableSnowfall'] as bool?) ?? true,
        appFontFamily: (json['appFontFamily'] as String?) ?? 'sans',
      );
}
