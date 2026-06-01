import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import '../../domain/repositories/audio_repository.dart';

class AudioRepositoryImpl implements AudioRepository {
  final Dio _dio = Dio();
  final String _baseUrl = 'https://cdn.islamic.network/quran/audio/128/ar.alafasy/';

  @override
  Stream<DownloadProgress> downloadSurah(int surahId, List<int> ayahIds) async* {
    final dir = await getSurahDirectory(surahId);
    final directory = Directory(dir);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    int totalAyahs = ayahIds.length;
    int downloadedAyahs = 0;

    for (int ayahId in ayahIds) {
      final String filePath = '$dir/$ayahId.mp3';
      final String url = '$_baseUrl$ayahId.mp3';

      try {
        await _dio.download(
          url,
          filePath,
          onReceiveProgress: (received, total) {
            // We can emit intermediate progress here if we want per-ayah precision,
            // but for now, we'll track per-ayah completion.
          },
        );
        downloadedAyahs++;
        yield DownloadProgress(
          progress: downloadedAyahs / totalAyahs,
          status: DownloadStatus.downloading,
        );
      } catch (e) {
        yield DownloadProgress(
          progress: downloadedAyahs / totalAyahs,
          status: DownloadStatus.error,
          error: e.toString(),
        );
        return;
      }
    }

    yield DownloadProgress(
      progress: 1.0,
      status: DownloadStatus.downloaded,
    );
  }

  @override
  Future<bool> isSurahDownloaded(int surahId) async {
    final dir = await getSurahDirectory(surahId);
    final directory = Directory(dir);
    if (!await directory.exists()) return false;
    
    // Check if files exist (could be more robust, but this is simple for now)
    final files = directory.listSync();
    return files.isNotEmpty;
  }

  @override
  Future<void> deleteSurahAudio(int surahId) async {
    final dir = await getSurahDirectory(surahId);
    final directory = Directory(dir);
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  @override
  Future<String> getSurahDirectory(int surahId) async {
    final appDir = await getApplicationDocumentsDirectory();
    return '${appDir.path}/audio/$surahId';
  }
}
