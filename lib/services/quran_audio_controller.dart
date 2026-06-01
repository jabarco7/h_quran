
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'surah_downloader_service.dart';

/// Controller for Quran audio playback with offline support
/// Uses SurahDownloaderService to manage audio files
class QuranAudioController {
  final AudioPlayer _player = AudioPlayer();
  final SurahDownloaderService _downloader = SurahDownloaderService();

  int? _currentSurahNumber;
  int? _currentVerseNumber;

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  bool get isPlaying => _player.playing;
  bool get hasCurrentAyah => _currentSurahNumber != null && _currentVerseNumber != null;

  /// Play a specific ayah from a surah
  /// Stops any currently playing audio before starting new ayah
  /// Downloads audio if not available locally
  Future<void> playAyah(int surahNumber, int verseNumber) async {
    try {
      // Stop any currently playing audio
      await _player.stop();

      // Get the file path from downloader service
      final filePath = await _downloader.getVersePath(surahNumber, verseNumber);

      if (filePath == null) {
        throw Exception('Audio file not found. Please download the surah first.');
      }

      debugPrint('Playing ayah: $surahNumber:$verseNumber from $filePath');

      await _player.setFilePath(filePath);
      await _player.play();

      // Update current ayah tracking
      _currentSurahNumber = surahNumber;
      _currentVerseNumber = verseNumber;
    } catch (e) {
      debugPrint('Error playing ayah $surahNumber:$verseNumber: $e');
      rethrow;
    }
  }

  /// Pause the currently playing audio
  Future<void> pause() async {
    try {
      await _player.pause();
    } catch (e) {
      debugPrint('Error pausing audio: $e');
    }
  }

  /// Resume paused audio
  Future<void> resume() async {
    try {
      await _player.play();
    } catch (e) {
      debugPrint('Error resuming audio: $e');
    }
  }

  /// Stop the currently playing audio
  Future<void> stop() async {
    try {
      await _player.stop();
      _currentSurahNumber = null;
      _currentVerseNumber = null;
    } catch (e) {
      debugPrint('Error stopping audio: $e');
    }
  }

  /// Seek to a specific position in the currently playing audio
  Future<void> seek(Duration position) async {
    try {
      await _player.seek(position);
    } catch (e) {
      debugPrint('Error seeking audio: $e');
    }
  }

  /// Get the current playback position
  Duration get position => _player.position;

  /// Get the total duration of the currently loaded audio
  Duration? get duration => _player.duration;

  /// Dispose the audio player
  void dispose() {
    _player.dispose();
  }

  /// Get the current surah number being played
  int? get currentSurahNumber => _currentSurahNumber;

  /// Get the current verse number being played
  int? get currentVerseNumber => _currentVerseNumber;
}
