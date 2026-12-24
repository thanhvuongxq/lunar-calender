import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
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
  String _filter = 'all'; // 'all', 'today', 'pending'

  Future<void> _showAddTaskDialog() async {
    final titleCtrl = TextEditingController();
    String priority = 'medium';
    final dateIso = StorageService.formatIso(widget.selectedDate);

    final result = await showDialog<TodoTask>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor:
              widget.isDark ? const Color(0xFF171C2E) : Colors.white,
          title: const Text('Thêm công việc mới'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Nội dung công việc',
                  hintText: 'VD: Chuẩn bị báo cáo tuần (ngày $dateIso)',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: priority,
                decoration: const InputDecoration(labelText: 'Độ ưu tiên'),
                items: const [
                  DropdownMenuItem(value: 'high', child: Text('Cao')),
                  DropdownMenuItem(value: 'medium', child: Text('Trung bình')),
                  DropdownMenuItem(value: 'low', child: Text('Thấp')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => priority = v);
                },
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
                  TodoTask(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    title: titleCtrl.text.trim(),
                    dateIso: dateIso,
                    priority: priority,
                  ),
                );
              },
              child: const Text('Thêm'),
            ),
          ],
        ),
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

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : const Color(0xFF1A1C24);
    final subColor =
        widget.isDark ? Colors.white60 : Colors.black54;
    final todayIso = StorageService.formatIso(DateTime.now());

    final filtered = widget.tasks.where((t) {
      if (_filter == 'today') return t.dateIso == todayIso;
      if (_filter == 'pending') return !t.isDone;
      return true;
    }).toList();

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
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
                  ),
                  onPressed: _showAddTaskDialog,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Thêm việc'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _FilterPill(
                  label: 'Tất cả (${widget.tasks.length})',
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
                  label: 'Chưa xong',
                  active: _filter == 'pending',
                  isDark: widget.isDark,
                  onTap: () => setState(() => _filter = 'pending'),
                ),
              ],
            ),
            const SizedBox(height: 14),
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
                        return GlassCard(
                          isDark: widget.isDark,
                          margin: const EdgeInsets.only(bottom: 10),
                          leftAccentColor: _priorityColor(t.priority),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          child: CheckboxListTile(
                            value: t.isDone,
                            activeColor: AppThemeHelper.accentPurple,
                            onChanged: (_) => widget.onToggleTask(
                              t.copyWith(isDone: !t.isDone),
                            ),
                            title: Text(
                              t.title,
                              style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w600,
                                decoration: t.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Text(
                              'Ngày: ${t.dateIso}',
                              style: TextStyle(color: subColor, fontSize: 12),
                            ),
                            secondary: IconButton(
                              icon: Icon(Icons.delete_outline, color: subColor),
                              onPressed: () => widget.onDeleteTask(t.id),
                            ),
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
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
