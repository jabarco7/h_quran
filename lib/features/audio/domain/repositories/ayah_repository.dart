import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

/// Ayah numbering helper for calculating global ayah IDs
/// The Quran has 114 surahs, each with varying numbers of verses.
/// Global ayah number = sum of all verses in previous surahs + current verse number
class AyahNumbering {
  // Static list of verse counts for each surah (1-114)
  static const List<int> surahVerseCounts = [
    7, // Al-Fatiha
    286, // Al-Baqarah
    200, // Ali 'Imran
    176, // An-Nisa'
    120, // Al-Ma'idah
    165, // Al-An'am
    206, // Al-A'raf
    75, // Al-Anfal
    129, // At-Tawbah
    109, // Yunus
    123, // Hud
    111, // Yusuf
    43, // Ar-Ra'd
    52, // Ibrahim
    99, // Al-Hijr
    128, // An-Nahl
    111, // Al-Isra'
    110, // Al-Kahf
    98, // Maryam
    135, // Ta-Ha
    112, // Al-Anbiya'
    78, // Al-Hajj
    118, // Al-Mu'minun
    64, // An-Nur
    77, // Al-Furqan
    227, // Ash-Shu'ara'
    93, // An-Naml
    88, // Al-Qasas
    69, // Al-'Ankabut
    60, // Ar-Rum
    34, // Luqman
    30, // As-Sajdah
    73, // Al-Ahzab
    54, // Saba'
    45, // Fatir
    83, // Ya-Sin
    182, // As-Saffat
    88, // Sad
    75, // Az-Zumar
    85, // Ghafir
    54, // Fussilat
    53, // Ash-Shura
    89, // Az-Zukhruf
    56, // Ad-Dukhan
    40, // Al-Jathiyah
    46, // Al-Ahqaf
    83, // Muhammad
    8, // Al-Fath
    24, // Al-Hujurat
    13, // Qaf
    14, // Ad-Dhariyat
    11, // At-Tur
    11, // An-Najm
    18, // Al-Qamar
    12, // Ar-Rahman
    50, // Al-Waqi'ah
    20, // Al-Hadid
    22, // Al-Mujadilah
    24, // Al-Hashr
    13, // Al-Mumtanah
    14, // As-Saff
    30, // Al-Jumu'ah
    73, // Al-Munafiqun
    9, // At-Taghabun
    5, // At-Talaq
    13, // At-Tahrim
    18, // Al-Mulk
    12, // Al-Qalam
    30, // Al-Haqqah
    52, // Al-Ma'arij
    44, // Nuh
    28, // Al-Jinn
    68, // Al-Muzzammil
    19, // Al-Muddaththir
    62, // Al-Qiyamah
    17, // Al-Insan
    19, // Al-Mursalat
    43, // An-Naba'
    50, // An-Nazi'at
    60, // 'Abasa
    40, // At-Takwir
    46, // Al-Infitar
    42, // Al-Mutaffifin
    29, // Al-Inshiqaq
    30, // Al-Buruj
    20, // At-Tariq
    30, // Al-A'la
    20, // Al-Ghashiyah
    26, // Al-Fajr
    22, // Al-Balad
    20, // Ash-Shams
    13, // Al-Layl
    14, // Ad-Duha
    11, // Ash-Sharh
    8, // At-Tin
    8, // Al-'Alaq
    19, // Al-Qadr
    31, // Al-Bayyinah
    8, // Az-Zalzalah
    19, // Al-'Adiyat
    17, // Al-Qari'ah
    12, // At-Takathur
    8, // Al-Asr
    3, // Al-Humazah
    9, // Al-Fil
    5, // Quraysh
    4, // Al-Ma'un
    7, // Al-Kawthar
    3, // Al-Kafirun
    6, // An-Nasr
    3, // Al-Masad
    5, // Al-Ikhlas
    4, // Al-Falaq
    6, // An-Nas
  ];

  /// Calculate the global ayah number from surah number and verse number
  /// Global ayah = sum of verses in all previous surahs + current verse number
  static int getGlobalAyahNumber(int surahNumber, int verseNumber) {
    if (surahNumber < 1 || surahNumber > 114) {
      throw ArgumentError('Surah number must be between 1 and 114');
    }
    if (verseNumber < 1 || verseNumber > surahVerseCounts[surahNumber - 1]) {
      throw ArgumentError(
          'Verse number must be between 1 and ${surahVerseCounts[surahNumber - 1]}');
    }

    int globalAyah = 0;
    // Add all verses from previous surahs
    for (int i = 0; i < surahNumber - 1; i++) {
      globalAyah += surahVerseCounts[i];
    }
    // Add the current verse number
    globalAyah += verseNumber;
    return globalAyah;
  }

  /// Get the total number of verses up to and including a specific surah
  static int getTotalVersesUpToSurah(int surahNumber) {
    int total = 0;
    for (int i = 0; i < surahNumber; i++) {
      total += surahVerseCounts[i];
    }
    return total;
  }

  /// Get total verses in the entire Quran
  static int get totalVersesInQuran {
    return surahVerseCounts.reduce((a, b) => a + b);
  }
}

/// Repository for managing ayah audio files
/// Handles local storage and remote download logic
class AyahRepository {
  final Dio _dio;
  final String _baseUrl =
      'https://cdn.islamic.network/quran/audio/128/ar.alafasy/';

  CancelToken? _downloadCancelToken;

  AyahRepository({Dio? dio}) : _dio = dio ?? Dio();

