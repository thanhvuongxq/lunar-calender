import 'package:flutter/material.dart';
import '../models/calendar_models.dart';
import '../services/widget_service.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';

class ProfileTab extends StatelessWidget {
  final AppSettings settings;
  final ValueChanged<AppSettings> onUpdateSettings;
  final VoidCallback onOpenWallpaper;

  const ProfileTab({
    super.key,
    required this.settings,
    required this.onUpdateSettings,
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
              'Launcher của bạn không hỗ trợ ghim tự động. Hãy nhấn giữ màn hình chính → Widget → chọn "$label".',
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

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        children: [
          Text(
            'Cá nhân & Cài đặt',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 14),

          // Giao diện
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
          const SizedBox(height: 18),

          // Widget màn hình chính
          Text(
            'Widget màn hình chính Android',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Chọn kiểu widget bạn muốn thêm ra màn hình chính:',
            style: TextStyle(fontSize: 12.5, color: subColor),
          ),
          const SizedBox(height: 10),

          _WidgetOptionCard(
            title: 'Widget Nhỏ (2x2)',
            subtitle: 'Hiển thị ngày Dương lịch, Âm lịch & Can Chi hôm nay.',
            icon: Icons.crop_square_rounded,
            isDark: isDark,
            onPin: () => _pinWidget(
              context,
              WidgetService.androidSmallProvider,
              'Lịch Âm Nhỏ (2x2)',
            ),
          ),
          _WidgetOptionCard(
            title: 'Widget Vừa (4x2)',
            subtitle: 'Ngày Dương/Âm hôm nay + sự kiện hoặc ngày lễ nổi bật.',
            icon: Icons.view_agenda_outlined,
            isDark: isDark,
            onPin: () => _pinWidget(
              context,
              WidgetService.androidMediumProvider,
              'Lịch Âm Vừa (4x2)',
            ),
          ),
          _WidgetOptionCard(
            title: 'Widget Lớn (4x3)',
            subtitle: 'Hiển thị đầy đủ ngày Dương/Âm + tối đa 3 lịch trình/công việc.',
            icon: Icons.dashboard_outlined,
            isDark: isDark,
            onPin: () => _pinWidget(
              context,
              WidgetService.androidLargeProvider,
              'Lịch Âm Lớn (4x3)',
            ),
          ),
        ],
      ),
    );
  }
}

class _WidgetOptionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isDark;
  final VoidCallback onPin;

  const _WidgetOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isDark,
    required this.onPin,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : const Color(0xFF1A1C24);
    final subColor = isDark ? Colors.white60 : Colors.black54;

    return GlassCard(
      isDark: isDark,
      margin: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppThemeHelper.accentPurple.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppThemeHelper.accentPurple),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: textColor)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: subColor)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppThemeHelper.accentPurple,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onPressed: onPin,
            child: const Text('Cài', style: TextStyle(fontSize: 12.5)),
          ),
        ],
      ),
    );
  }
}
