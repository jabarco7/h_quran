import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:just_audio/just_audio.dart';
import '../../../domain/repositories/quran_repository.dart';
import 'audio_event.dart';
import 'audio_state.dart';

class AudioBloc extends Bloc<AudioEvent, AudioState> {
  final QuranRepository repository;
  final AudioPlayer audioPlayer = AudioPlayer();
  StreamSubscription? _playerSubscription;

  AudioBloc({required this.repository}) : super(AudioInitial()) {
    on<PlayAyahEvent>(_onPlayAyah);
    on<PauseAyahEvent>(_onPauseAyah);
    on<ResumeAyahEvent>(_onResumeAyah);
    on<StopAyahEvent>(_onStopAyah);
    on<DownloadAyahEvent>(_onDownloadAyah);
    on<AyahPlaybackFinishedEvent>(_onPlaybackFinished);

    _playerSubscription = audioPlayer.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        add(AyahPlaybackFinishedEvent());
      }
    });
  }

  Future<void> _onPlayAyah(PlayAyahEvent event, Emitter<AudioState> emit) async {
    final isDownloaded = await repository.isAudioDownloaded(event.ayah.id);
    if (!isDownloaded) {
      add(DownloadAyahEvent(event.ayah));
      return;
    }

    try {
      final path = await (repository as dynamic).localDataSource.getAudioPath(event.ayah.id);
      await audioPlayer.setFilePath(path);
      audioPlayer.play();
      emit(AudioPlaying(event.ayah));
    } catch (e) {
      emit(const AudioError('Error playing audio'));
    }
  }

  Future<void> _onPauseAyah(PauseAyahEvent event, Emitter<AudioState> emit) async {
    if (state is AudioPlaying) {
      final currentState = state as AudioPlaying;
      await audioPlayer.pause();
      emit(AudioPlaying(currentState.currentAyah, isPlaying: false));
    }
  }

  Future<void> _onResumeAyah(ResumeAyahEvent event, Emitter<AudioState> emit) async {
    if (state is AudioPlaying) {
      final currentState = state as AudioPlaying;
      await audioPlayer.play();
      emit(AudioPlaying(currentState.currentAyah, isPlaying: true));
    }
  }

  Future<void> _onStopAyah(StopAyahEvent event, Emitter<AudioState> emit) async {
    await audioPlayer.stop();
    emit(AudioStopped());
  }

  Future<void> _onDownloadAyah(DownloadAyahEvent event, Emitter<AudioState> emit) async {
    emit(AudioLoading(event.ayah.id, 0.0));
    final result = await repository.downloadAudio(event.ayah.id, (count, total) {
      if (total > 0) {
        add(DownloadProgressEvent(event.ayah.id, count / total));
      }
    });

    result.fold(
      (failure) => emit(AudioError(failure.message)),
      (path) => add(PlayAyahEvent(event.ayah)),
    );
  }

  // Need DownloadProgressEvent for progress updates
  Future<void> _onPlaybackFinished(AyahPlaybackFinishedEvent event, Emitter<AudioState> emit) async {
    // Logic for auto-play next should be handled in UI or here by a callback
    emit(AudioStopped());
  }

  @override
  Future<void> close() {
    _playerSubscription?.cancel();
    audioPlayer.dispose();
    return super.close();
  }
}

class DownloadProgressEvent extends AudioEvent {
  final int ayahId;
  final double progress;
  const DownloadProgressEvent(this.ayahId, this.progress);
}
