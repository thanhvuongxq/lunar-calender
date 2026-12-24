import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
import '../services/lunar_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class StatsTab extends StatelessWidget {
  final List<CalendarEvent> events;
  final List<TodoTask> tasks;
  final bool isDark;

  const StatsTab({
    super.key,
    required this.events,
    required this.tasks,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF1A1C24);
    final subColor = isDark ? Colors.white60 : Colors.black54;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextTet = LunarHelper.findNextTet(today);
    final daysToTet = nextTet.difference(today).inDays;
    final tetLunar = LunarHelper.solarToLunar(
        nextTet.day, nextTet.month, nextTet.year);
    final tetCanChi = LunarHelper.getCanChiYear(tetLunar.year);

    final doneCount = tasks.where((t) => t.isDone).length;
    final totalTasks = tasks.length;
    final progress = totalTasks == 0 ? 0.0 : doneCount / totalTasks;
    final upcoming = LunarHelper.upcomingHolidays(today, daysAhead: 120);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        children: [
          Text(
            'Thống kê & Đếm ngược',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 14),

          // Đếm ngược Tết
          GlassCard(
            isDark: isDark,
            leftAccentColor: AppThemeHelper.accentGold,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Đếm ngược Tết Nguyên Đán',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppThemeHelper.accentGold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        daysToTet == 0
                            ? 'Chúc Mừng Năm Mới $tetCanChi!'
                            : 'Còn $daysToTet ngày nữa đến Tết $tetCanChi',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Mùng 1 Tết: ${nextTet.day}/${nextTet.month}/${nextTet.year}',
                        style: TextStyle(fontSize: 12.5, color: subColor),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.auto_awesome,
                    color: AppThemeHelper.accentGold, size: 32),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Thống kê công việc & sự kiện
          GlassCard(
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tiến độ công việc',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(6),
                  backgroundColor:
                      isDark ? Colors.white12 : Colors.grey.shade200,
                  color: AppThemeHelper.accentPurple,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Hoàn thành: $doneCount / $totalTasks việc',
                      style: TextStyle(color: subColor, fontSize: 13),
                    ),
                    Text(
                      'Tổng sự kiện: ${events.length}',
                      style: TextStyle(
                        color: AppThemeHelper.accentPurple,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Ngày lễ sắp tới (120 ngày)',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          ...upcoming.map((h) {
            final diff = h.date.difference(today).inDays;
            return GlassCard(
              isDark: isDark,
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          h.name,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Dương ${h.date.day}/${h.date.month}/${h.date.year} • Âm ${h.lunar.day}/${h.lunar.month}',
                          style: TextStyle(fontSize: 12, color: subColor),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppThemeHelper.accentPurple.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      diff == 0 ? 'Hôm nay' : 'Còn $diff ngày',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppThemeHelper.accentPurple,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
