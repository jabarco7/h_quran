import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/audio_repository.dart';
import 'audio_download_event.dart';
import 'audio_download_state.dart';

class AudioDownloadBloc extends Bloc<AudioDownloadEvent, AudioDownloadState> {
  final AudioRepository repository;
  StreamSubscription? _downloadSubscription;

  AudioDownloadBloc({required this.repository}) : super(AudioDownloadInitial()) {
    on<StartDownloadSurah>(_onStartDownloadSurah);
    on<CheckDownloadStatus>(_onCheckDownloadStatus);
  }

  Future<void> _onStartDownloadSurah(StartDownloadSurah event, Emitter<AudioDownloadState> emit) async {
    await _downloadSubscription?.cancel();
    _downloadSubscription = repository.downloadSurah(event.surahId, event.ayahIds).listen(
      (progress) {
        add(_DownloadInternalUpdate(progress));
      },
    );
    
    // Internal event handler for progress updates
    on<_DownloadInternalUpdate>((event, emit) {
      emit(AudioDownloadProgressUpdate(
        progress: event.progress.progress,
        status: event.progress.status,
        error: event.progress.error,
      ));
    });
  }

  Future<void> _onCheckDownloadStatus(CheckDownloadStatus event, Emitter<AudioDownloadState> emit) async {
    final isDownloaded = await repository.isSurahDownloaded(event.surahId);
    emit(AudioDownloadStatusState(isDownloaded));
  }

  @override
  Future<void> close() {
    _downloadSubscription?.cancel();
    return super.close();
  }
}

class _DownloadInternalUpdate extends AudioDownloadEvent {
  final DownloadProgress progress;
  const _DownloadInternalUpdate(this.progress);

  @override
  List<Object?> get props => [progress];
}
