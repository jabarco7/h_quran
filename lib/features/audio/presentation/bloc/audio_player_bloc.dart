import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import 'audio_player_event.dart';
import 'audio_player_state.dart';

class AudioPlayerBloc extends Bloc<AudioPlayerEvent, AudioPlayerState> {
  final AudioPlayer _player = AudioPlayer();

  AudioPlayerBloc() : super(const AudioPlayerState()) {
    on<PlayAyah>(_onPlayAyah);
    on<PlayFullSurah>(_onPlayFullSurah);
    on<PauseAudio>(_onPauseAudio);
    on<ResumeAudio>(_onResumeAudio);
    on<StopAudio>(_onStopAudio);
  }

  Future<void> _onPlayAyah(PlayAyah event, Emitter<AudioPlayerState> emit) async {
    try {
      emit(state.copyWith(status: PlayerStatus.playing, currentAyahId: event.ayahId));
      await _player.setFilePath(event.filePath);
      await _player.play();
      emit(state.copyWith(status: PlayerStatus.stopped));
    } catch (e) {
      emit(state.copyWith(status: PlayerStatus.error, error: e.toString()));
    }
  }

  Future<void> _onPlayFullSurah(PlayFullSurah event, Emitter<AudioPlayerState> emit) async {
    try {
      final playlist = ConcatenatingAudioSource(
        children: event.filePaths.map((p) => AudioSource.file(p)).toList(),
      );
      await _player.setAudioSource(playlist);
      _player.currentIndexStream.listen((index) {
        if (index != null) {
          // You might need a more complex state to track current index mapping to ayah
          add(_UpdateCurrentAyahIndex(index));
        }
      });
      await _player.play();
    } catch (e) {
      emit(state.copyWith(status: PlayerStatus.error, error: e.toString()));
    }
  }

  Future<void> _onPauseAudio(PauseAudio event, Emitter<AudioPlayerState> emit) async {
    await _player.pause();
    emit(state.copyWith(status: PlayerStatus.paused));
  }

  Future<void> _onResumeAudio(ResumeAudio event, Emitter<AudioPlayerState> emit) async {
    await _player.play();
    emit(state.copyWith(status: PlayerStatus.playing));
  }

  Future<void> _onStopAudio(StopAudio event, Emitter<AudioPlayerState> emit) async {
    await _player.stop();
    emit(state.copyWith(status: PlayerStatus.stopped));
  }

  @override
  Future<void> close() {
    _player.dispose();
    return super.close();
  }
}

class _UpdateCurrentAyahIndex extends AudioPlayerEvent {
  final int index;
  const _UpdateCurrentAyahIndex(this.index);
}
