import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/quran_bloc.dart';
import '../../../audio/presentation/bloc/audio_bloc.dart';
import '../../../audio/data/services/audio_service.dart';
import '../../../audio/domain/repositories/ayah_repository.dart';

class SurahDetailScreen extends StatefulWidget {
  final int surahId;
  final String surahName;

  const SurahDetailScreen({
    super.key,
    required this.surahId,
    required this.surahName,
  });

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  int? _currentPlayingVerse;
  bool _isDownloadingAll = false;
  double _downloadProgress = 0.0;
  StreamSubscription? _downloadSubscription;

  @override
  void initState() {
    super.initState();
    // Load verses when screen is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuranBloc>().add(LoadVersesEvent(surahId: widget.surahId));
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _downloadSubscription?.cancel();
    super.dispose();
  }

  void _scrollToVerse(int verseIndex) {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        verseIndex * 100.0, // Approximate height of each verse
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  void _downloadAllAyahs(int totalVerses) async {
    final audioService = context.read<AudioBloc>();
    // Access the audio service through the bloc
    setState(() {
      _isDownloadingAll = true;
      _downloadProgress = 0.0;
    });

    // Show download progress dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BlocProvider.value(
        value: audioService,
        child: _DownloadProgressDialog(
          surahId: widget.surahId,
          totalVerses: totalVerses,
          onComplete: () {
            setState(() {
              _isDownloadingAll = false;
            });
            Navigator.pop(context);
          },
          onCancel: () {
            setState(() {
              _isDownloadingAll = false;
            });
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.surahName),
        centerTitle: true,
        elevation: 0,
      ),
      body: BlocBuilder<QuranBloc, QuranState>(
        builder: (context, quranState) {
          if (quranState is VersesLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (quranState is VersesLoaded) {
            return BlocConsumer<AudioBloc, AudioState>(
              listener: (context, audioState) {
                if (audioState is AudioPlaying) {
                  setState(() {
                    _currentPlayingVerse = audioState.verseNumber;
                  });
                  // Scroll to the playing verse
                  final index = quranState.verses.indexWhere(
                    (v) => v.id == audioState.verseNumber,
                  );
                  if (index >= 0) {
                    _scrollToVerse(index);
                  }
                } else if (audioState is AudioInitial ||
                    audioState is AudioError) {
                  setState(() {
                    _currentPlayingVerse = null;
                  });
                }
              },
              builder: (context, audioState) {
                return Column(
                  children: [
                    // Verse list
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        itemCount: quranState.verses.length,
                        itemBuilder: (context, index) {
                          final verse = quranState.verses[index];
                          final isPlaying = _currentPlayingVerse == verse.id;
                          final isThisVerseDownloading =
                              audioState is AudioLoading &&
                                  audioState.surahNumber == widget.surahId &&
                                  audioState.verseNumber == verse.id;

                          return VerseTile(
                            verseNumber: verse.id,
                            verseText: verse.text,
                            surahId: widget.surahId,
                            isPlaying: isPlaying,
                            isDownloading: isThisVerseDownloading,
                            downloadProgress: isThisVerseDownloading
                                ? (audioState as AudioLoading).progress
                                : 0.0,
                            audioState: audioState,
                            onPlayPressed: () {
                              context.read<AudioBloc>().add(
                                    PlayAudioEvent(
                                      surahNumber: widget.surahId,
                                      verseNumber: verse.id,
                                      totalVerses: quranState.verses.length,
                                    ),
                                  );
                            },
                            onPausePressed: () {
                              context.read<AudioBloc>().add(PauseAudioEvent());
                            },
                            onResumePressed: () {
                              context.read<AudioBloc>().add(ResumeAudioEvent());
                            },
                            onDownloadPressed: () {
                              context.read<AudioBloc>().add(
                                    DownloadAudioEvent(
                                      surahNumber: widget.surahId,
                                      verseNumber: verse.id,
                                    ),
                                  );
                            },
                            onCancelPressed: () {
                              context
                                  .read<AudioBloc>()
                                  .add(CancelDownloadEvent());
                            },
                          );
                        },
                      ),
                    ),
                    // Persistent audio player bar
                    if (audioState is AudioPlaying || audioState is AudioPaused)
                      _buildPersistentPlayer(context, audioState),
                  ],
                );
              },
            );
          } else if (quranState is VersesError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    quranState.message,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<QuranBloc>().add(
                            LoadVersesEvent(surahId: widget.surahId),
                          );
                    },
                    child: const Text('إعادة المحاولة'),
                  ),
                ],
              ),
            );
          }

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
      floatingActionButton: BlocBuilder<QuranBloc, QuranState>(
        builder: (context, state) {
          if (state is VersesLoaded) {
            return FloatingActionButton.extended(
              onPressed: _isDownloadingAll
                  ? null
                  : () => _downloadAllAyahs(state.verses.length),
              backgroundColor: _isDownloadingAll
                  ? Colors.grey
                  : Theme.of(context).colorScheme.primary,
              icon: _isDownloadingAll
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download, color: Colors.white),
              label: Text(
                _isDownloadingAll ? 'جاري التحميل' : 'تحميل السورة',
                style: const TextStyle(color: Colors.white),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildPersistentPlayer(BuildContext context, AudioState audioState) {
    final isPlaying = audioState is AudioPlaying;
    final verseNumber = isPlaying
        ? (audioState as AudioPlaying).verseNumber
        : (audioState as AudioPaused).verseNumber;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.primary,
            width: 2,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Ayah info
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'آية $verseNumber',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  Text(
                    widget.surahName,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            // Controls
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 32,
                  ),
                  onPressed: () {
                    if (isPlaying) {
                      context.read<AudioBloc>().add(PauseAudioEvent());
                    } else {
                      context.read<AudioBloc>().add(ResumeAudioEvent());
                    }
                  },
                  color: Theme.of(context).colorScheme.primary,
                ),
                IconButton(
                  icon: const Icon(Icons.stop, size: 32),
                  onPressed: () {
                    context.read<AudioBloc>().add(StopAudioEvent());
                  },
                  color: Colors.grey[600],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class VerseTile extends StatelessWidget {
  final int verseNumber;
  final String verseText;
  final int surahId;
  final bool isPlaying;
  final bool isDownloading;
  final double downloadProgress;
  final AudioState audioState;
  final VoidCallback onPlayPressed;
  final VoidCallback onPausePressed;
  final VoidCallback onResumePressed;
  final VoidCallback onDownloadPressed;
  final VoidCallback onCancelPressed;

  const VerseTile({
    super.key,
    required this.verseNumber,
    required this.verseText,
    required this.surahId,
    required this.isPlaying,
    this.isDownloading = false,
    this.downloadProgress = 0.0,
    required this.audioState,
    required this.onPlayPressed,
    required this.onPausePressed,
    required this.onResumePressed,
    required this.onDownloadPressed,
    required this.onCancelPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPlaying
            ? Theme.of(context).colorScheme.primary.withOpacity(0.15)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isPlaying
            ? Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              )
            : Border.all(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Large play button for illiterate users
                _buildAudioButton(context),
                const SizedBox(width: 12),
                // Large ayah number badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isPlaying
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'آية $verseNumber',
                    style: TextStyle(
                      color: isPlaying
                          ? Colors.white
                          : Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              verseText,
              style: const TextStyle(
                fontSize: 24,
                height: 2.2,
                fontFamily: 'Arial', // Better Arabic font support
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAudioButton(BuildContext context) {
    if (isDownloading) {
      return SizedBox(
        width: 56,
        height: 56,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircularProgressIndicator(
              value: downloadProgress,
              strokeWidth: 3,
              color: Theme.of(context).colorScheme.primary,
              backgroundColor: Colors.grey.shade200,
            ),
            Text(
              '${(downloadProgress * 100).toInt()}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onCancelPressed,
                  borderRadius: BorderRadius.circular(28),
                  child: const Icon(
                    Icons.close,
                    size: 20,
                    color: Colors.red,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else if (isPlaying && audioState is AudioPlaying) {
      // Large pause button
      return Material(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          onTap: onPausePressed,
          borderRadius: BorderRadius.circular(28),
          child: const SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              Icons.pause,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
      );
    } else if (!isPlaying && audioState is AudioPaused) {
      // Large resume button
      return Material(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          onTap: onResumePressed,
          borderRadius: BorderRadius.circular(28),
          child: const SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              Icons.play_arrow,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
      );
    } else {
      // Large download/play button for illiterate users - green for play
      return Material(
        color: Colors.green,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          onTap: onDownloadPressed,
          borderRadius: BorderRadius.circular(28),
          child: const SizedBox(
            width: 56,
            height: 56,
            child: Icon(
              Icons.download,
              color: Colors.white,
              size: 28,
            ),
          ),
        ),
      );
    }
  }
}

// Download progress dialog
class _DownloadProgressDialog extends StatefulWidget {
  final int surahId;
  final int totalVerses;
  final VoidCallback onComplete;
  final VoidCallback onCancel;

  const _DownloadProgressDialog({
    required this.surahId,
    required this.totalVerses,
    required this.onComplete,
    required this.onCancel,
  });

  @override
  State<_DownloadProgressDialog> createState() =>
      _DownloadProgressDialogState();
}

class _DownloadProgressDialogState extends State<_DownloadProgressDialog> {
  double _progress = 0.0;
  bool _isComplete = false;
  String _statusText = 'جاري التحميل...';

  @override
  void initState() {
    super.initState();
    _startDownload();
  }

  void _startDownload() async {
    // Access the audio service through the BLoC
    final audioService = context.read<AudioBloc>();
    // We need to create a service instance here
    final service = AudioService();

    service.downloadAllSurahAyahs(widget.surahId, widget.totalVerses).listen(
      (downloadProgress) {
        setState(() {
          _progress = downloadProgress.progress;
          if (downloadProgress.status == DownloadStatus.downloaded) {
            _isComplete = true;
            _statusText = 'تم التحميل بنجاح!';
            Future.delayed(const Duration(seconds: 1), () {
              widget.onComplete();
            });
          } else if (downloadProgress.status == DownloadStatus.error) {
            _statusText = 'خطأ: ${downloadProgress.error}';
          } else {
            _statusText =
                'جاري تحميل ${(_progress * widget.totalVerses).toInt()} من ${widget.totalVerses} آية';
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(
            _isComplete ? Icons.check_circle : Icons.download,
            color: _isComplete
                ? Colors.green
                : Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(_isComplete ? 'تم' : 'تحميل السورة'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(
            value: _progress,
            backgroundColor: Colors.grey.shade200,
            color: _isComplete
                ? Colors.green
                : Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            _statusText,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '${(_progress * 100).toInt()}%',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      actions: [
        if (!_isComplete)
          TextButton(
            onPressed: widget.onCancel,
            child: const Text('إلغاء'),
          ),
      ],
    );
  }
}
