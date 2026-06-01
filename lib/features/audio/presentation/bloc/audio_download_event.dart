import 'package:equatable/equatable.dart';

abstract class AudioDownloadEvent extends Equatable {
  const AudioDownloadEvent();

  @override
  List<Object?> get props => [];
}

class StartDownloadSurah extends AudioDownloadEvent {
  final int surahId;
  final List<int> ayahIds;

  const StartDownloadSurah({required this.surahId, required this.ayahIds});

  @override
  List<Object?> get props => [surahId, ayahIds];
}

class CheckDownloadStatus extends AudioDownloadEvent {
  final int surahId;
  const CheckDownloadStatus(this.surahId);

  @override
  List<Object?> get props => [surahId];
}
