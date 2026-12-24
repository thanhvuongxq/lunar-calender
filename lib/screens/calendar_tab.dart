import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
import '../services/lunar_helper.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/event_dialog.dart';
import '../widgets/glass_card.dart';

class CalendarTab extends StatelessWidget {
  final DateTime currentMonth;
  final DateTime selectedDate;
  final AppSettings settings;
  final List<CalendarEvent> events;
  final List<TodoTask> tasks;
  final Map<int, Map<String, String>> apiHolidaysByYear;
  final bool loadingApi;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<int> onChangeMonth;
  final VoidCallback onGoToday;
  final VoidCallback onOpenWallpaper;
  final VoidCallback onOpenNotifications;
  final ValueChanged<CalendarEvent> onSaveEvent;
  final ValueChanged<String> onDeleteEvent;

  const CalendarTab({
    super.key,
    required this.currentMonth,
    required this.selectedDate,
    required this.settings,
    required this.events,
    required this.tasks,
    required this.apiHolidaysByYear,
    required this.loadingApi,
    required this.onSelectDate,
    required this.onChangeMonth,
    required this.onGoToday,
    required this.onOpenWallpaper,
    required this.onOpenNotifications,
    required this.onSaveEvent,
    required this.onDeleteEvent,
  });

  String? _holidayFor(DateTime date, LunarDate lunar) {
    final local = LunarHelper.getLocalHoliday(date, lunar);
    final api = apiHolidaysByYear[date.year]?[StorageService.formatIso(date)];
    return local ?? api;
  }

  String? _specialDayReason(DateTime date, LunarDate lunar) {
    final holiday = _holidayFor(date, lunar);
    if (holiday != null) return holiday;
    if (lunar.day == 1) return 'Mùng 1 tháng ${lunar.month}${lunar.isLeap ? ' nhuận' : ''} Âm lịch';
    if (lunar.day == 15) return 'Rằm tháng ${lunar.month}${lunar.isLeap ? ' nhuận' : ''} Âm lịch';
    return null;
  }

