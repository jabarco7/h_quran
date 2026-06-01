
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

/// Service for downloading complete surahs and storing them in separate folders
/// Each surah will have its own folder containing all its verses
class SurahDownloaderService {
  static final SurahDownloaderService _instance = SurahDownloaderService._internal();
  factory SurahDownloaderService() => _instance;
  SurahDownloaderService._internal();

  final Dio _dio = Dio();
  final String _baseUrl = 'https://everyayah.com/data/Alafasy_128kbps/';
  Directory? _baseAudioDir;

  /// Initialize the base audio directory
  Future<void> _initBaseDir() async {
    if (_baseAudioDir == null) {
      final appDir = await getApplicationDocumentsDirectory();
      _baseAudioDir = Directory('${appDir.path}/quran_audio');
      if (!await _baseAudioDir!.exists()) {
        await _baseAudioDir!.create(recursive: true);
      }
    }
  }

  /// Get the directory for a specific surah
  Future<Directory> _getSurahDir(int surahNumber) async {
    await _initBaseDir();
    final s = surahNumber.toString().padLeft(3, '0');
    final surahDir = Directory('${_baseAudioDir!.path}/surah_$s');
    if (!await surahDir.exists()) {
      await surahDir.create(recursive: true);
    }
    return surahDir;
  }

  /// Download a single verse for a surah
  Future<void> _downloadVerse(int surahNumber, int verseNumber, 
      {Function(double)? onProgress}) async {
    final surahDir = await _getSurahDir(surahNumber);
    final s = surahNumber.toString().padLeft(3, '0');
    final a = verseNumber.toString().padLeft(3, '0');
    final url = '$_baseUrl$s$a.mp3';
    final file = File('${surahDir.path}/$a.mp3');

    if (await file.exists()) {
      debugPrint('Verse $surahNumber:$verseNumber already exists');
      return;
    }

    try {
      await _dio.download(
        url,
        file.path,
        onReceiveProgress: (received, total) {
          if (onProgress != null && total > 0) {
            onProgress(received / total);
          }
        },
      );
      debugPrint('Downloaded verse $surahNumber:$verseNumber');
    } catch (e) {
      debugPrint('Error downloading verse $surahNumber:$verseNumber: $e');
      rethrow;
    }
  }

  /// Download all verses for a surah
  /// Returns the number of verses successfully downloaded
  Future<int> downloadSurah(int surahNumber, int totalVerses, 
      {Function(int, int)? onProgress, Function(String)? onError}) async {
    int downloadedCount = 0;
    int failedCount = 0;

    for (int i = 1; i <= totalVerses; i++) {
      try {
        await _downloadVerse(surahNumber, i, onProgress: (progress) {
          if (onProgress != null) {
            onProgress(i, totalVerses);
          }
        });
        downloadedCount++;
      } catch (e) {
        failedCount++;
        if (onError != null) {
          onError('Failed to download verse $i: $e');
        }
      }
    }

    debugPrint('Downloaded $downloadedCount verses, failed $failedCount');
    return downloadedCount;
  }

  /// Check if a surah is completely downloaded
  Future<bool> isSurahDownloaded(int surahNumber, int totalVerses) async {
    final surahDir = await _getSurahDir(surahNumber);

    for (int i = 1; i <= totalVerses; i++) {
      final a = i.toString().padLeft(3, '0');
      final file = File('${surahDir.path}/$a.mp3');
      if (!await file.exists()) {
        return false;
      }
    }

    return true;
  }

  /// Get the file path for a specific verse
  Future<String?> getVersePath(int surahNumber, int verseNumber) async {
    final surahDir = await _getSurahDir(surahNumber);
    final a = verseNumber.toString().padLeft(3, '0');
    final file = File('${surahDir.path}/$a.mp3');

    return await file.exists() ? file.path : null;
  }

  /// Delete a surah's audio files
  Future<void> deleteSurah(int surahNumber) async {
    final surahDir = await _getSurahDir(surahNumber);
    if (await surahDir.exists()) {
      await surahDir.delete(recursive: true);
      debugPrint('Deleted surah $surahNumber');
    }
  }

  /// Get the size of a downloaded surah in bytes
  Future<int> getSurahSize(int surahNumber) async {
    final surahDir = await _getSurahDir(surahNumber);
    if (!await surahDir.exists()) {
      return 0;
    }

    int totalSize = 0;
    await for (final entity in surahDir.list()) {
      if (entity is File) {
        totalSize += await entity.length();
      }
    }

    return totalSize;
  }

  /// Get total size of all downloaded surahs in bytes
  Future<int> getTotalDownloadedSize() async {
    await _initBaseDir();
    if (!await _baseAudioDir!.exists()) {
      return 0;
    }

    int totalSize = 0;
    await for (final entity in _baseAudioDir!.list()) {
      if (entity is Directory) {
        await for (final file in entity.list()) {
          if (file is File) {
            totalSize += await file.length();
          }
        }
      }
    }

    return totalSize;
  }

  /// Get list of downloaded surah numbers
  Future<List<int>> getDownloadedSurahs() async {
    await _initBaseDir();
    if (!await _baseAudioDir!.exists()) {
      return [];
    }

    final surahs = <int>[];
    await for (final entity in _baseAudioDir!.list()) {
      if (entity is Directory) {
        final name = entity.path.split(Platform.pathSeparator).last;
        if (name.startsWith('surah_')) {
          final surahNum = int.tryParse(name.replaceFirst('surah_', ''));
          if (surahNum != null) {
            surahs.add(surahNum);
          }
        }
      }
    }

    return surahs;
  }
}
