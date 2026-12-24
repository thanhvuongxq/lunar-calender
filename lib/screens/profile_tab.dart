import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
import '../services/lunar_helper.dart';
import '../services/widget_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class ProfileTab extends StatelessWidget {
  final AppSettings settings;
  final WidgetStyleSettings widgetStyle;
  final ValueChanged<AppSettings> onUpdateSettings;
  final ValueChanged<WidgetStyleSettings> onUpdateWidgetStyle;
  final VoidCallback onOpenWallpaper;

  const ProfileTab({
    super.key,
    required this.settings,
    required this.widgetStyle,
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

  Color _widgetBgColor() {
    switch (widgetStyle.bgStyle) {
      case 'oled_black':
        return const Color(0xF208090E);
      case 'purple_night':
        return const Color(0xE820183B);
      case 'christmas_snow':
        return const Color(0xE8162238);
      case 'light_glass':
        return const Color(0xF2F5F4FA);
      default:
        return const Color(0xE6151B2E);
    }
  }

  double _fontScaleMultiplier() {
    switch (widgetStyle.fontScale) {
      case 'small':
        return 0.88;
      case 'large':
        return 1.14;
      default:
        return 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = settings.isDarkMode;
    final textColor = isDark ? Colors.white : const Color(0xFF1A1C24);
    final subColor = isDark ? Colors.white60 : Colors.black54;

    final now = DateTime.now();
    final lunar = LunarHelper.solarToLunar(now.day, now.month, now.year);
    final canChi = LunarHelper.getCanChiYear(lunar.year);

    final wBg = _widgetBgColor();
    final wText = widgetStyle.bgStyle == 'light_glass' &&
            widgetStyle.textColorValue == 0xFFFFFFFF
        ? const Color(0xFF1A1C24)
        : Color(widgetStyle.textColorValue);
    final wAccent = Color(widgetStyle.accentColorValue);
    final fScale = _fontScaleMultiplier();
    final wFontFamily = AppThemeHelper.resolveFontFamily(widgetStyle.fontFamily);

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
            preview: _snowDecoratedBox(
              wBg: wBg,
              snow: widgetStyle.snowEnabled,
              width: 176,
              child: Column(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: wText.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Hôm nay • ${now.day} Th${now.month}',
                      style: TextStyle(
                          fontSize: 10 * fScale,
                          color: wText,
                          fontFamily: wFontFamily),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${now.day}',
                    style: TextStyle(
                      fontSize: 34 * fScale,
                      fontWeight: FontWeight.bold,
                      color: wText,
                      fontFamily: wFontFamily,
                    ),
                  ),
                  Text(
                    '${lunar.day}/${lunar.month} Âm lịch',
                    style: TextStyle(
                      fontSize: 12 * fScale,
                      fontWeight: FontWeight.w600,
                      color: wAccent,
                      fontFamily: wFontFamily,
                    ),
                  ),
                  Text(
                    'Năm $canChi',
                    style: TextStyle(
                      fontSize: 10.5 * fScale,
                      color: wText.withValues(alpha: 0.65),
                      fontFamily: wFontFamily,
                    ),
                  ),
                ],
              ),
            ),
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
            preview: _snowDecoratedBox(
              wBg: wBg,
              snow: widgetStyle.snowEnabled,
              width: double.infinity,
              child: Row(
                children: [
                  Container(
                    width: 88,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: wText.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${now.day}',
                          style: TextStyle(
                            fontSize: 28 * fScale,
                            fontWeight: FontWeight.bold,
                            color: wText,
                            fontFamily: wFontFamily,
                          ),
                        ),
                        Text(
                          'Th${now.month}, ${now.year}',
                          style: TextStyle(
                              fontSize: 10 * fScale,
                              color: wText.withValues(alpha: 0.7),
                              fontFamily: wFontFamily),
                        ),
                        Text(
                          '${lunar.day}/${lunar.month} Âm',
                          style: TextStyle(
                            fontSize: 10.5 * fScale,
                            color: wAccent,
                            fontWeight: FontWeight.w600,
                            fontFamily: wFontFamily,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sự kiện tiếp theo',
                          style: TextStyle(
                            fontSize: 11 * fScale,
                            color: wText.withValues(alpha: 0.7),
                            fontFamily: wFontFamily,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _previewEventBar('09:00 Họp giao ban đầu tuần',
                            wAccent, wText, fScale, wFontFamily),
                        const SizedBox(height: 5),
                        _previewEventBar('14:00 Review dự án & UI',
                            const Color(0xFF29B6F6), wText, fScale, wFontFamily),
                      ],
                    ),
                  ),
                ],
              ),
            ),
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
            preview: _snowDecoratedBox(
              wBg: wBg,
              snow: widgetStyle.snowEnabled,
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${now.day}',
                        style: TextStyle(
                          fontSize: 28 * fScale,
                          fontWeight: FontWeight.bold,
                          color: wText,
                          fontFamily: wFontFamily,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tháng ${now.month}, ${now.year}',
                            style: TextStyle(
                                fontSize: 13 * fScale,
                                fontWeight: FontWeight.bold,
                                color: wText,
                                fontFamily: wFontFamily),
                          ),
                          Text(
                            '${lunar.day}/${lunar.month} Âm lịch • Năm $canChi',
                            style: TextStyle(
                                fontSize: 11 * fScale,
                                color: wAccent,
                                fontFamily: wFontFamily),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _previewEventBar('09:00 Họp giao ban đầu tuần', wAccent,
                      wText, fScale, wFontFamily),
                  const SizedBox(height: 5),
                  _previewEventBar('14:00 Review dự án & Thiết kế UI',
                      const Color(0xFF29B6F6), wText, fScale, wFontFamily),
                  const SizedBox(height: 5),
                  _previewEventBar('Việc cần làm hôm nay',
                      const Color(0xFFE066FF), wText, fScale, wFontFamily),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _snowDecoratedBox({
    required Color wBg,
    required bool snow,
    required double width,
    required Widget child,
  }) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: wBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: snow ? Colors.white.withValues(alpha: 0.45) : Colors.white24,
          width: snow ? 1.5 : 1,
        ),
      ),
      child: Stack(
        children: [
          Padding(padding: const EdgeInsets.all(14), child: child),
          if (snow) ...[
            const Positioned(
              top: 6,
              right: 10,
              child: Text('❄️', style: TextStyle(fontSize: 13)),
            ),
            const Positioned(
              bottom: 6,
              left: 10,
              child: Text('❄️', style: TextStyle(fontSize: 11)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _previewEventBar(String text, Color accent, Color textColor,
      double scale, String? fontFamily) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: textColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: accent, width: 3)),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            fontSize: 11 * scale, color: textColor, fontFamily: fontFamily),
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
