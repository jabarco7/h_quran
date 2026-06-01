import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/surah.dart';
import '../models/verse.dart';

/// Repository for reading Quran data from local JSON file
/// Optimized for performance with lazy loading and caching
class QuranRepository {
  static QuranRepository? _instance;
  static List<Surah>? _cachedSurahs;
  static Map<int, List<Verse>>? _cachedVerses;

  QuranRepository._();

  static QuranRepository get instance {
    _instance ??= QuranRepository._();
    return _instance!;
  }

  /// Load all surahs from assets
  /// This is optimized to load only once and cache the result
  Future<List<Surah>> getSurahs() async {
    if (_cachedSurahs != null) {
      return _cachedSurahs!;
    }

    try {
      final jsonString = await rootBundle.loadString('assets/quran.json');
      final jsonData = json.decode(jsonString) as List;

      _cachedSurahs = jsonData.map((surahJson) {
        final surah = surahJson as Map<String, dynamic>;
        return Surah.fromJson(surah);
      }).toList();

      return _cachedSurahs!;
    } catch (e) {
      // Return empty list if loading fails
      return [];
    }
  }

  /// Get verses for a specific surah
  /// Uses lazy loading - only loads verses when requested
  Future<List<Verse>> getVersesForSurah(int surahId) async {
    _cachedVerses ??= {};

    if (_cachedVerses!.containsKey(surahId)) {
      return _cachedVerses![surahId]!;
    }

    try {
      final jsonString = await rootBundle.loadString('assets/quran.json');
      final jsonData = json.decode(jsonString) as List;

      // Find the surah with matching ID
      Map<String, dynamic>? surahJson;
      for (final item in jsonData) {
        final surah = item as Map<String, dynamic>;
        if (surah['id'] == surahId) {
          surahJson = surah;
          break;
        }
      }

      if (surahJson == null) {
        return [];
      }

      // Handle verses - could be a List or null
      final versesData = surahJson['verses'];
      if (versesData == null) {
        print('No verses data found for surah $surahId');
        return [];
      }

      // Safely cast versesData to List<dynamic>
      final versesList = versesData is List ? versesData : <dynamic>[];
      if (versesList.isEmpty) {
        return [];
      }

      final verses = versesList.map((v) {
        final verseJson = v as Map<String, dynamic>;
        return Verse(
          number: verseJson['id'] as int? ?? 0,
          text: verseJson['text'] as String? ?? '',
          surahId: surahId,
          verseNumber: verseJson['id'] as int? ?? 0,
        );
      }).toList();

      _cachedVerses![surahId] = verses;
      return verses;
    } catch (e) {
      // Return empty list if loading fails
      print('Error loading verses: $e');
      return [];
    }
  }

  /// Get a specific surah by ID
  Future<Surah?> getSurahById(int id) async {
    final surahs = await getSurahs();
    try {
      return surahs.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Clear cache - useful for testing
  static void clearCache() {
    _cachedSurahs = null;
    _cachedVerses = null;
  }
}
