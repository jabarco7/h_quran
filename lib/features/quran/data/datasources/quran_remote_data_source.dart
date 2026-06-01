import 'package:dio/dio.dart';
import '../models/surah_model.dart';
import '../models/ayah_model.dart';

abstract class QuranRemoteDataSource {
  Future<List<SurahModel>> getSurahs();
  Future<List<AyahModel>> getAyahs(int surahId);
  Future<String> downloadAudio(int ayahId, String savePath, ProgressCallback onProgress);
}

class QuranRemoteDataSourceImpl implements QuranRemoteDataSource {
  final Dio dio;
  static const String baseUrl = 'https://api.quran.com/api/v4';
  static const String audioBaseUrl = 'https://cdn.islamic.network/quran/audio/128/ar.alafasy';

  QuranRemoteDataSourceImpl(this.dio);

  @override
  Future<List<SurahModel>> getSurahs() async {
    final response = await dio.get('$baseUrl/chapters');
    if (response.statusCode == 200) {
      final List chapters = response.data['chapters'];
      return chapters.map((json) => SurahModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load surahs');
    }
  }

  @override
  Future<List<AyahModel>> getAyahs(int surahId) async {
    final response = await dio.get('$baseUrl/quran/verses/uthmani', queryParameters: {
      'chapter_number': surahId,
    });
    if (response.statusCode == 200) {
      final List verses = response.data['verses'];
      return verses.map((json) => AyahModel.fromJson(json, surahId)).toList();
    } else {
      throw Exception('Failed to load ayahs');
    }
  }

  @override
  Future<String> downloadAudio(int ayahId, String savePath, ProgressCallback onProgress) async {
    final url = '$audioBaseUrl/$ayahId.mp3';
    await dio.download(url, savePath, onReceiveProgress: onProgress);
    return savePath;
  }
}
