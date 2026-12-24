import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
import '../services/widget_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/widget_previews.dart';

class ProfileTab extends StatelessWidget {
  final AppSettings settings;
  final WidgetStyleSettings widgetStyle;
  final List<CalendarEvent> events;
  final List<TodoTask> tasks;
  final ValueChanged<AppSettings> onUpdateSettings;
  final ValueChanged<WidgetStyleSettings> onUpdateWidgetStyle;
  final VoidCallback onOpenWallpaper;

  const ProfileTab({
    super.key,
    required this.settings,
    required this.widgetStyle,
    required this.events,
    required this.tasks,
    required this.onUpdateSettings,
    required this.onUpdateWidgetStyle,
    required this.onOpenWallpaper,
  });

  Future<void> _pinWidget(
      BuildContext context, String providerName, String label) async {
    final supported = await WidgetService.isPinSupported();
    if (!supported) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Launcher không hỗ trợ ghim tự động. Hãy nhấn giữ màn hình chính → Widget → chọn "$label".',
            ),
          ),
        );
      }
      return;
    }
    await WidgetService.pinWidget(providerName);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = settings.isDarkMode;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1C24);
    final subColor = isDark ? Colors.white60 : Colors.black54;

    final now = DateTime.now();
    final look = WidgetLook(widgetStyle);
    final todayData = WidgetService.buildDay(
        DateTime(now.year, now.month, now.day), events, tasks);
    final monthCells = WidgetService.buildMonthCells(now.year, now.month);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
        children: [
          Text(
            'Cá nhân & Widget',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 14),

          // Giao diện app
          GlassCard(
            isDark: isDark,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Giao diện tối (Dark Glassmorphism)',
                      style: TextStyle(color: textColor, fontSize: 14.5)),
                  value: settings.isDarkMode,
                  activeTrackColor: AppThemeHelper.accentPurple,
                  onChanged: (v) =>
                      onUpdateSettings(settings.copyWith(isDarkMode: v)),
                ),
                Divider(color: isDark ? Colors.white12 : Colors.black12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Hiệu ứng tuyết rơi Noel ❄️ (trong Lịch)',
                      style: TextStyle(color: textColor, fontSize: 14.5)),
                  value: settings.enableSnowfall,
                  activeTrackColor: Colors.lightBlueAccent,
                  onChanged: (v) =>
                      onUpdateSettings(settings.copyWith(enableSnowfall: v)),
                ),
                Divider(color: isDark ? Colors.white12 : Colors.black12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.wallpaper_rounded,
                      color: AppThemeHelper.accentPurple),
                  title: Text('Đổi hình nền / Ảnh từ thư viện',
                      style: TextStyle(color: textColor, fontSize: 14.5)),
                  trailing: Icon(Icons.chevron_right, color: subColor),
                  onTap: onOpenWallpaper,
                ),
                Divider(color: isDark ? Colors.white12 : Colors.black12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Viền vàng ngày Mùng 1, Rằm & Ngày lễ',
                      style: TextStyle(color: textColor, fontSize: 14.5)),
                  value: settings.showGoldHighlightForSpecialDays,
                  activeTrackColor: AppThemeHelper.accentGold,
                  onChanged: (v) => onUpdateSettings(
                    settings.copyWith(showGoldHighlightForSpecialDays: v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Font chữ toàn App
          GlassCard(
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Font chữ ứng dụng',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textColor)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _fontChip('Mặc định', 'sans',
                        settings.appFontFamily == 'sans', isDark, (v) {
                      onUpdateSettings(settings.copyWith(appFontFamily: v));
                    }),
                    _fontChip('Có chân (Serif)', 'serif',
                        settings.appFontFamily == 'serif', isDark, (v) {
                      onUpdateSettings(settings.copyWith(appFontFamily: v));
                    }),
                    _fontChip('Kỹ thuật (Mono)', 'monospace',
                        settings.appFontFamily == 'monospace', isDark, (v) {
                      onUpdateSettings(settings.copyWith(appFontFamily: v));
                    }),
                    _fontChip('Mềm mại', 'cursive',
                        settings.appFontFamily == 'cursive', isDark, (v) {
                      onUpdateSettings(settings.copyWith(appFontFamily: v));
                    }),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Tùy chỉnh kiểu dáng Widget
          Text(
            'Tùy chỉnh màu, font & tuyết rơi Widget',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),
          GlassCard(
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nền Widget',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: subColor)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _styleChip('Kính tối', 'glass_dark',
                        widgetStyle.bgStyle == 'glass_dark', isDark, (v) {
                      onUpdateWidgetStyle(widgetStyle.copyWith(bgStyle: v));
                    }),
                    _styleChip('Noel Tuyết ❄️', 'christmas_snow',
                        widgetStyle.bgStyle == 'christmas_snow', isDark, (v) {
                      onUpdateWidgetStyle(widgetStyle.copyWith(
                          bgStyle: v, snowEnabled: true));
                    }),
                    _styleChip('Đen OLED', 'oled_black',
                        widgetStyle.bgStyle == 'oled_black', isDark, (v) {
                      onUpdateWidgetStyle(widgetStyle.copyWith(bgStyle: v));
                    }),
                    _styleChip('Tím đêm', 'purple_night',
                        widgetStyle.bgStyle == 'purple_night', isDark, (v) {
                      onUpdateWidgetStyle(widgetStyle.copyWith(bgStyle: v));
                    }),
                    _styleChip('Sáng mờ', 'light_glass',
                        widgetStyle.bgStyle == 'light_glass', isDark, (v) {
                      onUpdateWidgetStyle(widgetStyle.copyWith(bgStyle: v));
                    }),
                  ],
                ),
                const SizedBox(height: 12),
                Text('Font chữ Widget',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: subColor)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _fontChip('Mặc định', 'sans',
                        widgetStyle.fontFamily == 'sans', isDark, (v) {
                      onUpdateWidgetStyle(widgetStyle.copyWith(fontFamily: v));
                    }),
                    _fontChip('Có chân (Serif)', 'serif',
                        widgetStyle.fontFamily == 'serif', isDark, (v) {
                      onUpdateWidgetStyle(widgetStyle.copyWith(fontFamily: v));
                    }),
                    _fontChip('Kỹ thuật (Mono)', 'monospace',
                        widgetStyle.fontFamily == 'monospace', isDark, (v) {
                      onUpdateWidgetStyle(widgetStyle.copyWith(fontFamily: v));
                    }),
                    _fontChip('Mềm mại', 'cursive',
                        widgetStyle.fontFamily == 'cursive', isDark, (v) {
                      onUpdateWidgetStyle(widgetStyle.copyWith(fontFamily: v));
                    }),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Màu nhấn',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: subColor)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              0xFFE0A94E,
                              0xFF7C5CFC,
                              0xFF29B6F6,
                              0xFFFF6B8B,
                            ].map((c) {
                              final sel = widgetStyle.accentColorValue == c;
                              return GestureDetector(
                                onTap: () => onUpdateWidgetStyle(
                                  widgetStyle.copyWith(accentColorValue: c),
                                ),
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    color: Color(c),
                                    shape: BoxShape.circle,
                                    border: sel
                                        ? Border.all(
                                            color: textColor, width: 2.5)
                                        : null,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Cỡ chữ',
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: subColor)),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            _sizeChip('Nhỏ', 'small',
                                widgetStyle.fontScale == 'small', isDark),
                            const SizedBox(width: 6),
                            _sizeChip('Vừa', 'medium',
                                widgetStyle.fontScale == 'medium', isDark),
                            const SizedBox(width: 6),
                            _sizeChip('Lớn', 'large',
                                widgetStyle.fontScale == 'large', isDark),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Trang trí tuyết rơi Noel trên Widget ❄️',
                      style: TextStyle(color: textColor, fontSize: 13.5)),
                  value: widgetStyle.snowEnabled,
                  activeTrackColor: Colors.lightBlueAccent,
                  onChanged: (v) =>
                      onUpdateWidgetStyle(widgetStyle.copyWith(snowEnabled: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text(
            'Xem trước & Cài Widget ra màn hình',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 10),

          // Preview + Pin Widget 2x2
          _WidgetPreviewSection(
            title: 'Widget Nhỏ (2x2)',
            isDark: isDark,
            onPin: () => _pinWidget(
              context,
              WidgetService.androidSmallProvider,
              'Lịch Âm Nhỏ (2x2)',
            ),
            preview: SmallWidgetPreview(look: look, data: todayData),
          ),

          // Preview + Pin Widget 4x2
          _WidgetPreviewSection(
            title: 'Widget Vừa (4x2)',
            isDark: isDark,
            onPin: () => _pinWidget(
              context,
              WidgetService.androidMediumProvider,
              'Lịch Âm Vừa (4x2)',
            ),
            preview: MediumWidgetPreview(look: look, data: todayData),
          ),

          // Preview + Pin Widget 4x3
          _WidgetPreviewSection(
            title: 'Widget Lớn (4x3)',
            isDark: isDark,
            onPin: () => _pinWidget(
              context,
              WidgetService.androidLargeProvider,
              'Lịch Âm Lớn (4x3)',
            ),
            preview: LargeWidgetPreview(
              look: look,
              data: todayData,
              monthCells: monthCells,
              today: now,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 8),
            child: Text(
              'Bản xem trước dùng đúng dữ liệu hôm nay (sự kiện, công việc, ngày lễ, nghỉ bù) và đúng giao diện của widget ngoài màn hình chính. Widget tự cập nhật khi bạn thay đổi và tự sang ngày mới.',
              style: TextStyle(fontSize: 11.5, color: subColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget _styleChip(String label, String value, bool active, bool isDark,
      ValueChanged<String> onTap) {
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? AppThemeHelper.accentPurple
              : (isDark ? Colors.white10 : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active
                ? Colors.white
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }

  Widget _fontChip(String label, String value, bool active, bool isDark,
      ValueChanged<String> onTap) {
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? AppThemeHelper.accentPurple
              : (isDark ? Colors.white10 : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontFamily: AppThemeHelper.resolveFontFamily(value),
            fontWeight: FontWeight.w600,
            color: active
                ? Colors.white
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
      ),
    );
  }

  Widget _sizeChip(String label, String value, bool active, bool isDark) {
    return GestureDetector(
      onTap: () =>
          onUpdateWidgetStyle(widgetStyle.copyWith(fontScale: value)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: active
              ? AppThemeHelper.accentPurple
              : (isDark ? Colors.white10 : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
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

class _WidgetPreviewSection extends StatelessWidget {
  final String title;
  final Widget preview;
  final bool isDark;
  final VoidCallback onPin;

  const _WidgetPreviewSection({
    required this.title,
    required this.preview,
    required this.isDark,
    required this.onPin,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF1A1C24);
    return GlassCard(
      isDark: isDark,
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.5,
                    color: textColor,
                  ),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppThemeHelper.accentPurple,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                ),
                onPressed: onPin,
                child: const Text('Cài ra màn hình',
                    style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(child: preview),
        ],
      ),
    );
  }
}
