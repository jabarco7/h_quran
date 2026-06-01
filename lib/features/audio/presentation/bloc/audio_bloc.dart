import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:just_audio/just_audio.dart';
import '../../data/services/audio_service.dart';
import '../../domain/repositories/ayah_repository.dart';

// Audio States
abstract class AudioState extends Equatable {
  const AudioState();

  @override
  List<Object?> get props => [];
}

class AudioInitial extends AudioState {}

class AudioLoading extends AudioState {
  final double progress;
  final int surahNumber;
  final int verseNumber;

  const AudioLoading({
    this.progress = 0.0,
    required this.surahNumber,
    required this.verseNumber,
  });

  @override
  List<Object?> get props => [progress, surahNumber, verseNumber];
}

class AudioPlaying extends AudioState {
  final int surahNumber;
  final int verseNumber;

  const AudioPlaying({
    required this.surahNumber,
    required this.verseNumber,
  });

  @override
  List<Object?> get props => [surahNumber, verseNumber];
}

class AudioPaused extends AudioState {
  final int surahNumber;
  final int verseNumber;

  const AudioPaused({
    required this.surahNumber,
    required this.verseNumber,
  });

  @override
  List<Object?> get props => [surahNumber, verseNumber];
}

class AudioError extends AudioState {
  final String message;

  const AudioError({required this.message});

  @override
  List<Object?> get props => [message];
}

class AudioDownloadComplete extends AudioState {
  final int surahNumber;
  final int verseNumber;

  const AudioDownloadComplete({
    required this.surahNumber,
    required this.verseNumber,
  });

  @override
  List<Object?> get props => [surahNumber, verseNumber];
}

// Audio Events
abstract class AudioEvent extends Equatable {
  const AudioEvent();

  @override
  List<Object?> get props => [];
}

class CheckAudioStatusEvent extends AudioEvent {
  final int surahNumber;
  final int verseNumber;

  const CheckAudioStatusEvent({
    required this.surahNumber,
    required this.verseNumber,
  });

  @override
  List<Object?> get props => [surahNumber, verseNumber];
}

class DownloadAudioEvent extends AudioEvent {
  final int surahNumber;
  final int verseNumber;

  const DownloadAudioEvent({
    required this.surahNumber,
    required this.verseNumber,
  });

  @override
  List<Object?> get props => [surahNumber, verseNumber];
}

class PlayAudioEvent extends AudioEvent {
  final int surahNumber;
  final int verseNumber;
  final int totalVerses;

  const PlayAudioEvent({
    required this.surahNumber,
    required this.verseNumber,
    required this.totalVerses,
  });

  @override
  List<Object?> get props => [surahNumber, verseNumber, totalVerses];
}

class PauseAudioEvent extends AudioEvent {}

class ResumeAudioEvent extends AudioEvent {}

class StopAudioEvent extends AudioEvent {}

class CancelDownloadEvent extends AudioEvent {}

// Audio Bloc
class AudioBloc extends Bloc<AudioEvent, AudioState> {
  final AudioService _audioService;

  // Keep track of current playback context
  int _currentSurahNumber = 0;
  int _currentVerseNumber = 0;
  int _totalVerses = 0;

