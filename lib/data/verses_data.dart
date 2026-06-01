import 'package:flutter/foundation.dart';
import '../models/verse.dart';
import 'quran_data_source.dart';

class VersesData {
  static final QuranDataSource _dataSource = QuranDataSource();

  // Get verses for a specific surah from local JSON file
  static Future<List<Verse>> getVersesForSurah(int surahId) async {
    debugPrint('Fetching verses for surah $surahId...');

    try {
      final verses = await _dataSource.getVersesForSurah(surahId);
      debugPrint('Got ${verses.length} verses from local data for surah $surahId');
      return verses;
    } catch (e) {
      debugPrint('Error fetching verses: $e');
      return [];
    }
  }
}
