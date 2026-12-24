import 'dart:convert';
import 'package:http/http.dart' as http;

/// Gọi API miễn phí Nager.Date (không cần API key) để lấy ngày nghỉ lễ Việt Nam (VN).
/// Nếu mất mạng hoặc lỗi API, trả về null để lần sau có mạng sẽ thử lại.
class HolidayApi {
  static Future<Map<String, String>?> fetchPublicHolidays(int year) async {
    final uri = Uri.parse('https://date.nager.at/api/v3/PublicHolidays/$year/VN');
    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 6));
      if (response.statusCode == 200) {
        final Map<String, String> result = {};
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        for (final item in data) {
          final dateStr = item['date'] as String?;
          final localName = item['localName'] as String?;
          final name = item['name'] as String?;
          if (dateStr != null && (localName != null || name != null)) {
            result[dateStr] = localName ?? name!;
          }
        }
        return result;
      }
    } catch (_) {
      // Mất mạng hoặc timeout -> trả về null để có thể retry sau
    }
    return null;
  }
}
