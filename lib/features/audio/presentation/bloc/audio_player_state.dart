import 'package:equatable/equatable.dart';

enum PlayerStatus { initial, playing, paused, stopped, error }

class AudioPlayerState extends Equatable {
  final PlayerStatus status;
  final int? currentAyahId;
  final String? error;

  const AudioPlayerState({
    this.status = PlayerStatus.initial,
    this.currentAyahId,
    this.error,
  });

  AudioPlayerState copyWith({
    PlayerStatus? status,
    int? currentAyahId,
    String? error,
  }) {
    return AudioPlayerState(
      status: status ?? this.status,
      currentAyahId: currentAyahId ?? this.currentAyahId,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, currentAyahId, error];
}
