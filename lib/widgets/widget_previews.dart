import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/calendar_models.dart';
import '../services/widget_service.dart';
import '../theme/app_theme.dart';

/// Bản xem trước widget trong app — được dựng 1:1 theo layout XML + code Kotlin
/// của widget Android thật (cùng dữ liệu, cùng màu nền, cùng kích thước chữ,
/// cùng hình tuyết và lịch tháng mini), để những gì thấy trong app chính là
/// những gì hiển thị ngoài màn hình chính.
class WidgetLook {
  final WidgetStyleSettings style;
  const WidgetLook(this.style);

  bool get isLight => style.bgStyle == 'light_glass';

  /// Giống WidgetStyleHelper.bgRes() bên Kotlin.
  bool get christmasBg =>
      style.bgStyle == 'christmas_snow' ||
      (style.snowEnabled && style.bgStyle == 'glass_dark');

  Color get text {
    final v = style.textColorValue & 0xFFFFFFFF;
    if (isLight && v == 0xFFFFFFFF) return const Color(0xFF1A1C24);
    return Color(v);
  }

  Color textA(int alpha) => text.withAlpha(alpha);

  Color get accent => Color(style.accentColorValue);

  double get scale {
    switch (style.fontScale) {
      case 'small':
        return 0.88;
      case 'large':
        return 1.14;
      default:
        return 1.0;
    }
  }

  String? get fontFamily => AppThemeHelper.resolveFontFamily(style.fontFamily);

  TextStyle ts(double sp, Color color,
          {bool bold = false, bool italic = false}) =>
      TextStyle(
        fontSize: sp * scale,
        color: color,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        fontFamily: fontFamily,
        height: 1.15,
      );

  /// Màu nền khớp với các drawable widget_bg*.xml (gradient angle=135 → BR→TL).
  BoxDecoration get background {
    Gradient? gradient;
    Color? solid;
    Color stroke = const Color(0x33FFFFFF);
    double strokeW = 1;
    if (christmasBg) {
      gradient = const LinearGradient(
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
        colors: [Color(0xEB121E36), Color(0xEB1A2844), Color(0xEB243554)],
      );
      stroke = const Color(0x80E8F4FF);
      strokeW = 1.5;
    } else {
      switch (style.bgStyle) {
        case 'oled_black':
          solid = const Color(0xF208090E);
          stroke = const Color(0x26FFFFFF);
          break;
        case 'purple_night':
          gradient = const LinearGradient(
            begin: Alignment.bottomRight,
            end: Alignment.topLeft,
            colors: [Color(0xEB1D1538), Color(0xEB2D2054)],
          );
          break;
        case 'light_glass':
          solid = const Color(0xF2F5F4FA);
          stroke = const Color(0x1A000000);
          break;
        default:
          gradient = const LinearGradient(
            begin: Alignment.bottomRight,
            end: Alignment.topLeft,
            colors: [Color(0xE612172A), Color(0xE61E2642)],
          );
      }
    }
    return BoxDecoration(
      color: solid,
      gradient: gradient,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: stroke, width: strokeW),
    );
  }

  /// widget_inner_card(.xml / _light.xml)
  BoxDecoration get innerCard => BoxDecoration(
        color: isLight ? const Color(0x0F000000) : const Color(0x1CFFFFFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isLight ? const Color(0x1A000000) : const Color(0x2EFFFFFF)),
      );

  /// widget_pill_bg(.xml / _light.xml)
  BoxDecoration get pill => BoxDecoration(
        color: isLight ? const Color(0x14000000) : const Color(0x24FFFFFF),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: isLight ? const Color(0x1F000000) : const Color(0x28FFFFFF)),
      );
}

const Color kBar2 = Color(0xFF29B6F6);
const Color kTime2 = Color(0xFF4FC3F7);
const Color kBar3 = Color(0xFFE066FF);
const Color kTime3 = Color(0xFFE080FF);

class _WidgetFrame extends StatelessWidget {
  final WidgetLook look;
  final double width;
  final double height;
  final EdgeInsets padding;
  final Widget child;

