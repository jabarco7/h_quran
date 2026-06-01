import 'dart:async';

enum DownloadStatus { notDownloaded, downloading, downloaded, error }

class DownloadProgress {
  final double progress;
  final DownloadStatus status;
  final String? error;

  DownloadProgress({required this.progress, required this.status, this.error});
}

abstract class AudioRepository {
  Stream<DownloadProgress> downloadSurah(int surahId, List<int> ayahIds);
  Future<bool> isSurahDownloaded(int surahId);
  Future<void> deleteSurahAudio(int surahId);
  Future<String> getSurahDirectory(int surahId);
}
