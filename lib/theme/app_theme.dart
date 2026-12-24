import 'dart:io';
import 'package:flutter/material.dart';
import '../models/calendar_models.dart';

class WallpaperPreset {
  final String id;
  final String name;
  final List<Color> gradientColors;

  const WallpaperPreset({
    required this.id,
    required this.name,
    required this.gradientColors,
  });
}

class AppThemeHelper {
  static const List<WallpaperPreset> presets = [
    WallpaperPreset(
      id: 'starry_night',
      name: 'Núi đêm sao',
      gradientColors: [
        Color(0xFF0B1021),
        Color(0xFF17203A),
        Color(0xFF1F2A44),
        Color(0xFF0D1321),
      ],
    ),
    WallpaperPreset(
      id: 'aurora',
      name: 'Cực quang tím',
      gradientColors: [
        Color(0xFF0F0C29),
        Color(0xFF302B63),
        Color(0xFF24243E),
        Color(0xFF0E1120),
      ],
    ),
    WallpaperPreset(
      id: 'midnight_blue',
      name: 'Biển đêm sâu',
      gradientColors: [
        Color(0xFF07131D),
        Color(0xFF0D2538),
        Color(0xFF143A52),
        Color(0xFF08141E),
      ],
    ),
    WallpaperPreset(
      id: 'minimal_dark',
      name: 'Đen tối giản',
      gradientColors: [
        Color(0xFF09090D),
        Color(0xFF121218),
        Color(0xFF0E0E13),
      ],
    ),
  ];

  static const Color accentPurple = Color(0xFF7C5CFC);
  static const Color accentGold = Color(0xFFE0A94E);

  static String? resolveFontFamily(String key) {
    switch (key) {
      case 'serif':
        return 'serif';
      case 'monospace':
        return 'monospace';
      case 'cursive':
        return 'cursive';
      default:
        return null;
    }
  }

  static Widget buildBackground(AppSettings settings) {
    if (!settings.isDarkMode) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6F5FA), Color(0xFFEEEBF7)],
          ),
        ),
      );
    }

    if (settings.wallpaperPreset == 'custom' &&
        settings.customWallpaperPath != null &&
        File(settings.customWallpaperPath!).existsSync()) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.file(
            File(settings.customWallpaperPath!),
            key: ValueKey(settings.customWallpaperPath),
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black.withValues(alpha: 0.38)),
        ],
      );
    }

    if (settings.wallpaperPreset == 'starry_night') {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/bg_starry_mountain.jpg',
            fit: BoxFit.cover,
          ),
          Container(color: const Color(0xFF0B1021).withValues(alpha: 0.25)),
        ],
      );
    }

    final preset = presets.firstWhere(
      (p) => p.id == settings.wallpaperPreset,
      orElse: () => presets.first,
    );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: preset.gradientColors,
        ),
      ),
    );
  }
}