  const _WidgetFrame({
    required this.look,
    required this.width,
    required this.height,
    required this.padding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: look.background,
      child: Stack(
        children: [
          if (look.style.snowEnabled)
            Positioned.fill(
              child: CustomPaint(painter: WidgetSnowPainter()),
            ),
          Positioned.fill(child: Padding(padding: padding, child: child)),
        ],
      ),
    );
  }
}

Widget _eventCard({
  required WidgetLook look,
  required Color bar,
  required Color timeColor,
  required String time,
  required String title,
  required Color titleColor,
  required double timeSp,
  required double titleSp,
  required double gap,
}) {
  return Container(
    padding: const EdgeInsets.all(6),
    decoration: look.innerCard,
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(width: 3, color: bar),
          SizedBox(width: gap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: look.ts(timeSp, timeColor, bold: true)),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: look.ts(titleSp, titleColor, bold: true)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// layout/widget_small.xml
class SmallWidgetPreview extends StatelessWidget {
  final WidgetLook look;
  final WidgetDayData data;
  const SmallWidgetPreview({super.key, required this.look, required this.data});

  @override
  Widget build(BuildContext context) {
    return _WidgetFrame(
      look: look,
      width: 168,
      height: 168,
      padding: const EdgeInsets.all(11),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: look.pill,
            child: Text(data.weekdayShort,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: look.ts(10.5, look.text, bold: true)),
          ),
          const SizedBox(height: 2),
          Text(data.solarDay, style: look.ts(34, look.text, bold: true)),
          Text(data.lunarDateShort,
              maxLines: 1,
              style: look.ts(11.5, look.accent, bold: true)),
          Text(data.lunarCanChi,
              maxLines: 1,
              style: look.ts(10, look.textA(0xB8), italic: true)),
          const SizedBox(height: 6),
          Container(height: 1, color: look.textA(0x26)),
          const SizedBox(height: 5),
          SizedBox(
            width: double.infinity,
            child: Text(data.nextHeader,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: look.ts(9.5, look.textA(0xCC))),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: look.pill,
            child: Text('• ${data.ev1Short}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: look.ts(10.5, look.text)),
          ),
        ],
      ),
    );
  }
}

