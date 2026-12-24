import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
import '../theme/app_theme.dart';

Future<CalendarEvent?> showEventEditorDialog({
  required BuildContext context,
  required String dateIso,
  required bool isDark,
  CalendarEvent? existing,
}) async {
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final locationCtrl = TextEditingController(text: existing?.location ?? '');
  final startCtrl = TextEditingController(text: existing?.startTime ?? '09:00');
  final endCtrl = TextEditingController(text: existing?.endTime ?? '10:00');
  int selectedColor = existing?.colorValue ?? 0xFF7C5CFC;
  bool remindMe = existing?.remindMe ?? true;

  const colors = [
    0xFF7C5CFC,
    0xFF29B6F6,
    0xFFE066FF,
    0xFF26A69A,
    0xFFFFB74D,
  ];

  return showDialog<CalendarEvent>(
    context: context,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            backgroundColor: isDark ? const Color(0xFF171C2E) : Colors.white,
            title: Text(existing == null ? 'Thêm sự kiện' : 'Sửa sự kiện'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Tên sự kiện',
                      hintText: 'VD: Họp giao ban đầu tuần',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: startCtrl,
                          decoration: const InputDecoration(labelText: 'Bắt đầu'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: endCtrl,
                          decoration: const InputDecoration(labelText: 'Kết thúc'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: locationCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Địa điểm / Ghi chú',
                      hintText: 'VD: Phòng họp lớn',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Text('Màu thẻ:', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 10),
                      ...colors.map(
                        (c) => GestureDetector(
                          onTap: () => setState(() => selectedColor = c),
                          child: Container(
                            width: 24,
                            height: 24,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: Color(c),
                              shape: BoxShape.circle,
                              border: selectedColor == c
                                  ? Border.all(color: Colors.white, width: 2.5)
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Nhắc nhở trước 15 phút',
                        style: TextStyle(fontSize: 14)),
                    value: remindMe,
                    activeTrackColor: AppThemeHelper.accentPurple,
                    onChanged: (v) => setState(() => remindMe = v),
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
                    CalendarEvent(
                      id: existing?.id ??
                          DateTime.now().millisecondsSinceEpoch.toString(),
                      title: titleCtrl.text.trim(),
                      dateIso: dateIso,
                      startTime: startCtrl.text.trim().isEmpty
                          ? '09:00'
                          : startCtrl.text.trim(),
                      endTime: endCtrl.text.trim().isEmpty
                          ? '10:00'
                          : endCtrl.text.trim(),
                      location: locationCtrl.text.trim(),
                      colorValue: selectedColor,
                      remindMe: remindMe,
                    ),
                  );
                },
                child: const Text('Lưu'),
              ),
            ],
          );
        },
      );
    },
  );
}
