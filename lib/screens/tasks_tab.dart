import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
import '../services/lunar_helper.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class TasksTab extends StatefulWidget {
  final List<TodoTask> tasks;
  final DateTime selectedDate;
  final bool isDark;
  final ValueChanged<TodoTask> onAddTask;
  final ValueChanged<TodoTask> onToggleTask;
  final ValueChanged<String> onDeleteTask;

  const TasksTab({
    super.key,
    required this.tasks,
    required this.selectedDate,
    required this.isDark,
    required this.onAddTask,
    required this.onToggleTask,
    required this.onDeleteTask,
  });

  @override
  State<TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<TasksTab> {
  String _filter = 'all'; // 'all', 'today', 'pending', 'done'

  Future<void> _showAddTaskDialog() async {
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String priority = 'medium';
    DateTime pickedDate = widget.selectedDate;

    final result = await showDialog<TodoTask>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final dateIso = StorageService.formatIso(pickedDate);
          return AlertDialog(
            backgroundColor:
                widget.isDark ? const Color(0xFF171C2E) : Colors.white,
            title: const Text('Thêm công việc mới'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'Nội dung công việc',
                      hintText: 'VD: Chuẩn bị báo cáo tuần',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Ghi chú (tùy chọn)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today, size: 18),
                    title: Text('Ngày: $dateIso',
                        style: const TextStyle(fontSize: 14)),
                    trailing: const Text('Đổi',
                        style: TextStyle(color: AppThemeHelper.accentPurple)),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: pickedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (d != null) setState(() => pickedDate = d);
                    },
                  ),
                  DropdownButtonFormField<String>(
                    initialValue: priority,
                    decoration: const InputDecoration(labelText: 'Độ ưu tiên'),
                    items: const [
                      DropdownMenuItem(value: 'high', child: Text('Cao')),
                      DropdownMenuItem(
                          value: 'medium', child: Text('Trung bình')),
                      DropdownMenuItem(value: 'low', child: Text('Thấp')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => priority = v);
                    },
                  ),
                ],
              ),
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
                    TodoTask(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      title: titleCtrl.text.trim(),
                      dateIso: dateIso,
                      priority: priority,
                      note: noteCtrl.text.trim(),
                    ),
                  );
                },
                child: const Text('Thêm'),
              ),
            ],
          );
        },
      ),
    );
    if (result != null) widget.onAddTask(result);
  }

  Color _priorityColor(String p) {
    switch (p) {
      case 'high':
        return Colors.redAccent;
      case 'low':
        return Colors.tealAccent.shade400;
      default:
        return AppThemeHelper.accentPurple;
    }
  }

  String _priorityLabel(String p) {
    switch (p) {
      case 'high':
        return 'Cao';
      case 'low':
        return 'Thấp';
      default:
        return 'TB';
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : const Color(0xFF1A1C24);
    final subColor = widget.isDark ? Colors.white60 : Colors.black54;
    final todayIso = StorageService.formatIso(DateTime.now());

    final doneCount = widget.tasks.where((t) => t.isDone).length;
    final totalCount = widget.tasks.length;
    final pendingCount = totalCount - doneCount;
    final ratio = totalCount == 0 ? 0.0 : doneCount / totalCount;

    final filtered = widget.tasks.where((t) {
      if (_filter == 'today') return t.dateIso == todayIso;
      if (_filter == 'pending') return !t.isDone;
      if (_filter == 'done') return t.isDone;
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Công việc',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppThemeHelper.accentPurple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _showAddTaskDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Thêm việc'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Card tóm tắt tiến độ đẹp hơn
            GlassCard(
              isDark: widget.isDark,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: ratio,
                          strokeWidth: 5,
                          backgroundColor: widget.isDark
                              ? Colors.white12
                              : Colors.grey.shade200,
                          color: AppThemeHelper.accentPurple,
                        ),
                        Text(
                          '${(ratio * 100).round()}%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tổng quan công việc',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Còn $pendingCount việc chưa xong • $doneCount đã hoàn thành',
                          style: TextStyle(fontSize: 12.5, color: subColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterPill(
                    label: 'Tất cả ($totalCount)',
                    active: _filter == 'all',
                    isDark: widget.isDark,
                    onTap: () => setState(() => _filter = 'all'),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Hôm nay',
                    active: _filter == 'today',
                    isDark: widget.isDark,
                    onTap: () => setState(() => _filter = 'today'),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Chưa xong ($pendingCount)',
                    active: _filter == 'pending',
                    isDark: widget.isDark,
                    onTap: () => setState(() => _filter = 'pending'),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: 'Đã xong ($doneCount)',
                    active: _filter == 'done',
                    isDark: widget.isDark,
                    onTap: () => setState(() => _filter = 'done'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: filtered.isEmpty
                  ? GlassCard(
                      isDark: widget.isDark,
                      child: Center(
                        child: Text(
                          'Không có công việc nào trong mục này.',
                          style: TextStyle(color: subColor),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (_, idx) {
                        final t = filtered[idx];
                        final pColor = _priorityColor(t.priority);
                        final parts = t.dateIso.split('-');
                        String lunarNote = t.dateIso;
                        if (parts.length == 3) {
                          final d = DateTime(int.parse(parts[0]),
                              int.parse(parts[1]), int.parse(parts[2]));
                          final l = LunarHelper.solarToLunar(
                              d.day, d.month, d.year);
                          lunarNote =
                              '${d.day}/${d.month} (${l.day}/${l.month} Âm)';
                        }

                        return GlassCard(
                          isDark: widget.isDark,
                          margin: const EdgeInsets.only(bottom: 10),
                          leftAccentColor: pColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => widget.onToggleTask(
                                  t.copyWith(isDone: !t.isDone),
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: t.isDone
                                        ? AppThemeHelper.accentPurple
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: t.isDone
                                          ? AppThemeHelper.accentPurple
                                          : subColor,
                                      width: 2,
                                    ),
                                  ),
                                  child: t.isDone
                                      ? const Icon(Icons.check,
                                          size: 15, color: Colors.white)
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t.title,
                                      style: TextStyle(
                                        color: t.isDone
                                            ? subColor
                                            : textColor,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.5,
                                        decoration: t.isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        Text(
                                          lunarNote,
                                          style: TextStyle(
                                              color: subColor, fontSize: 11.5),
                                        ),
                                        if (t.note.isNotEmpty) ...[
                                          Text(' • ${t.note}',
                                              style: TextStyle(
                                                  color: subColor,
                                                  fontSize: 11.5)),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: pColor.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _priorityLabel(t.priority),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: pColor,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.delete_outline,
                                    size: 18, color: subColor),
                                onPressed: () => widget.onDeleteTask(t.id),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool active;
  final bool isDark;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.active,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: active
              ? AppThemeHelper.accentPurple
              : (isDark ? Colors.white10 : Colors.white),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: active
                ? Colors.white
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }
}
