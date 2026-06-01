import 'package:equatable/equatable.dart';

abstract class AudioPlayerEvent extends Equatable {
  const AudioPlayerEvent();

  @override
  List<Object?> get props => [];
}

class PlayAyah extends AudioPlayerEvent {
  final String filePath;
  final int ayahId;
  const PlayAyah({required this.filePath, required this.ayahId});

  @override
  List<Object?> get props => [filePath, ayahId];
}

class PlayFullSurah extends AudioPlayerEvent {
  final List<String> filePaths;
  const PlayFullSurah(this.filePaths);

  @override
  List<Object?> get props => [filePaths];
}

class PauseAudio extends AudioPlayerEvent {}
class ResumeAudio extends AudioPlayerEvent {}
class StopAudio extends AudioPlayerEvent {}