  void _openSearchSheet(BuildContext context) {
    final isDark = settings.isDarkMode;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF15192B) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        String query = '';
        return StatefulBuilder(
          builder: (ctx, setState) {
            final q = query.trim().toLowerCase();
            final matchedEvents = events
                .where((e) =>
                    e.title.toLowerCase().contains(q) ||
                    e.location.toLowerCase().contains(q))
                .toList();
            final matchedTasks = tasks
                .where((t) => t.title.toLowerCase().contains(q))
                .toList();
            final holidays =
                LunarHelper.upcomingHolidays(DateTime.now(), daysAhead: 365)
                    .where((h) => h.name.toLowerCase().contains(q))
                    .take(10)
                    .toList();

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.72,
              maxChildSize: 0.9,
              builder: (_, ctrl) => Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextField(
                      autofocus: true,
                      onChanged: (v) => setState(() => query = v),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Tìm sự kiện, công việc, ngày lễ...',
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView(
                        controller: ctrl,
                        children: [
                          if (matchedEvents.isNotEmpty) ...[
                            const Text('Sự kiện',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            ...matchedEvents.map((e) => ListTile(
                                  leading: Icon(Icons.event, color: e.color),
                                  title: Text(e.title),
                                  subtitle:
                                      Text('${e.dateIso} • ${e.startTime}'),
                                  onTap: () {
                                    final parts = e.dateIso.split('-');
                                    onSelectDate(DateTime(
                                      int.parse(parts[0]),
                                      int.parse(parts[1]),
                                      int.parse(parts[2]),
                                    ));
                                    Navigator.pop(ctx);
                                  },
                                )),
                          ],
                          if (matchedTasks.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Text('Công việc',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            ...matchedTasks.map((t) => ListTile(
                                  leading: Icon(
                                    t.isDone
                                        ? Icons.check_circle
                                        : Icons.radio_button_unchecked,
                                    color: AppThemeHelper.accentPurple,
                                  ),
                                  title: Text(t.title),
                                  subtitle: Text(t.dateIso),
                                )),
                          ],
                          if (holidays.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            const Text('Ngày lễ sắp tới',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            ...holidays.map((h) => ListTile(
                                  leading: const Icon(Icons.celebration,
                                      color: AppThemeHelper.accentGold),
                                  title: Text(h.name),
                                  subtitle: Text(
                                      '${h.date.day}/${h.date.month}/${h.date.year} • Âm ${h.lunar.day}/${h.lunar.month}'),
                                  onTap: () {
                                    onSelectDate(h.date);
                                    Navigator.pop(ctx);
                                  },
                                )),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = settings.isDarkMode;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1C24);
    final subTextColor =
        isDark ? Colors.white.withValues(alpha: 0.68) : Colors.black54;

    final firstDay = DateTime(currentMonth.year, currentMonth.month, 1);
    final daysInMonth =
        DateTime(currentMonth.year, currentMonth.month + 1, 0).day;
    final startOffset = (firstDay.weekday - 1) % 7;
    final totalCells = ((startOffset + daysInMonth + 6) ~/ 7) * 7;

    final midMonthLunar =
        LunarHelper.solarToLunar(15, currentMonth.month, currentMonth.year);
    final monthCanChi = LunarHelper.getCanChiYear(midMonthLunar.year);

    final selectedLunar = LunarHelper.solarToLunar(
        selectedDate.day, selectedDate.month, selectedDate.year);
    final selectedIso = StorageService.formatIso(selectedDate);
    final dayEvents = events.where((e) => e.dateIso == selectedIso).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    final specialReason = _specialDayReason(selectedDate, selectedLunar);
    final now = DateTime.now();

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          // Header gọn giống Hình 2, không bị đè chữ
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Tháng ${currentMonth.month}, ${currentMonth.year}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ),
                          if (loadingApi)
                            const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: SizedBox(
                                width: 12,
                                height: 12,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tháng ${midMonthLunar.month} - Năm $monthCanChi',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12.5, color: subTextColor),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onGoToday,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppThemeHelper.accentPurple
                          : AppThemeHelper.accentPurple.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      'Hôm nay',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? Colors.white
                            : AppThemeHelper.accentPurple,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                IconButton(
                  tooltip: 'Đổi hình nền / Giao diện',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.image_outlined, color: textColor, size: 22),
                  onPressed: onOpenWallpaper,
                ),
                IconButton(
                  tooltip: 'Thông báo',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.notifications_none_rounded,
                      color: textColor, size: 22),
                  onPressed: onOpenNotifications,
                ),
                IconButton(
                  tooltip: 'Tìm kiếm',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.search_rounded, color: textColor, size: 22),
                  onPressed: () => _openSearchSheet(context),
                ),
              ],
            ),
          ),

          // Calendar Glass Card — hỗ trợ vuốt trái/phải + nút < > thoáng ở trên
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: GestureDetector(
              onHorizontalDragEnd: (details) {
                final v = details.primaryVelocity ?? 0;
                if (v < -250) {
                  onChangeMonth(1); // Vuốt trái -> tháng sau
                } else if (v > 250) {
                  onChangeMonth(-1); // Vuốt phải -> tháng trước
                }
              },
              child: GlassCard(
                isDark: isDark,
                borderRadius: 20,
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  children: [
                    // Hàng điều hướng tháng gọn trong card
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 32, minHeight: 28),
                          icon: Icon(Icons.chevron_left,
                              size: 20, color: subTextColor),
                          onPressed: () => onChangeMonth(-1),
                        ),
                        Text(
                          'Vuốt ngang để đổi tháng',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: subTextColor.withValues(alpha: 0.6),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                              minWidth: 32, minHeight: 28),
                          icon: Icon(Icons.chevron_right,
                              size: 20, color: subTextColor),
                          onPressed: () => onChangeMonth(1),
                        ),
                      ],
                    ),
                    Row(
                      children: ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN']
                          .map((d) => Expanded(
                                child: Center(
                                  child: Text(
                                    d,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: d == 'CN'
                                          ? Colors.redAccent.shade200
                                          : subTextColor,
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 6),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                        childAspectRatio: 0.94,
                      ),
                      itemCount: totalCells,
                      itemBuilder: (_, index) {
                        final dayOffset = index - startOffset;
                        final date = DateTime(currentMonth.year,
                            currentMonth.month, 1 + dayOffset);
                        final inMonth = date.month == currentMonth.month;
                        final lunar = LunarHelper.solarToLunar(
                            date.day, date.month, date.year);
                        final iso = StorageService.formatIso(date);

                        final isSelected = date.year == selectedDate.year &&
                            date.month == selectedDate.month &&
                            date.day == selectedDate.day;
                        final isToday = date.year == now.year &&
                            date.month == now.month &&
                            date.day == now.day;

                        final cellEvents =
                            events.where((e) => e.dateIso == iso).toList();
                        final holiday = _holidayFor(date, lunar);
                        final isSpecialDay = holiday != null ||
                            lunar.day == 1 ||
                            lunar.day == 15;
                        final showGoldRing =
                            settings.showGoldHighlightForSpecialDays &&
                                inMonth &&
                                isSpecialDay &&
                                !isSelected;

                        return GestureDetector(
                          onTap: () => onSelectDate(date),
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppThemeHelper.accentPurple
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: isSelected
                                  ? null
                                  : (showGoldRing
                                      ? Border.all(
                                          color: AppThemeHelper.accentGold
                                              .withValues(alpha: 0.85),
                                          width: 1.25,
                                        )
                                      : (isToday
                                          ? Border.all(
                                              color:
                                                  AppThemeHelper.accentPurple,
                                              width: 1.5,
                                            )
                                          : null)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: !inMonth
                                        ? subTextColor.withValues(alpha: 0.35)
                                        : (isSelected
                                            ? Colors.white
                                            : (date.weekday == DateTime.sunday
                                                ? Colors.redAccent.shade200
                                                : textColor)),
                                  ),
                                ),
                                if (inMonth) ...[
                                  Text(
                                    lunar.shortLabel,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      color: isSelected
                                          ? Colors.white
                                              .withValues(alpha: 0.85)
                                          : (lunar.day == 1 || lunar.day == 15
                                              ? AppThemeHelper.accentGold
                                              : subTextColor),
                                    ),
                                  ),
                                  if (cellEvents.isNotEmpty || holiday != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          ...cellEvents.take(3).map(
                                                (e) => Container(
                                                  width: 4,
                                                  height: 4,
                                                  margin: const EdgeInsets
                                                      .symmetric(horizontal: 1),
                                                  decoration: BoxDecoration(
                                                    color: isSelected
                                                        ? Colors.white
                                                        : e.color,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              ),
                                          if (cellEvents.isEmpty &&
                                              holiday != null)
                                            Container(
                                              width: 4,
                                              height: 4,
                                              decoration: BoxDecoration(
                                                color: isSelected
                                                    ? Colors.white
                                                    : AppThemeHelper.accentGold,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Agenda header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: TextStyle(fontSize: 15, color: textColor),
                      children: [
                        TextSpan(
                          text:
                              'Lịch trình ngày ${selectedDate.day}/${selectedDate.month} ',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextSpan(
                          text:
                              '(${selectedLunar.day}/${selectedLunar.month}${selectedLunar.isLeap ? 'N' : ''} Âm lịch)',
                          style: TextStyle(fontSize: 13, color: subTextColor),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.1)
                        : Colors.black.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${dayEvents.length} sự kiện',
                    style: TextStyle(fontSize: 11.5, color: subTextColor),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () async {
                    final created = await showEventEditorDialog(
                      context: context,
                      dateIso: selectedIso,
                      isDark: isDark,
                    );
                    if (created != null) onSaveEvent(created);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppThemeHelper.accentPurple,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child:
                        const Icon(Icons.add, size: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),

          // Agenda list
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
              children: [
                if (specialReason != null)
                  GlassCard(
                    isDark: isDark,
                    margin: const EdgeInsets.only(bottom: 10),
                    leftAccentColor: AppThemeHelper.accentGold,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded,
                            color: AppThemeHelper.accentGold, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            specialReason,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (dayEvents.isEmpty && specialReason == null)
                  GlassCard(
                    isDark: isDark,
                    padding: const EdgeInsets.symmetric(
                        vertical: 20, horizontal: 16),
                    child: Center(
                      child: Text(
                        'Chưa có sự kiện nào. Nhấn + để thêm lịch trình.',
                        style: TextStyle(color: subTextColor, fontSize: 13.5),
                      ),
                    ),
                  ),
                ...dayEvents.map(
                  (ev) => GestureDetector(
                    onTap: () async {
                      final edited = await showEventEditorDialog(
                        context: context,
                        dateIso: selectedIso,
                        isDark: isDark,
                        existing: ev,
                      );
                      if (edited != null) onSaveEvent(edited);
                    },
                    onLongPress: () => onDeleteEvent(ev.id),
                    child: GlassCard(
                      isDark: isDark,
                      margin: const EdgeInsets.only(bottom: 10),
                      leftAccentColor: ev.color,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${ev.startTime} - ${ev.endTime}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: ev.color,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  ev.title,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                                if (ev.location.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    ev.location,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: subTextColor,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right,
                              size: 20, color: subTextColor),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