  AudioBloc(this._audioService) : super(AudioInitial()) {
    on<CheckAudioStatusEvent>(_onCheckAudioStatus);
    on<DownloadAudioEvent>(_onDownloadAudio);
    on<PlayAudioEvent>(_onPlayAudio);
    on<PauseAudioEvent>(_onPauseAudio);
    on<ResumeAudioEvent>(_onResumeAudio);
    on<StopAudioEvent>(_onStopAudio);
    on<CancelDownloadEvent>(_onCancelDownload);

    // Setup auto-play callback
    _audioService.onAyahCompleted = (nextSurahNumber, nextVerseNumber) {
      add(PlayAudioEvent(
        surahNumber: nextSurahNumber,
        verseNumber: nextVerseNumber,
        totalVerses: _totalVerses,
      ));
    };

    // Listen to player state changes
    _audioService.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed) {
        // Auto-play is handled by onAyahCompleted callback
      }
    });
  }

  Future<void> _onCheckAudioStatus(
    CheckAudioStatusEvent event,
    Emitter<AudioState> emit,
  ) async {
    final isDownloaded = await _audioService.isAyahDownloaded(
      event.surahNumber,
      event.verseNumber,
    );
    if (isDownloaded) {
      emit(AudioDownloadComplete(
        surahNumber: event.surahNumber,
        verseNumber: event.verseNumber,
      ));
    } else {
      emit(AudioInitial());
    }
  }

  Future<void> _onDownloadAudio(
    DownloadAudioEvent event,
    Emitter<AudioState> emit,
  ) async {
    emit(AudioLoading(
      surahNumber: event.surahNumber,
      verseNumber: event.verseNumber,
    ));

    await _audioService.downloadAudio(
      event.surahNumber,
      event.verseNumber,
      onProgress: (progress) {
        emit(AudioLoading(
          progress: progress,
          surahNumber: event.surahNumber,
          verseNumber: event.verseNumber,
        ));
      },
      onError: (error) {
        emit(AudioError(message: error));
      },
    );

    // After successful download, play the audio
    add(PlayAudioEvent(
      surahNumber: event.surahNumber,
      verseNumber: event.verseNumber,
      totalVerses: _totalVerses > 0
          ? _totalVerses
          : 286, // Default to max verses if unknown
    ));
  }

  Future<void> _onPlayAudio(
    PlayAudioEvent event,
    Emitter<AudioState> emit,
  ) async {
    try {
      // Update playback context for auto-play
      _currentSurahNumber = event.surahNumber;
      _currentVerseNumber = event.verseNumber;
      _totalVerses = event.totalVerses;

      _audioService.setPlaybackContext(
        surahNumber: event.surahNumber,
        verseNumber: event.verseNumber,
        totalVerses: event.totalVerses,
      );

      // Check if audio is downloaded, if not, stream it
      final isDownloaded = await _audioService.isAyahDownloaded(
        event.surahNumber,
        event.verseNumber,
      );

      if (isDownloaded) {
        await _audioService.playAyah(event.surahNumber, event.verseNumber);
      } else {
        // Stream from remote if not downloaded
        final globalAyahNumber = AyahNumbering.getGlobalAyahNumber(
          event.surahNumber,
          event.verseNumber,
        );
        await _audioService.playRemoteAudio(globalAyahNumber);
      }

      emit(AudioPlaying(
        surahNumber: event.surahNumber,
        verseNumber: event.verseNumber,
      ));
    } catch (e) {
      emit(AudioError(message: e.toString()));
    }
  }

  Future<void> _onPauseAudio(
    PauseAudioEvent event,
    Emitter<AudioState> emit,
  ) async {
    await _audioService.pause();
    emit(AudioPaused(
      surahNumber: _currentSurahNumber,
      verseNumber: _currentVerseNumber,
    ));
  }

  Future<void> _onResumeAudio(
    ResumeAudioEvent event,
    Emitter<AudioState> emit,
  ) async {
    await _audioService.resume();
    emit(AudioPlaying(
      surahNumber: _currentSurahNumber,
      verseNumber: _currentVerseNumber,
    ));
  }

  Future<void> _onStopAudio(
    StopAudioEvent event,
    Emitter<AudioState> emit,
  ) async {
    await _audioService.stop();
    _currentSurahNumber = 0;
    _currentVerseNumber = 0;
    emit(AudioInitial());
  }

  Future<void> _onCancelDownload(
    CancelDownloadEvent event,
    Emitter<AudioState> emit,
  ) async {
    _audioService.cancelDownload();
    emit(AudioInitial());
  }
}
