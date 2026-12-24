import 'dart:math';

import 'vn_holidays.dart';

class LunarDate {
  final int day;
  final int month;
  final int year;
  final bool isLeap;

  const LunarDate(this.day, this.month, this.year, this.isLeap);

  String get shortLabel {
    if (day == 1) {
      return isLeap ? '$day/${month}N' : '$day/$month';
    }
    return '$day';
  }

  String get fullLabel =>
      '$day/$month${isLeap ? ' (nhuận)' : ''}/$year';
}

class LunarHelper {
  static int jdFromDate(int dd, int mm, int yy) {
    int a = (14 - mm) ~/ 12;
    int y = yy + 4800 - a;
    int m = mm + 12 * a - 3;
    int jd = dd +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
    if (jd < 2299161) {
      jd = dd + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - 32083;
    }
    return jd;
  }

  static int getNewMoonDay(int k, double timeZone) {
    double t = k / 1236.85;
    double t2 = t * t;
    double t3 = t2 * t;
    double dr = pi / 180;
    double jd1 =
        2415020.75933 + 29.53058868 * k + 0.0001178 * t2 - 0.000000155 * t3;
    jd1 = jd1 + 0.00033 * sin((166.56 + 132.87 * t - 0.009173 * t2) * dr);
    double m = 359.2242 + 29.10535608 * k - 0.0000333 * t2 - 0.00000347 * t3;
    double mpr = 306.0253 + 385.81691806 * k + 0.0107306 * t2 + 0.00001236 * t3;
    double f = 21.2964 + 390.67050646 * k - 0.0016528 * t2 - 0.00000239 * t3;
    double c1 = (0.1734 - 0.000393 * t) * sin(m * dr) + 0.0021 * sin(2 * dr * m);
    c1 = c1 - 0.4068 * sin(mpr * dr) + 0.0161 * sin(dr * 2 * mpr);
    c1 = c1 - 0.0004 * sin(dr * 3 * mpr);
    c1 = c1 + 0.0104 * sin(dr * 2 * f) - 0.0051 * sin(dr * (m + mpr));
    c1 = c1 - 0.0074 * sin(dr * (m - mpr)) + 0.0004 * sin(dr * (2 * f + m));
    c1 = c1 - 0.0004 * sin(dr * (2 * f - m)) - 0.0006 * sin(dr * (2 * f + mpr));
    c1 = c1 + 0.0010 * sin(dr * (2 * f - mpr)) + 0.0005 * sin(dr * (2 * mpr + m));
    double deltat = t < -11
        ? 0.001 +
            0.000839 * t +
            0.0002261 * t2 -
            0.00000845 * t3 -
            0.000000081 * t * t3
        : -0.000278 + 0.000265 * t + 0.000262 * t2;
    return (jd1 + c1 - deltat + 0.5 + timeZone / 24).floor();
  }

  static int getSunLongitude(int jdn, double timeZone) {
    double t = (jdn - 2451545.5 - timeZone / 24) / 36525;
    double t2 = t * t;
    double dr = pi / 180;
    double m =
        357.52910 + 35999.05030 * t - 0.0001559 * t2 - 0.00000048 * t * t2;
    double l0 = 280.46645 + 36000.76983 * t + 0.0003032 * t2;
    double dl = (1.914600 - 0.004817 * t - 0.000014 * t2) * sin(dr * m);
    dl = dl +
        (0.019993 - 0.000101 * t) * sin(dr * 2 * m) +
        0.000290 * sin(dr * 3 * m);
    double l = (l0 + dl) * dr;
    l = l - pi * 2 * (l / (pi * 2)).floor();
    return (l / pi * 6).floor();
  }

  static int getLunarMonth11(int yy, double timeZone) {
    int off = jdFromDate(31, 12, yy) - 2415021;
    int k = (off / 29.530588853).floor();
    int nm = getNewMoonDay(k, timeZone);
    if (getSunLongitude(nm, timeZone) >= 9) {
      nm = getNewMoonDay(k - 1, timeZone);
    }
    return nm;
  }

  static int getLeapMonthOffset(int a11, double timeZone) {
    int k = ((a11 - 2415021.076998695) / 29.530588853 + 0.5).floor();
    int last = 0;
    int i = 1;
    int arc = getSunLongitude(getNewMoonDay(k + i, timeZone), timeZone);
    do {
      last = arc;
      i++;
      arc = getSunLongitude(getNewMoonDay(k + i, timeZone), timeZone);
    } while (arc != last && i < 14);
    return i - 1;
  }

