import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/repositories/ayah_repository.dart';

class AudioService {
  final AudioPlayer _player = AudioPlayer();
  final AyahRepository _ayahRepository;

  CancelToken? _cancelToken;
  StreamSubscription? _playerStateSubscription;

  // Callback for auto-play next ayah
  void Function(int surahNumber, int nextVerseNumber)? onAyahCompleted;

  // Current playback info
  int? _currentSurahNumber;
  int? _currentVerseNumber;
  int _totalVerses = 0;

  AudioService({AyahRepository? ayahRepository})
      : _ayahRepository = ayahRepository ?? AyahRepository() {
    _setupPlayerListener();
  }

  void _setupPlayerListener() {
    _playerStateSubscription = _player.playerStateStream.listen((playerState) {
      // When an ayah completes playing
      if (playerState.processingState == ProcessingState.completed) {
        _onAyahCompleted();
      }
    });
  }

  void _onAyahCompleted() {
    if (_currentSurahNumber != null && _currentVerseNumber != null) {
      final nextVerseNumber = _currentVerseNumber! + 1;
      if (nextVerseNumber <= _totalVerses) {
        // Auto-play next ayah
        onAyahCompleted?.call(_currentSurahNumber!, nextVerseNumber);
      }
    }
  }

  /// Set playback context for auto-play
  void setPlaybackContext({
    required int surahNumber,
    required int verseNumber,
    required int totalVerses,
  }) {
    _currentSurahNumber = surahNumber;
    _currentVerseNumber = verseNumber;
    _totalVerses = totalVerses;
  }

  /// Get the directory for storing audio files
  Future<Directory> _getAudioDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final audioDir = Directory('${directory.path}/quran_audio');
    if (!await audioDir.exists()) {
      await audioDir.create(recursive: true);
    }
    return audioDir;
  }

  /// Check if audio file exists locally
  Future<bool> isAudioDownloaded(int globalAyahNumber) async {
    try {
      final directory = await _getAudioDirectory();
      final file = File('${directory.path}/ayah_$globalAyahNumber.mp3');
      return await file.exists();
    } catch (e) {
      return false;
    }
  }

  /// Check if audio is downloaded for a specific surah and verse
  Future<bool> isAyahDownloaded(int surahNumber, int verseNumber) async {
    return _ayahRepository.isAyahDownloaded(surahNumber, verseNumber);
  }

  /// Check if all ayahs of a surah are downloaded
  Future<bool> isSurahFullyDownloaded(int surahNumber, int totalVerses) async {
    return _ayahRepository.isSurahFullyDownloaded(surahNumber, totalVerses);
  }

  /// Get download progress for a surah
  Future<double> getSurahDownloadProgress(
      int surahNumber, int totalVerses) async {
    return _ayahRepository.getSurahDownloadProgress(surahNumber, totalVerses);
  }

  /// Download audio file with progress callback
  Future<void> downloadAudio(
    int surahNumber,
    int verseNumber, {
    required Function(double progress) onProgress,
    required Function(String error) onError,
  }) async {
    try {
      // Request storage permission
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        // Try manage external storage for Android 11+
        final manageStatus = await Permission.manageExternalStorage.request();
        if (!manageStatus.isGranted) {
          onError('Permission denied');
          return;
        }
      }

      await _ayahRepository.downloadAyah(
        surahNumber,
        verseNumber,
        onProgress: onProgress,
        onError: onError,
      );
    } catch (e) {
      onError('Failed to download: $e');
    }
  }

  /// Download all ayahs for a surah
  Stream<DownloadProgress> downloadAllSurahAyahs(
      int surahNumber, int totalVerses) {
    return _ayahRepository.downloadSurahAyahs(surahNumber, totalVerses);
  }

  /// Cancel download
  void cancelDownload() {
    _cancelToken?.cancel();
    _ayahRepository.cancelDownload();
  }

  /// Play audio from local file using surah and verse number
  Future<void> playAyah(int surahNumber, int verseNumber) async {
    try {
      final globalAyahNumber =
          AyahNumbering.getGlobalAyahNumber(surahNumber, verseNumber);
      final directory = await _getAudioDirectory();
      final file = File('${directory.path}/ayah_$globalAyahNumber.mp3');

      if (await file.exists()) {
        _currentSurahNumber = surahNumber;
        _currentVerseNumber = verseNumber;

        await _player.setFilePath(file.path);
        await _player.play();
      } else {
        throw Exception('Audio file not found. Please download first.');
      }
    } catch (e) {
      throw Exception('Failed to play audio: $e');
    }
  }

  /// Play audio from local file using global ayah number (legacy)
  Future<void> playLocalAudio(int globalAyahNumber) async {
    try {
      final directory = await _getAudioDirectory();
      final file = File('${directory.path}/ayah_$globalAyahNumber.mp3');

      if (await file.exists()) {
        await _player.setFilePath(file.path);
        await _player.play();
      } else {
        throw Exception('Audio file not found');
      }
    } catch (e) {
      throw Exception('Failed to play audio: $e');
    }
  }

  /// Play audio from remote URL (streaming)
  Future<void> playRemoteAudio(int globalAyahNumber) async {
    try {
      final url =
          'https://cdn.islamic.network/quran/audio/128/ar.alafasy/$globalAyahNumber.mp3';
      await _player.setUrl(url);
      await _player.play();
    } catch (e) {
      throw Exception('Failed to play audio: $e');
    }
  }

  /// Pause audio
  Future<void> pause() async {
    await _player.pause();
  }

  /// Resume audio
  Future<void> resume() async {
    await _player.play();
  }

  /// Stop audio
  Future<void> stop() async {
    await _player.stop();
    _currentSurahNumber = null;
    _currentVerseNumber = null;
  }

  /// Get player stream for UI updates
  Stream get playerStateStream => _player.playerStateStream;

  /// Check if player is playing
  bool get isPlaying => _player.playing;

  /// Get current position stream
  Stream<Duration> get positionStream => _player.positionStream;

  /// Get total duration stream
  Stream<Duration?> get durationStream => _player.durationStream;

  /// Dispose player
  void dispose() {
    _playerStateSubscription?.cancel();
    _player.dispose();
  }

  /// Get total downloaded size
  Future<int> getTotalDownloadedSize() async {
    return _ayahRepository.getTotalDownloadedSize();
  }

  /// Delete all audio files
  Future<void> deleteAllAudio() async {
    await _ayahRepository.deleteAllAudio();
  }
}
