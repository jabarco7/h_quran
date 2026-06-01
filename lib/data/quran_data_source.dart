
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/verse.dart';

/// Data source for reading Quran verses from local JSON file
class QuranDataSource {
  static final QuranDataSource _instance = QuranDataSource._internal();
  factory QuranDataSource() => _instance;
  QuranDataSource._internal();

  Map<String, dynamic>? _quranData;

  /// Load Quran data from JSON file
  Future<void> _loadData() async {
    if (_quranData == null) {
      final jsonString = await rootBundle.loadString('assets/quran_full_verses.json');
      final data = json.decode(jsonString) as List;

      // Convert to map for easy access
      _quranData = {};
      for (var surah in data) {
        _quranData![surah['id'].toString()] = surah;
      }
    }
  }

  /// Get verses for a specific surah from local JSON
  Future<List<Verse>> getVersesForSurah(int surahId) async {
    await _loadData();

    final surahData = _quranData![surahId.toString()];
    if (surahData == null) {
      return [];
    }

    final verses = surahData['verses'] as List;
    return verses.map((v) => Verse(
      number: v['id'] as int,
      text: v['text'] as String,
      surahId: surahId,
      verseNumber: v['id'] as int,
    )).toList();
  }

  /// Check if a surah exists in local data
  Future<bool> hasSurah(int surahId) async {
    await _loadData();
    return _quranData!.containsKey(surahId.toString());
  }
}
