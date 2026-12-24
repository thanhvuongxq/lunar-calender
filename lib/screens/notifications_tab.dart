import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
import '../services/lunar_helper.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class NotificationsTab extends StatelessWidget {
  final AppSettings settings;
  final List<CalendarEvent> events;
  final ValueChanged<AppSettings> onUpdateSettings;

  const NotificationsTab({
    super.key,
    required this.settings,
    required this.events,
    required this.onUpdateSettings,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = settings.isDarkMode;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1C24);
    final subColor = isDark ? Colors.white60 : Colors.black54;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcomingLunar = <({DateTime date, String label})>[];
    for (int i = 0; i <= 35; i++) {
      final d = today.add(Duration(days: i));
      final lunar = LunarHelper.solarToLunar(d.day, d.month, d.year);
      final holiday = LunarHelper.getLocalHoliday(d, lunar);
      if (holiday != null) {
        upcomingLunar.add((date: d, label: holiday));
      } else if (lunar.day == 1) {
        upcomingLunar.add(
            (date: d, label: 'Mùng 1 tháng ${lunar.month} Âm lịch'));
      } else if (lunar.day == 15) {
        upcomingLunar.add(
            (date: d, label: 'Rằm tháng ${lunar.month} Âm lịch'));
      }
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Thông báo & Nhắc lịch',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  await NotificationService.showInstantNotification(
                    title: 'Nhắc nhở Lịch Âm',
                    body: 'Thông báo đang hoạt động bình thường!',
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Đã gửi thông báo thử!'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.notifications_active_outlined, size: 18),
                label: const Text('Thử'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassCard(
            isDark: isDark,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Nhắc ngày Mùng 1 & Rằm (07:30)',
                      style: TextStyle(color: textColor, fontSize: 14.5)),
                  value: settings.notifyLunarSpecialDays,
                  activeTrackColor: AppThemeHelper.accentPurple,
                  onChanged: (v) => onUpdateSettings(
                    settings.copyWith(notifyLunarSpecialDays: v),
                  ),
                ),
                Divider(color: isDark ? Colors.white12 : Colors.black12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Nhắc ngày Lễ / Tết (07:30)',
                      style: TextStyle(color: textColor, fontSize: 14.5)),
                  value: settings.notifyHolidays,
                  activeTrackColor: AppThemeHelper.accentPurple,
                  onChanged: (v) => onUpdateSettings(
                    settings.copyWith(notifyHolidays: v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Lịch nhắc sắp tới (35 ngày)',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          ...upcomingLunar.map((item) => GlassCard(
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 8),
                leftAccentColor: AppThemeHelper.accentGold,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_none_rounded,
                        color: AppThemeHelper.accentGold, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.label,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: textColor)),
                          Text(
                            '${item.date.day}/${item.date.month}/${item.date.year} • 07:30',
                            style: TextStyle(fontSize: 12, color: subColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
          ...events.where((e) => e.remindMe).take(10).map((ev) => GlassCard(
                isDark: isDark,
                margin: const EdgeInsets.only(bottom: 8),
                leftAccentColor: ev.color,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.alarm, color: ev.color, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ev.title,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: textColor)),
                          Text(
                            '${ev.dateIso} • ${ev.startTime} (nhắc trước ${ev.remindMinutesBefore}p)',
                            style: TextStyle(fontSize: 12, color: subColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
