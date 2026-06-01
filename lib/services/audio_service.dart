import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

/// Service class to handle audio playback logic using just_audio.
class AudioService {
  AudioPlayer? _player;

  AudioPlayer get player {
    _player ??= AudioPlayer();
    return _player!;
  }

  /// Plays a specific ayah from a surah.
  /// URL format: https://everyayah.com/data/Alafasy_128kbps/SSSAAA.mp3
  /// where SSS is 3-digit surah number and AAA is 3-digit ayah number.
  Future<void> playAyah(int surahNumber, int ayahNumber) async {
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    final url = 'https://everyayah.com/data/Alafasy_128kbps/$s$a.mp3';
    
    try {
      await player.stop();
      await player.setUrl(url);
      await player.play();
    } catch (e) {
      debugPrint("Error loading audio: $e");
      rethrow;
    }
  }

  /// Sets audio source from a remote URL and starts playing.
  Future<void> playVerse(int index) async {
    // Keep this for backward compatibility if needed, but the requirement uses playAyah
    final url = 'https://cdn.islamic.network/quran/audio/128/ar.alafasy/$index.mp3';
    try {
      await player.stop();
      await player.setUrl(url);
      await player.play();
    } catch (e) {
      debugPrint("Error loading audio: $e");
      rethrow;
    }
  }

  Future<void> pause() async {
    await player.pause();
  }

  Future<void> resume() async {
    await player.play();
  }

  void dispose() {
    _player?.dispose();
  }
}
