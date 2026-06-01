import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/surah.dart';
import '../models/verse.dart';
import '../services/quran_audio_controller.dart';
import 'ayah_widget.dart';

/// Widget for displaying a complete surah with all its verses
/// Includes audio playback controls and sequential play option
class SurahView extends StatefulWidget {
  final Surah surah;
  final List<Verse> verses;
  final QuranAudioController audioController;

  const SurahView({
    super.key,
    required this.surah,
    required this.verses,
    required this.audioController,
  });

  @override
  State<SurahView> createState() => _SurahViewState();
}

class _SurahViewState extends State<SurahView> {
  final ScrollController _scrollController = ScrollController();
  int? _currentPlayingVerse;
  bool _isSequentialPlay = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _setupPlayerListener();
  }

  void _setupPlayerListener() {
    widget.audioController.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (mounted) {
          if (_isSequentialPlay && _currentPlayingVerse != null) {
            final nextVerseIndex = widget.verses
                    .indexWhere((v) => v.verseNumber == _currentPlayingVerse) +
                1;
            if (nextVerseIndex < widget.verses.length) {
              _playVerse(widget.verses[nextVerseIndex].verseNumber);
              _scrollToVerse(nextVerseIndex);
            } else {
              setState(() {
                _currentPlayingVerse = null;
                _isSequentialPlay = false;
              });
            }
          } else {
            setState(() {
              _currentPlayingVerse = null;
            });
          }
        }
      }
    });
  }

  void _scrollToVerse(int index) {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        index * 150.0,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _playVerse(int verseNumber) async {
    if (_currentPlayingVerse == verseNumber && !_isSequentialPlay) {
      if (widget.audioController.isPlaying) {
        await widget.audioController.pause();
      } else {
        await widget.audioController.resume();
      }
      if (mounted) setState(() {});
      return;
    }

    setState(() {
      _isLoading = true;
      _currentPlayingVerse = verseNumber;
    });

    try {
      await widget.audioController.playAyah(widget.surah.id, verseNumber);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل تحميل الصوت. يرجى التحقق من الاتصال بالإنترنت.'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
          _currentPlayingVerse = null;
          _isSequentialPlay = false;
        });
      }
    }
  }

  void _toggleSequentialPlay() {
    if (_isSequentialPlay) {
      widget.audioController.stop();
      setState(() {
        _isSequentialPlay = false;
        _currentPlayingVerse = null;
      });
    } else {
      if (widget.verses.isNotEmpty) {
        setState(() {
          _isSequentialPlay = true;
        });
        _playVerse(widget.verses[0].verseNumber);
        _scrollToVerse(0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            '${widget.surah.nameAr}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              fontFamily: 'Traditional Arabic',
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(_isSequentialPlay ? Icons.stop : Icons.playlist_play),
              onPressed: _toggleSequentialPlay,
              tooltip:
                  _isSequentialPlay ? 'إيقاف التشغيل' : 'تشغيل السورة كاملة',
            ),
          ],
          centerTitle: true,
          backgroundColor: Colors.green.shade100,
          elevation: 0,
        ),
        body: SafeArea(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16.0),
            itemCount: widget.verses.length,
            itemBuilder: (context, index) {
              final verse = widget.verses[index];
              final isPlaying = _currentPlayingVerse == verse.verseNumber;
              final isActive = isPlaying && widget.audioController.isPlaying;

              return AyahWidget(
                verse: verse,
                surahNumber: widget.surah.id,
                audioController: widget.audioController,
                isPlaying: isPlaying,
                isActive: isActive,
                onTap: () {
                  setState(() {
                    _isSequentialPlay = false;
                  });
                  _playVerse(verse.verseNumber);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
