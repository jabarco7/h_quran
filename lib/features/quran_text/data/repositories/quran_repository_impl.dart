import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/entities/surah.dart';
import '../../domain/entities/verse.dart';
import '../../domain/repositories/quran_repository.dart';

class QuranRepositoryImpl implements QuranRepository {
  final http.Client client;
  List<Surah>? _cachedSurahs;

  QuranRepositoryImpl({required this.client});

  @override
  Future<List<Surah>> getSurahs() async {
    if (_cachedSurahs != null) return _cachedSurahs!;

    final response = await client.get(
      Uri.parse('https://api.quran.com/api/v4/chapters'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final chapters = data['chapters'] as List;
      
      _cachedSurahs = chapters.map((chapter) {
        return Surah(
          id: chapter['id'],
          name: chapter['name_simple'],
          nameAr: chapter['name_arabic'],
          totalVerses: chapter['verses_count'],
          verses: const [],
        );
      }).toList();
      return _cachedSurahs!;
    } else {
      throw Exception('Failed to load surahs');
    }
  }

  @override
  Future<Surah> getSurahById(int id) async {
    final surahs = await getSurahs();
    return surahs.firstWhere((s) => s.id == id);
  }

  @override
  Future<List<Verse>> getVersesForSurah(int surahId) async {
    final response = await client.get(
      Uri.parse('https://api.quran.com/api/v4/quran/verses/uthmani?chapter_number=$surahId'),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final verses = data['verses'] as List;
      
      return verses.map((verse) {
        return Verse(
          id: int.parse(verse['verse_key'].split(':').last),
          text: verse['text_uthmani'],
        );
      }).toList();
    } else {
      throw Exception('Failed to load verses');
    }
  }
}
