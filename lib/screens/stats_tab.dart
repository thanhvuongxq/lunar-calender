import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
import '../services/lunar_helper.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class StatsTab extends StatelessWidget {
  final List<CalendarEvent> events;
  final List<TodoTask> tasks;
  final List<CountdownItem> countdowns;
  final AppSettings settings;
  final ValueChanged<CountdownItem> onAddCountdown;
  final ValueChanged<CountdownItem> onTogglePinCountdown;
  final ValueChanged<String> onDeleteCountdown;
  final VoidCallback onTogglePinTet;

  const StatsTab({
    super.key,
    required this.events,
    required this.tasks,
    required this.countdowns,
    required this.settings,
    required this.onAddCountdown,
    required this.onTogglePinCountdown,
    required this.onDeleteCountdown,
    required this.onTogglePinTet,
  });

  Future<void> _showAddCountdownDialog(BuildContext context) async {
    final titleCtrl = TextEditingController();
    DateTime pickedDate = DateTime.now().add(const Duration(days: 7));
    int selectedColor = 0xFF7C5CFC;
    bool isPinned = true;

    const colors = [
      0xFF7C5CFC,
      0xFFE0A94E,
      0xFF29B6F6,
      0xFFE066FF,
      0xFF26A69A,
    ];

    final result = await showDialog<CountdownItem>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final isDark = settings.isDarkMode;
          return AlertDialog(
            backgroundColor: isDark ? const Color(0xFF171C2E) : Colors.white,
            title: const Text('Thêm ngày đếm ngược'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Tên sự kiện đếm ngược',
                    hintText: 'VD: Sinh nhật, Du lịch Đà Lạt...',
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event),
                  title: Text(
                      'Ngày: ${pickedDate.day}/${pickedDate.month}/${pickedDate.year}'),
                  trailing: const Text('Chọn',
                      style: TextStyle(color: AppThemeHelper.accentPurple)),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: pickedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040),
                    );
                    if (d != null) setState(() => pickedDate = d);
                  },
                ),
                Row(
                  children: [
                    const Text('Màu:', style: TextStyle(fontSize: 13)),
                    const SizedBox(width: 10),
                    ...colors.map((c) => GestureDetector(
                          onTap: () => setState(() => selectedColor = c),
                          child: Container(
                            width: 22,
                            height: 22,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: Color(c),
                              shape: BoxShape.circle,
                              border: selectedColor == c
                                  ? Border.all(color: Colors.white, width: 2)
                                  : null,
                            ),
                          ),
                        )),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Ghim lên đầu',
                      style: TextStyle(fontSize: 14)),
                  value: isPinned,
                  activeTrackColor: AppThemeHelper.accentPurple,
                  onChanged: (v) => setState(() => isPinned = v),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Hủy'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppThemeHelper.accentPurple,
                ),
                onPressed: () {
                  if (titleCtrl.text.trim().isEmpty) return;
                  Navigator.pop(
                    ctx,
                    CountdownItem(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: titleCtrl.text.trim(),
                      dateIso: StorageService.formatIso(pickedDate),
                      isPinned: isPinned,
                      colorValue: selectedColor,
                    ),
                  );
                },
                child: const Text('Lưu'),
              ),
            ],
          );
        },
      ),
    );
    if (result != null) onAddCountdown(result);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = settings.isDarkMode;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1C24);
    final subColor = isDark ? Colors.white60 : Colors.black54;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextTet = LunarHelper.findNextTet(today);
    final daysToTet = nextTet.difference(today).inDays;
    final tetLunar =
        LunarHelper.solarToLunar(nextTet.day, nextTet.month, nextTet.year);
    final tetCanChi = LunarHelper.getCanChiYear(tetLunar.year);

    final doneCount = tasks.where((t) => t.isDone).length;
    final totalTasks = tasks.length;
    final progress = totalTasks == 0 ? 0.0 : doneCount / totalTasks;
    final upcoming = LunarHelper.upcomingHolidays(today, daysAhead: 120);

    final sortedCountdowns = List<CountdownItem>.from(countdowns)
      ..sort((a, b) => (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Thống kê & Đếm ngược',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppThemeHelper.accentPurple,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => _showAddCountdownDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Đếm ngược'),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Các mục đếm ngược tùy chỉnh được ghim lên trên
          ...sortedCountdowns.where((c) => c.isPinned).map((c) =>
              _buildCountdownCard(c, today, isDark, textColor, subColor)),

          // Đếm ngược Tết Nguyên Đán (có nút ghim/bỏ ghim)
          if (settings.pinTetCountdown)
            _buildTetCard(daysToTet, tetCanChi, nextTet, isDark, textColor,
                subColor, true),

          // Các mục đếm ngược khác chưa ghim
          ...sortedCountdowns.where((c) => !c.isPinned).map((c) =>
              _buildCountdownCard(c, today, isDark, textColor, subColor)),

          if (!settings.pinTetCountdown)
            _buildTetCard(daysToTet, tetCanChi, nextTet, isDark, textColor,
                subColor, false),

          const SizedBox(height: 6),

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
                      style: const TextStyle(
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

  Widget _buildTetCard(int daysToTet, String tetCanChi, DateTime nextTet,
      bool isDark, Color textColor, Color subColor, bool pinned) {
    return GlassCard(
      isDark: isDark,
      margin: const EdgeInsets.only(bottom: 10),
      leftAccentColor: AppThemeHelper.accentGold,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pinned ? '📌 Tết Nguyên Đán (Đã ghim)' : 'Tết Nguyên Đán',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppThemeHelper.accentGold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  daysToTet == 0
                      ? 'Chúc Mừng Năm Mới $tetCanChi!'
                      : 'Còn $daysToTet ngày đến Tết $tetCanChi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Mùng 1 Tết: ${nextTet.day}/${nextTet.month}/${nextTet.year}',
                  style: TextStyle(fontSize: 12, color: subColor),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: pinned ? 'Bỏ ghim Tết' : 'Ghim Tết lên đầu',
            icon: Icon(
              pinned ? Icons.push_pin : Icons.push_pin_outlined,
              color: pinned ? AppThemeHelper.accentGold : subColor,
              size: 20,
            ),
            onPressed: onTogglePinTet,
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownCard(CountdownItem item, DateTime today, bool isDark,
      Color textColor, Color subColor) {
    final parts = item.dateIso.split('-');
    final target = DateTime(
        int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
    final diff = target.difference(today).inDays;
    final statusText = diff > 0
        ? 'Còn $diff ngày'
        : (diff == 0 ? 'Hôm nay!' : 'Đã qua ${diff.abs()} ngày');

    return GlassCard(
      isDark: isDark,
      margin: const EdgeInsets.only(bottom: 10),
      leftAccentColor: item.color,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.isPinned ? '📌 ${item.title}' : item.title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${target.day}/${target.month}/${target.year} • $statusText',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: item.color,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: item.isPinned ? 'Bỏ ghim' : 'Ghim lên đầu',
            icon: Icon(
              item.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
              color: item.isPinned ? item.color : subColor,
              size: 20,
            ),
            onPressed: () =>
                onTogglePinCountdown(item.copyWith(isPinned: !item.isPinned)),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: subColor, size: 20),
            onPressed: () => onDeleteCountdown(item.id),
          ),
        ],
      ),
    );
  }
}
