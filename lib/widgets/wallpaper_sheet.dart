import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../models/calendar_models.dart';
import '../theme/app_theme.dart';

Future<void> showWallpaperPickerSheet({
  required BuildContext context,
  required AppSettings settings,
  required ValueChanged<AppSettings> onChanged,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: settings.isDarkMode ? const Color(0xFF15192B) : Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      final textColor = settings.isDarkMode ? Colors.white : Colors.black87;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Giao diện & Hình nền',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ModeChoiceChip(
                      label: 'Dark Glass',
                      icon: Icons.dark_mode_rounded,
                      selected: settings.isDarkMode,
                      isDark: settings.isDarkMode,
                      onTap: () {
                        onChanged(settings.copyWith(isDarkMode: true));
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _ModeChoiceChip(
                      label: 'Light Mode',
                      icon: Icons.light_mode_rounded,
                      selected: !settings.isDarkMode,
                      isDark: settings.isDarkMode,
                      onTap: () {
                        onChanged(settings.copyWith(isDarkMode: false));
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'Chọn nền (Dark Mode)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 84,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    ...AppThemeHelper.presets.map((preset) {
                      final selected = settings.isDarkMode &&
                          settings.wallpaperPreset == preset.id;
                      return GestureDetector(
                        onTap: () {
                          onChanged(settings.copyWith(
                            isDarkMode: true,
                            wallpaperPreset: preset.id,
                          ));
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          width: 78,
                          margin: const EdgeInsets.only(right: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: preset.gradientColors,
                            ),
                            border: Border.all(
                              color: selected
                                  ? AppThemeHelper.accentPurple
                                  : Colors.white24,
                              width: selected ? 2.5 : 1,
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Text(
                                preset.name.split(' ').take(2).join(' '),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                    GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final picked = await picker.pickImage(
                          source: ImageSource.gallery,
                          imageQuality: 85,
                        );
                        if (picked != null) {
                          final dir = await getApplicationDocumentsDirectory();
                          final target = File('${dir.path}/custom_bg.jpg');
                          await File(picked.path).copy(target.path);
                          onChanged(settings.copyWith(
                            isDarkMode: true,
                            wallpaperPreset: 'custom',
                            customWallpaperPath: target.path,
                          ));
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                      child: Container(
                        width: 84,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          color: AppThemeHelper.accentPurple.withValues(alpha: 0.18),
                          border: Border.all(
                            color: settings.wallpaperPreset == 'custom'
                                ? AppThemeHelper.accentPurple
                                : AppThemeHelper.accentPurple.withValues(alpha: 0.5),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.add_photo_alternate_rounded,
                              color: AppThemeHelper.accentPurple,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Từ thư viện',
                              style: TextStyle(
                                fontSize: 11,
                                color: textColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ModeChoiceChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _ModeChoiceChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? AppThemeHelper.accentPurple
              : (isDark ? Colors.white10 : Colors.grey.shade100),
          border: Border.all(
            color: selected
                ? AppThemeHelper.accentPurple
                : (isDark ? Colors.white24 : Colors.grey.shade300),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? Colors.white
                  : (isDark ? Colors.white70 : Colors.black87),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
