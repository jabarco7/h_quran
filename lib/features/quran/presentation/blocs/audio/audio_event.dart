import 'package:equatable/equatable.dart';
import '../../../domain/entities/ayah.dart';

abstract class AudioEvent extends Equatable {
  const AudioEvent();
  @override
  List<Object?> get props => [];
}

class PlayAyahEvent extends AudioEvent {
  final Ayah ayah;
  const PlayAyahEvent(this.ayah);
  @override
  List<Object?> get props => [ayah];
}

class PauseAyahEvent extends AudioEvent {}

class ResumeAyahEvent extends AudioEvent {}

class StopAyahEvent extends AudioEvent {}

class DownloadAyahEvent extends AudioEvent {
  final Ayah ayah;
  const DownloadAyahEvent(this.ayah);
  @override
  List<Object?> get props => [ayah];
}

class AyahPlaybackFinishedEvent extends AudioEvent {}