  /// Get the audio directory path
  Future<Directory> _getAudioDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final audioDir = Directory('${directory.path}/quran_audio');
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    return audioDir;
  }

  /// Check if a specific ayah audio is downloaded locally
  Future<bool> isAyahDownloaded(int surahNumber, int verseNumber) async {
    try {
      final globalAyahNumber =
          AyahNumbering.getGlobalAyahNumber(surahNumber, verseNumber);
      final directory = await _getAudioDirectory();
      final file = File('${directory.path}/ayah_$globalAyahNumber.mp3');
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  /// Get the local file path for an ayah
  Future<String> getAyahFilePath(int surahNumber, int verseNumber) async {
    final globalAyahNumber =
        AyahNumbering.getGlobalAyahNumber(surahNumber, verseNumber);
    final directory = await _getAudioDirectory();
    return '${directory.path}/ayah_$globalAyahNumber.mp3';
  }

  /// Download a single ayah audio
  Future<void> downloadAyah(
    int surahNumber,
    int verseNumber, {
    void Function(double progress)? onProgress,
    void Function(String error)? onError,
  }) async {
    try {
      final globalAyahNumber =
          AyahNumbering.getGlobalAyahNumber(surahNumber, verseNumber);
      final directory = await _getAudioDirectory();
      final file = File('${directory.path}/ayah_$globalAyahNumber.mp3');

      // Check if already downloaded
      if (await file.exists()) {
        return;
      }

      final url = '$_baseUrl$globalAyahNumber.mp3';

      await _dio.download(
        url,
        file.path,
        cancelToken: _downloadCancelToken,
        onReceiveProgress: (received, total) {
          if (total != -1 && onProgress != null) {
            onProgress(received / total);
          }
        },
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        onError?.call('Download cancelled');
      } else {
        onError?.call('Failed to download: ${e.message}');
      }
    } catch (e) {
      onError?.call('Failed to download: $e');
    }
  }

  /// Download all ayahs for a surah
  Stream<DownloadProgress> downloadSurahAyahs(
      int surahNumber, int totalVerses) async* {
    final directory = await _getAudioDirectory();
    _downloadCancelToken = CancelToken();

    int downloadedCount = 0;
    int failedCount = 0;
    String? lastError;

    for (int verseNumber = 1; verseNumber <= totalVerses; verseNumber++) {
      if (_downloadCancelToken?.isCancelled ?? false) {
        yield DownloadProgress(
          progress: downloadedCount / totalVerses,
          status: DownloadStatus.error,
          error: 'Download cancelled',
        );
        return;
      }

      try {
        final globalAyahNumber =
            AyahNumbering.getGlobalAyahNumber(surahNumber, verseNumber);
        final file = File('${directory.path}/ayah_$globalAyahNumber.mp3');

        // Skip if already exists
        if (await file.exists()) {
          downloadedCount++;
          yield DownloadProgress(
            progress: downloadedCount / totalVerses,
            status: DownloadStatus.downloading,
          );
          continue;
        }

        final url = '$_baseUrl$globalAyahNumber.mp3';

        await _dio.download(
          url,
          file.path,
          cancelToken: _downloadCancelToken,
        );

        downloadedCount++;
        yield DownloadProgress(
          progress: downloadedCount / totalVerses,
          status: DownloadStatus.downloading,
        );
      } catch (e) {
        failedCount++;
        lastError = e.toString();
        yield DownloadProgress(
          progress: downloadedCount / totalVerses,
          status: DownloadStatus.error,
          error: lastError,
        );
      }
    }

    if (failedCount == 0) {
      yield DownloadProgress(
        progress: 1.0,
        status: DownloadStatus.downloaded,
      );
    } else {
      yield DownloadProgress(
        progress: downloadedCount / totalVerses,
        status: DownloadStatus.error,
        error: 'Failed to download $failedCount files',
      );
    }
  }

  /// Check if all ayahs of a surah are downloaded
  Future<bool> isSurahFullyDownloaded(int surahNumber, int totalVerses) async {
    for (int verseNumber = 1; verseNumber <= totalVerses; verseNumber++) {
      final isDownloaded = await isAyahDownloaded(surahNumber, verseNumber);
      if (!isDownloaded) {
        return false;
      }
    }
    return true;
  }

  /// Get download progress for a surah (how many are downloaded)
  Future<double> getSurahDownloadProgress(
      int surahNumber, int totalVerses) async {
    int downloadedCount = 0;
    for (int verseNumber = 1; verseNumber <= totalVerses; verseNumber++) {
      final isDownloaded = await isAyahDownloaded(surahNumber, verseNumber);
      if (isDownloaded) {
        downloadedCount++;
      }
    }
    return downloadedCount / totalVerses;
  }

  /// Cancel ongoing download
  void cancelDownload() {
    _downloadCancelToken?.cancel();
    _downloadCancelToken = null;
  }

  /// Delete all downloaded audio files
  Future<void> deleteAllAudio() async {
    final directory = await _getAudioDirectory();
    if (await directory.exists()) {
      await directory.delete(recursive: true);
    }
  }

  /// Get total size of downloaded audio files
  Future<int> getTotalDownloadedSize() async {
    final directory = await _getAudioDirectory();
    if (!await directory.exists()) {
      return 0;
    }

    int totalSize = 0;
    await for (final entity in directory.list(recursive: true)) {
      if (entity is File && entity.path.endsWith('.mp3')) {
        totalSize += await entity.length();
      }
    }
    return totalSize;
  }
}

/// Download progress model
class DownloadProgress {
  final double progress;
  final DownloadStatus status;
  final String? error;

  DownloadProgress({
    required this.progress,
    required this.status,
    this.error,
  });
}

/// Download status enum
enum DownloadStatus {
  notDownloaded,
  downloading,
  downloaded,
  error,
}
