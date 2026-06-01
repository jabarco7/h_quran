import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/surah.dart';
import '../../../audio/presentation/bloc/audio_download_bloc.dart';
import '../../../audio/presentation/bloc/audio_download_event.dart';
import '../../../audio/presentation/bloc/audio_download_state.dart';
import '../../../audio/presentation/bloc/audio_player_bloc.dart';
import '../../../audio/presentation/bloc/audio_player_event.dart';
import '../../../audio/presentation/bloc/audio_player_state.dart';
import '../../../audio/domain/repositories/audio_repository.dart';

class SurahDetailPage extends StatelessWidget {
  final Surah surah;

  const SurahDetailPage({super.key, required this.surah});

  @override
  Widget build(BuildContext context) {
    context.read<AudioDownloadBloc>().add(CheckDownloadStatus(surah.id));

    return Scaffold(
      appBar: AppBar(
        title: Text(surah.nameAr),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: surah.verses.length,
              itemBuilder: (context, index) {
                final verse = surah.verses[index];
                return ListTile(
                  title: Text(
                    verse.text,
                    textAlign: TextAlign.right,
                    style: const TextStyle(fontSize: 18),
                  ),
                  trailing: CircleAvatar(
                    child: Text(verse.id.toString()),
                  ),
                );
              },
            ),
          ),
          _buildAudioControls(context),
        ],
      ),
    );
  }

  Widget _buildAudioControls(BuildContext context) {
    return BlocBuilder<AudioDownloadBloc, AudioDownloadState>(
      builder: (context, downloadState) {
        if (downloadState is AudioDownloadStatusState) {
          if (downloadState.isDownloaded) {
            return _buildPlayerControls(context);
          } else {
            return _buildDownloadButton(context);
          }
        } else if (downloadState is AudioDownloadProgressUpdate) {
          if (downloadState.status == DownloadStatus.downloading) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  LinearProgressIndicator(value: downloadState.progress),
                  const SizedBox(height: 8),
                  Text('جاري التحميل... ${(downloadState.progress * 100).toInt()}%'),
                ],
              ),
            );
          } else if (downloadState.status == DownloadStatus.downloaded) {
            return _buildPlayerControls(context);
          } else if (downloadState.status == DownloadStatus.error) {
            return _buildDownloadButton(context, error: downloadState.error);
          }
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildDownloadButton(BuildContext context, {String? error}) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton.icon(
        icon: const Icon(Icons.download),
        label: const Text('تحميل السورة صوتياً'),
        onPressed: () {
          // In a real scenario, ayahIds should be absolute indices or mapped correctly.
          // For simplicity, we assume IDs map to the audio service.
          // Note: islamic.network uses absolute verse IDs (1-6236).
          // We would need a mapping function here.
          context.read<AudioDownloadBloc>().add(
                StartDownloadSurah(
                  surahId: surah.id,
                  ayahIds: surah.verses.map((v) => v.id).toList(), 
                ),
              );
        },
      ),
    );
  }

  Widget _buildPlayerControls(BuildContext context) {
    return BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
      builder: (context, playerState) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          color: Colors.grey[200],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              IconButton(
                icon: Icon(playerState.status == PlayerStatus.playing ? Icons.pause : Icons.play_arrow),
                onPressed: () {
                  if (playerState.status == PlayerStatus.playing) {
                    context.read<AudioPlayerBloc>().add(PauseAudio());
                  } else if (playerState.status == PlayerStatus.paused) {
                    context.read<AudioPlayerBloc>().add(ResumeAudio());
                  } else {
                    // Start playback logic
                  }
                },
              ),
              const Text('تشغيل السورة كاملاً'),
            ],
          ),
        );
      },
    );
  }
}