/// layout/widget_medium.xml
class MediumWidgetPreview extends StatelessWidget {
  final WidgetLook look;
  final WidgetDayData data;
  const MediumWidgetPreview(
      {super.key, required this.look, required this.data});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = math.min(c.maxWidth, 350.0);
      return _WidgetFrame(
        look: look,
        width: w,
        height: 168,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(
              width: 106,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 92,
                    height: 84,
                    decoration: look.innerCard,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text('‹',
                                  style:
                                      look.ts(15, look.textA(0xB8), bold: true)),
                            ),
                            Expanded(
                              child: Text(data.weekdayName,
                                  maxLines: 1,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: look.ts(10.5, look.textA(0xE0),
                                      bold: true)),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: Text('›',
                                  style:
                                      look.ts(15, look.textA(0xB8), bold: true)),
                            ),
                          ],
                        ),
                        Text(data.solarDay,
                            style: look.ts(32, look.text, bold: true)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(data.monthYear,
                      maxLines: 1,
                      style: look.ts(11, look.text, bold: true)),
                  Text(data.lunarCanChiShort,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: look.ts(9.5, look.accent)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(data.nextHeader,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: look.ts(12, look.text, bold: true)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        child: Text('📅', style: look.ts(12, look.textA(0xCC))),
                      ),
                      const SizedBox(width: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 1),
                        decoration: look.pill,
                        child:
                            Text('+', style: look.ts(13, look.text, bold: true)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  _eventCard(
                    look: look,
                    bar: look.accent,
                    timeColor: look.accent,
                    time: data.ev1Time,
                    title: data.ev1Title,
                    titleColor: look.text,
                    timeSp: 10,
                    titleSp: 11.5,
                    gap: 7,
                  ),
                  const SizedBox(height: 4),
                  _eventCard(
                    look: look,
                    bar: kBar2,
                    timeColor: kTime2,
                    time: data.ev2Time,
                    title: data.ev2Title,
                    titleColor: look.textA(0xE0),
                    timeSp: 10,
                    titleSp: 11.5,
                    gap: 7,
                  ),
                  const SizedBox(height: 4),
                  Text(data.extra,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: look.ts(10, look.textA(0x99))),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

/// layout/widget_large.xml
class LargeWidgetPreview extends StatelessWidget {
  final WidgetLook look;
  final WidgetDayData data;
  final List<WidgetMonthCell> monthCells;
  final DateTime today;

  const LargeWidgetPreview({
    super.key,
    required this.look,
    required this.data,
    required this.monthCells,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = math.min(c.maxWidth, 350.0);
      return _WidgetFrame(
        look: look,
        width: w,
        height: 252,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    flex: 108,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(data.monthYear,
                            maxLines: 1,
                            style: look.ts(12.5, look.text, bold: true)),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: SizedBox(
                                width: MiniCalendarPainter.w,
                                height: MiniCalendarPainter.h,
                                child: CustomPaint(
                                  painter: MiniCalendarPainter(
                                    today: today,
                                    cells: monthCells,
                                    textColor: look.text,
                                    fontFamily: look.fontFamily,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 100,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(data.todayShortHeader,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: look.ts(11, look.accent, bold: true)),
                        const SizedBox(height: 5),
                        _eventCard(
                          look: look,
                          bar: look.accent,
                          timeColor: look.accent,
                          time: data.ev1Time,
                          title: data.ev1Title,
                          titleColor: look.text,
                          timeSp: 9.5,
                          titleSp: 11,
                          gap: 6,
                        ),
                        const SizedBox(height: 4),
                        _eventCard(
                          look: look,
                          bar: kBar2,
                          timeColor: kTime2,
                          time: data.ev2Time,
                          title: data.ev2Title,
                          titleColor: look.textA(0xE0),
                          timeSp: 9.5,
                          titleSp: 11,
                          gap: 6,
                        ),
                        const SizedBox(height: 4),
                        _eventCard(
                          look: look,
                          bar: kBar3,
                          timeColor: kTime3,
                          time: data.ev3Time,
                          title: data.ev3Title,
                          titleColor: look.textA(0xC0),
                          timeSp: 9.5,
                          titleSp: 11,
                          gap: 6,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: look.pill,
                  child:
                      Text('+ Thêm sự kiện', style: look.ts(10.5, look.text)),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: look.pill,
                  child: Text('📅  ≡', style: look.ts(10.5, look.textA(0xE0))),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

/// Bản sao 1:1 của WidgetStyleHelper.drawSnow() bên Kotlin (đơn vị dp).
class WidgetSnowPainter extends CustomPainter {
  static const List<List<double>> flakes = [
    [0.12, 0.30, 1.6],
    [0.86, 0.26, 2.0],
    [0.24, 0.74, 1.4],
    [0.70, 0.62, 1.7],
    [0.50, 0.20, 1.3],
    [0.93, 0.50, 1.2],
    [0.06, 0.56, 1.2],
    [0.38, 0.88, 1.0],
    [0.62, 0.40, 1.0],
  ];
  static const List<List<double>> stars = [
    [0.90, 0.17, 5.0],
    [0.08, 0.38, 4.0],
    [0.78, 0.82, 4.5],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final snow = Paint()
      ..color = const Color.fromARGB(215, 240, 248, 255)
      ..isAntiAlias = true;
    final glow = Paint()
      ..color = const Color.fromARGB(95, 255, 230, 160)
      ..isAntiAlias = true;
    final starPaint = Paint()
      ..color = const Color.fromARGB(200, 240, 248, 255)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // Lớp tuyết phủ trên đỉnh widget
    final n = math.max(4, (w / 34).floor());
    final seg = w / n;
    final top = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, 7);
    for (int i = n - 1; i >= 0; i--) {
      final x0 = seg * (i + 1);
      final x1 = seg * i;
      top.quadraticBezierTo((x0 + x1) / 2, i.isEven ? 16 : 13, x1, 7);
    }
    top.close();
    canvas.drawPath(top, snow);

    // Đụn tuyết góc dưới phải & dưới trái
    final br = Path()
      ..moveTo(w * 0.55, h)
      ..quadraticBezierTo(w * 0.72, h - 11, w * 0.86, h - 12)
      ..quadraticBezierTo(w * 0.95, h - 13, w, h - 17)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(br, snow);
    final bl = Path()
      ..moveTo(0, h - 9)
      ..quadraticBezierTo(w * 0.14, h - 13, w * 0.3, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(bl, snow);

    for (final f in flakes) {
      final cx = w * f[0];
      final cy = h * f[1];
      canvas.drawCircle(Offset(cx, cy), f[2] * 2.2, glow);
      canvas.drawCircle(Offset(cx, cy), f[2], snow);
    }
    for (final s in stars) {
      final cx = w * s[0];
      final cy = h * s[1];
      final r = s[2];
      for (int k = 0; k < 3; k++) {
        final a = math.pi / 3 * k + math.pi / 2;
        final dx = math.cos(a) * r;
        final dy = math.sin(a) * r;
        canvas.drawLine(Offset(cx - dx, cy - dy), Offset(cx + dx, cy + dy),
            starPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bản sao 1:1 của WidgetStyleHelper.createMiniCalendarBitmap() bên Kotlin.
class MiniCalendarPainter extends CustomPainter {
  static const double w = 390;
  static const double h = 340;

  final DateTime today;
  final List<WidgetMonthCell> cells;
  final Color textColor;
  final String? fontFamily;

  MiniCalendarPainter({
    required this.today,
    required this.cells,
    required this.textColor,
    required this.fontFamily,
  });

  void _text(Canvas canvas, String s, double cx, double baselineY,
      double size, Color color, bool bold) {
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          fontFamily: fontFamily,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    tp.paint(canvas, Offset(cx - tp.width / 2, baselineY - baseline));
  }

  @override
  void paint(Canvas canvas, Size size) {
    const red = Color(0xFFEF7A7A);
    const gold = Color(0xFFE0A94E);
    final first = DateTime(today.year, today.month, 1);
    final startOffset = first.weekday - 1;
    final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
    final rows = (startOffset + daysInMonth + 6) ~/ 7;

    const colW = w / 7;
    const headers = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    for (int i = 0; i < 7; i++) {
      _text(canvas, headers[i], colW * i + colW / 2, 22, 20,
          i == 6 ? red.withAlpha(200) : textColor.withAlpha(180), true);
    }

    const startY = 34.0;
    final rowH = (h - startY) / rows;
    final todayBg = Paint()..color = const Color(0xFF7C5CFC);
    final offBg = Paint()..color = const Color(0x33EF5350);
    final goldBorder = Paint()
      ..color = const Color(0xCCE0A94E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final makeupDot = Paint()..color = const Color(0xFF29B6F6);

    for (int d = 1; d <= daysInMonth; d++) {
      final idx = startOffset + d - 1;
      final r = idx ~/ 7;
      final c = idx % 7;
      final cx = colW * c + colW / 2;
      final cy = startY + rowH * r + rowH / 2;
      final cell = d - 1 < cells.length ? cells[d - 1] : null;
      final flag = cell?.flag ?? 0;
      final isToday = d == today.day;

      final box = RRect.fromRectAndRadius(
        Rect.fromLTRB(cx - 22, cy - 22, cx + 22, cy + 22),
        const Radius.circular(10),
      );
      if (isToday) {
        canvas.drawRRect(box, todayBg);
      } else if (flag == 2) {
        canvas.drawRRect(box, offBg);
      } else if (flag == 1) {
        canvas.drawRRect(box, goldBorder);
      }
      if (flag == 3 && !isToday) {
        canvas.drawCircle(Offset(cx + 17, cy - 17), 3.5, makeupDot);
      }

      final dayColor = isToday
          ? textColor
          : ((c == 6 || flag == 2) ? red : textColor);
      _text(canvas, '$d', cx, cy - 1, 21, dayColor, true);
      final label = cell?.lunarLabel ?? '';
      if (label.isNotEmpty) {
        final lc = isToday
            ? textColor.withAlpha(165)
            : (flag == 2
                ? red
                : (flag == 1 ? gold : textColor.withAlpha(165)));
        _text(canvas, label, cx, cy + 16, 13.5, lc, false);
      }
    }
  }

  @override
  bool shouldRepaint(covariant MiniCalendarPainter old) =>
      old.today != today ||
      old.textColor != textColor ||
      old.fontFamily != fontFamily ||
      old.cells != cells;
}
