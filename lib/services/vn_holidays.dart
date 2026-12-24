import 'lunar_helper.dart';

/// Loại ngày nghỉ chính thức tại Việt Nam.
enum DayOffKind {
  /// Ngày nghỉ lễ, Tết theo Điều 112 Bộ luật Lao động 2019 (và Ngày Văn hóa VN 24/11).
  holiday,

  /// Nghỉ bù do ngày lễ trùng vào ngày nghỉ hằng tuần (thứ Bảy/Chủ nhật).
  compensatory,

  /// Nghỉ do hoán đổi ngày làm việc (phải đi làm bù vào một ngày thứ Bảy khác).
  swapped,
}

class DayOffInfo {
  final String name;
  final DayOffKind kind;

  const DayOffInfo(this.name, this.kind);

  /// Nhãn ngắn gọn để hiển thị (badge / widget).
  String get tag {
    switch (kind) {
      case DayOffKind.holiday:
        return 'Nghỉ lễ';
      case DayOffKind.compensatory:
        return 'Nghỉ bù';
      case DayOffKind.swapped:
        return 'Nghỉ hoán đổi';
    }
  }
}

class _YearData {
  final Map<String, DayOffInfo> daysOff;
  final Map<String, String> makeupWorkdays;
  const _YearData(this.daysOff, this.makeupWorkdays);
}

typedef _Off = (String iso, String name, DayOffKind kind);

/// Lịch nghỉ lễ, nghỉ bù, hoán đổi ngày làm việc theo quy định Việt Nam
/// (áp dụng cho cán bộ, công chức, viên chức và người lao động nghỉ T7 + CN).
///
/// - Các năm có thông báo chính thức của Chính phủ / Bộ Nội vụ được khai báo
///   cứng trong [_official] (chính xác tuyệt đối, chạy offline).
/// - Các năm khác được tính tự động theo Bộ luật Lao động 2019:
///   Tết DL, Tết Âm (5 ngày: ngày cuối năm Âm + mùng 1→4), Giỗ Tổ 10/3 ÂL,
///   30/4, 1/5, 2/9 + 1 ngày liền kề, Ngày Văn hóa VN 24/11 (từ 2026);
///   ngày lễ rơi vào T7/CN được nghỉ bù vào ngày làm việc kế tiếp.
class VnHolidays {
  static final Map<int, _YearData> _cache = {};

  static const _h = DayOffKind.holiday;
  static const _c = DayOffKind.compensatory;
  static const _s = DayOffKind.swapped;

  static const String _tet = 'Nghỉ Tết Nguyên Đán';
  static const String _gioTo = 'Giỗ Tổ Hùng Vương';
  static const String _thuongBinh = 'Ngày Tổ quốc tri ân (Thương binh - Liệt sĩ)';
  static const String _vanHoa = 'Ngày Văn hóa Việt Nam';

  /// Lịch nghỉ chính thức đã được công bố.
  static const Map<int, List<_Off>> _official = {
    2025: [
      ('2025-01-01', 'Tết Dương lịch', _h),
      ('2025-01-27', 'Nghỉ Tết (hoán đổi, làm bù T7 8/2)', _s),
      ('2025-01-28', _tet, _h),
      ('2025-01-29', _tet, _h),
      ('2025-01-30', _tet, _h),
      ('2025-01-31', _tet, _h),
      ('2025-02-01', _tet, _h),
      ('2025-04-07', _gioTo, _h),
      ('2025-04-30', 'Giải phóng miền Nam', _h),
      ('2025-05-01', 'Quốc tế Lao động', _h),
      ('2025-05-02', 'Nghỉ lễ (hoán đổi, làm bù T7 26/4)', _s),
      ('2025-09-01', 'Nghỉ lễ Quốc khánh', _h),
      ('2025-09-02', 'Quốc khánh', _h),
    ],
    2026: [
      ('2026-01-01', 'Tết Dương lịch', _h),
      ('2026-01-02', 'Nghỉ Tết Dương lịch (hoán đổi, làm bù T7 10/1)', _s),
      ('2026-02-16', _tet, _h),
      ('2026-02-17', _tet, _h),
      ('2026-02-18', _tet, _h),
      ('2026-02-19', _tet, _h),
      ('2026-02-20', _tet, _h),
      ('2026-04-26', _gioTo, _h),
      ('2026-04-27', 'Nghỉ bù Giỗ Tổ Hùng Vương', _c),
      ('2026-04-30', 'Giải phóng miền Nam', _h),
      ('2026-05-01', 'Quốc tế Lao động', _h),
      ('2026-08-31', 'Nghỉ lễ Quốc khánh (hoán đổi, làm bù T7 22/8)', _s),
      ('2026-09-01', 'Nghỉ lễ Quốc khánh', _h),
      ('2026-09-02', 'Quốc khánh', _h),
      ('2026-11-24', _vanHoa, _h),
    ],
    2027: [
      ('2027-01-01', 'Tết Dương lịch', _h),
      ('2027-02-04', _tet, _h),
      ('2027-02-05', _tet, _h),
      ('2027-02-06', _tet, _h),
      ('2027-02-07', _tet, _h),
      ('2027-02-08', _tet, _h),
      ('2027-02-09', 'Nghỉ bù Tết Nguyên Đán', _c),
      ('2027-02-10', 'Nghỉ bù Tết Nguyên Đán', _c),
      ('2027-04-16', _gioTo, _h),
      ('2027-04-30', 'Giải phóng miền Nam', _h),
      ('2027-05-01', 'Quốc tế Lao động', _h),
      ('2027-05-03', 'Nghỉ bù Quốc tế Lao động', _c),
      ('2027-07-27', _thuongBinh, _h),
      ('2027-09-02', 'Quốc khánh', _h),
      ('2027-09-03', 'Nghỉ lễ Quốc khánh', _h),
      ('2027-11-24', _vanHoa, _h),
    ],
  };

