import 'dart:convert';
import 'package:http/http.dart' as http;

class QuranApiService {
  static const String baseUrl = 'https://api.quran.com/api/v4';

  /// Get verses for a specific surah
  static Future<List<Map<String, dynamic>>> getVerses(int surahId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/quran/verses/uthmani?chapter_number=$surahId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final verses = data['verses'];
        if (verses == null) {
          return [];
        }
        return (verses as List)
            .map((v) => Map<String, dynamic>.from(v as Map))
            .toList();
      } else {
        throw Exception('Failed to load verses');
      }
    } catch (e) {
      throw Exception('Error fetching verses: $e');
    }
  }
}
