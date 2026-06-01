import '../entities/surah.dart';
import '../entities/verse.dart';

abstract class QuranRepository {
  Future<List<Surah>> getSurahs();
  Future<Surah> getSurahById(int id);
  Future<List<Verse>> getVersesForSurah(int surahId);
}
