import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/surah_model.dart';

abstract class QuranLocalDataSource {
  Future<void> cacheSurahs(List<SurahModel> surahsToCache);
  Future<List<SurahModel>> getLastSurahs();
  Future<bool> isAudioDownloaded(int ayahId);
  Future<String> getAudioPath(int ayahId);
}

class QuranLocalDataSourceImpl implements QuranLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String cachedSurahsKey = 'CACHED_SURAHS';

  QuranLocalDataSourceImpl(this.sharedPreferences);

  @override
  Future<void> cacheSurahs(List<SurahModel> surahsToCache) {
    return sharedPreferences.setString(
      cachedSurahsKey,
      json.encode(surahsToCache.map((surah) => surah.toJson()).toList()),
    );
  }

  @override
  Future<List<SurahModel>> getLastSurahs() {
    final jsonString = sharedPreferences.getString(cachedSurahsKey);
    if (jsonString != null) {
      return Future.value(
        (json.decode(jsonString) as List)
            .map((json) => SurahModel.fromJson(json))
            .toList(),
      );
    } else {
      throw Exception('No cached surahs');
    }
  }

  @override
  Future<bool> isAudioDownloaded(int ayahId) async {
    final path = await getAudioPath(ayahId);
    return File(path).exists();
  }

  @override
  Future<String> getAudioPath(int ayahId) async {
    final dir = await getApplicationDocumentsDirectory();
    final audioDir = Directory('${dir.path}/quran_audio');
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    return '${audioDir.path}/ayah_$ayahId.mp3';
  }
}