  /// Các ngày thứ Bảy phải đi làm bù (do hoán đổi ngày làm việc).
  static const Map<int, Map<String, String>> _officialMakeup = {
    2025: {
      '2025-02-08': 'Đi làm bù cho thứ Hai 27/1 (nghỉ Tết)',
      '2025-04-26': 'Đi làm bù cho thứ Sáu 2/5 (nghỉ lễ 30/4 - 1/5)',
    },
    2026: {
      '2026-01-10': 'Đi làm bù cho thứ Sáu 2/1 (nghỉ Tết Dương lịch)',
      '2026-08-22': 'Đi làm bù cho thứ Hai 31/8 (nghỉ lễ Quốc khánh)',
    },
  };

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static bool hasOfficialSchedule(int year) => _official.containsKey(year);

  /// Thông tin ngày nghỉ (lễ / bù / hoán đổi) của [date], null nếu đi làm bình thường.
  static DayOffInfo? dayOff(DateTime date) =>
      _year(date.year).daysOff[_iso(date)];

  /// Mô tả nếu [date] là ngày thứ Bảy phải đi làm bù.
  static String? makeupWorkday(DateTime date) =>
      _year(date.year).makeupWorkdays[_iso(date)];

  static Map<String, DayOffInfo> daysOffOfYear(int year) =>
      Map.unmodifiable(_year(year).daysOff);

  static _YearData _year(int year) {
    return _cache.putIfAbsent(year, () {
      final official = _official[year];
      if (official != null) {
        return _YearData(
          {for (final o in official) o.$1: DayOffInfo(o.$2, o.$3)},
          Map.of(_officialMakeup[year] ?? const {}),
        );
      }
      return _YearData(_computeByLaw(year), const {});
    });
  }

  static bool _isWeekend(DateTime d) =>
      d.weekday == DateTime.saturday || d.weekday == DateTime.sunday;

  /// Tính lịch nghỉ theo Bộ luật Lao động 2019 khi chưa có thông báo chính thức.
  static Map<String, DayOffInfo> _computeByLaw(int year) {
    final holidays = <DateTime, String>{};

    holidays[DateTime(year, 1, 1)] = 'Tết Dương lịch';

    // Tết Nguyên Đán: ngày cuối năm Âm lịch + mùng 1 → mùng 4.
    final tet = LunarHelper.findNextTet(DateTime(year, 1, 10));
    if (tet.year == year) {
      for (int i = -1; i <= 3; i++) {
        holidays[DateTime(tet.year, tet.month, tet.day + i)] = _tet;
      }
    }

    // Giỗ Tổ Hùng Vương 10/3 Âm lịch.
    final gioTo = _findLunarDate(year, 10, 3);
    if (gioTo != null) holidays[gioTo] = _gioTo;

    holidays[DateTime(year, 4, 30)] = 'Giải phóng miền Nam';
    holidays[DateTime(year, 5, 1)] = 'Quốc tế Lao động';

    // Quốc khánh 2/9 + 1 ngày liền kề (chọn sao cho nối liền cuối tuần).
    final national = DateTime(year, 9, 2);
    holidays[national] = 'Quốc khánh';
    final adjacentAfter = national.weekday == DateTime.monday ||
        national.weekday == DateTime.thursday ||
        national.weekday == DateTime.sunday;
    holidays[DateTime(year, 9, adjacentAfter ? 3 : 1)] = 'Nghỉ lễ Quốc khánh';

    if (year >= 2027) holidays[DateTime(year, 7, 27)] = _thuongBinh;
    if (year >= 2026) holidays[DateTime(year, 11, 24)] = _vanHoa;

    final result = <String, DayOffInfo>{
      for (final e in holidays.entries) _iso(e.key): DayOffInfo(e.value, _h),
    };

    // Nghỉ bù: ngày lễ trùng T7/CN được bù vào ngày làm việc kế tiếp.
    final sorted = holidays.keys.toList()..sort();
    for (final d in sorted) {
      if (!_isWeekend(d)) continue;
      var next = d.add(const Duration(days: 1));
      while (_isWeekend(next) || result.containsKey(_iso(next))) {
        next = next.add(const Duration(days: 1));
      }
      final base = holidays[d]!.replaceFirst('Nghỉ ', '');
      result[_iso(next)] = DayOffInfo(
        'Nghỉ bù ${base[0].toUpperCase()}${base.substring(1)}',
        _c,
      );
    }
    return result;
  }

  static DateTime? _findLunarDate(int year, int lunarDay, int lunarMonth) {
    for (var d = DateTime(year, 1, 1);
        d.year == year;
        d = DateTime(d.year, d.month, d.day + 1)) {
      final l = LunarHelper.solarToLunar(d.day, d.month, d.year);
      if (l.day == lunarDay && l.month == lunarMonth && !l.isLeap) return d;
    }
    return null;
  }
}