  static LunarDate solarToLunar(int dd, int mm, int yy,
      {double timeZone = 7.0}) {
    int dayNumber = jdFromDate(dd, mm, yy);
    int k = ((dayNumber - 2415021.076998695) / 29.530588853).floor();
    int monthStart = getNewMoonDay(k + 1, timeZone);
    if (monthStart > dayNumber) monthStart = getNewMoonDay(k, timeZone);
    int a11 = getLunarMonth11(yy, timeZone);
    int b11 = a11;
    int lunarYear;
    if (a11 >= monthStart) {
      lunarYear = yy;
      a11 = getLunarMonth11(yy - 1, timeZone);
    } else {
      lunarYear = yy + 1;
      b11 = getLunarMonth11(yy + 1, timeZone);
    }
    int lunarDay = dayNumber - monthStart + 1;
    int diff = ((monthStart - a11) / 29).floor();
    bool isLeap = false;
    int lunarMonth = diff + 11;
    if (b11 - a11 > 365) {
      int leapMonthDiff = getLeapMonthOffset(a11, timeZone);
      if (diff >= leapMonthDiff) {
        lunarMonth = diff + 10;
        if (diff == leapMonthDiff) isLeap = true;
      }
    }
    if (lunarMonth > 12) lunarMonth -= 12;
    if (lunarMonth >= 11 && diff < 4) lunarYear -= 1;
    return LunarDate(lunarDay, lunarMonth, lunarYear, isLeap);
  }

  /// Tên ngày lễ / ngày nghỉ của [solar]: kết hợp ngày lễ truyền thống với
  /// lịch nghỉ lễ, nghỉ bù, hoán đổi chính thức của Việt Nam ([VnHolidays]).
  static String? getLocalHoliday(DateTime solar, LunarDate lunar) {
    final traditional = getTraditionalHoliday(solar, lunar);
    final off = VnHolidays.dayOff(solar);
    if (off == null) return traditional;
    if (off.kind == DayOffKind.holiday) return traditional ?? off.name;
    return traditional != null ? '$traditional • ${off.name}' : off.name;
  }

  /// Ngày lễ / kỷ niệm truyền thống (không gồm nghỉ bù).
  static String? getTraditionalHoliday(DateTime solar, LunarDate lunar) {
    const solarHolidays = {
      '1/1': 'Tết Dương lịch',
      '14/2': 'Lễ Tình nhân',
      '8/3': 'Quốc tế Phụ nữ',
      '30/4': 'Giải phóng miền Nam',
      '1/5': 'Quốc tế Lao động',
      '1/6': 'Quốc tế Thiếu nhi',
      '27/7': 'Ngày Thương binh - Liệt sĩ',
      '2/9': 'Quốc khánh',
      '20/10': 'Phụ nữ Việt Nam',
      '20/11': 'Nhà giáo Việt Nam',
      '24/12': 'Đêm Giáng sinh',
      '25/12': 'Giáng sinh',
    };
    const lunarHolidays = {
      '1/1': 'Mùng 1 Tết Nguyên Đán',
      '2/1': 'Mùng 2 Tết Nguyên Đán',
      '3/1': 'Mùng 3 Tết Nguyên Đán',
      '15/1': 'Rằm tháng Giêng',
      '3/3': 'Tết Hàn Thực',
      '10/3': 'Giỗ Tổ Hùng Vương',
      '15/4': 'Lễ Phật Đản',
      '5/5': 'Tết Đoan Ngọ',
      '15/7': 'Lễ Vu Lan',
      '15/8': 'Tết Trung Thu',
      '23/12': 'Ông Công Ông Táo',
    };
    return solarHolidays['${solar.day}/${solar.month}'] ??
        (!lunar.isLeap ? lunarHolidays['${lunar.day}/${lunar.month}'] : null);
  }

  static String getCanChiYear(int lunarYear) {
    const can = [
      'Giáp', 'Ất', 'Bính', 'Đinh', 'Mậu',
      'Kỷ', 'Canh', 'Tân', 'Nhâm', 'Quý',
    ];
    const chi = [
      'Tý', 'Sửu', 'Dần', 'Mão', 'Thìn', 'Tỵ',
      'Ngọ', 'Mùi', 'Thân', 'Dậu', 'Tuất', 'Hợi',
    ];
    return '${can[(lunarYear + 6) % 10]} ${chi[(lunarYear + 8) % 12]}';
  }

  /// Tìm ngày Tết Nguyên Đán tiếp theo tính từ [from].
  static DateTime findNextTet(DateTime from) {
    final start = DateTime(from.year, from.month, from.day);
    for (int i = 0; i <= 400; i++) {
      final d = start.add(Duration(days: i));
      final lunar = solarToLunar(d.day, d.month, d.year);
      if (lunar.day == 1 && lunar.month == 1 && !lunar.isLeap) {
        return d;
      }
    }
    return start;
  }

  /// Danh sách ngày lễ sắp tới trong [daysAhead] ngày.
  static List<({DateTime date, LunarDate lunar, String name})>
      upcomingHolidays(DateTime from, {int daysAhead = 90}) {
    final start = DateTime(from.year, from.month, from.day);
    final list = <({DateTime date, LunarDate lunar, String name})>[];
    for (int i = 0; i <= daysAhead; i++) {
      final d = start.add(Duration(days: i));
      final lunar = solarToLunar(d.day, d.month, d.year);
      final h = getLocalHoliday(d, lunar);
      if (h != null) {
        list.add((date: d, lunar: lunar, name: h));
      }
    }
    return list;
  }
}
