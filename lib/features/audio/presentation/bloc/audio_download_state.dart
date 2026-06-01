import 'package:equatable/equatable.dart';
import '../../domain/repositories/audio_repository.dart';

abstract class AudioDownloadState extends Equatable {
  const AudioDownloadState();

  @override
  List<Object?> get props => [];
}

class AudioDownloadInitial extends AudioDownloadState {}

class AudioDownloadProgressUpdate extends AudioDownloadState {
  final double progress;
  final DownloadStatus status;
  final String? error;

  const AudioDownloadProgressUpdate({
    required this.progress,
    required this.status,
    this.error,
  });

  @override
  List<Object?> get props => [progress, status, error];
}

class AudioDownloadStatusState extends AudioDownloadState {
  final bool isDownloaded;
  const AudioDownloadStatusState(this.isDownloaded);

  @override
  List<Object?> get props => [isDownloaded];
}
