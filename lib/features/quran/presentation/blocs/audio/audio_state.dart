import 'package:equatable/equatable.dart';
import '../../../domain/entities/ayah.dart';

abstract class AudioState extends Equatable {
  const AudioState();
  @override
  List<Object?> get props => [];
}

class AudioInitial extends AudioState {}

class AudioLoading extends AudioState {
  final int ayahId;
  final double progress;
  const AudioLoading(this.ayahId, this.progress);
  @override
  List<Object?> get props => [ayahId, progress];
}

class AudioPlaying extends AudioState {
  final Ayah currentAyah;
  final bool isPlaying;
  const AudioPlaying(this.currentAyah, {this.isPlaying = true});
  @override
  List<Object?> get props => [currentAyah, isPlaying];
}

class AudioStopped extends AudioState {}

class AudioError extends AudioState {
  final String message;
  const AudioError(this.message);
  @override
  List<Object?> get props => [message];
}
