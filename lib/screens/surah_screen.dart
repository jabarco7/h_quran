import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/surah.dart';
import '../models/verse.dart';
import '../data/verses_data.dart';
import '../services/audio_service.dart';

class SurahScreen extends StatefulWidget {
  final Surah surah;

  const SurahScreen({super.key, required this.surah});

  @override
  State<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends State<SurahScreen> {
  final AudioService _audioService = AudioService();
  final ScrollController _scrollController = ScrollController();
  int? _currentPlayingVerse;
  bool _isLoading = false;
  late Future<List<Verse>> _versesFuture;

  bool _isSequentialPlay = false;
  List<Verse>? _cachedVerses;

  @override
  void initState() {
    super.initState();
    _versesFuture = VersesData.getVersesForSurah(widget.surah.id);
    _audioService.player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        if (mounted) {
          if (_isSequentialPlay &&
              _currentPlayingVerse != null &&
              _cachedVerses != null) {
            final nextVerseIndex = _cachedVerses!
                    .indexWhere((v) => v.verseNumber == _currentPlayingVerse) +
                1;
            if (nextVerseIndex < _cachedVerses!.length) {
              _playVerse(_cachedVerses![nextVerseIndex].verseNumber);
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
        index * 150.0, // Approximate height of a verse card
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _playVerse(int verseNumber) async {
    if (_currentPlayingVerse == verseNumber && !_isSequentialPlay) {
      if (_audioService.player.playing) {
        await _audioService.pause();
      } else {
        await _audioService.resume();
      }
      if (mounted) setState(() {});
      return;
    }

    setState(() {
      _isLoading = true;
      _currentPlayingVerse = verseNumber;
    });

    try {
      await _audioService.playAyah(widget.surah.id, verseNumber);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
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
      _audioService.player.stop();
      setState(() {
        _isSequentialPlay = false;
        _currentPlayingVerse = null;
      });
    } else {
      if (_cachedVerses != null && _cachedVerses!.isNotEmpty) {
        setState(() {
          _isSequentialPlay = true;
        });
        _playVerse(_cachedVerses![0].verseNumber);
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
                fontFamily: 'Traditional Arabic'),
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
        body: FutureBuilder<List<Verse>>(
          future: _versesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                _cachedVerses == null) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, size: 64, color: Colors.red.shade400),
                    const SizedBox(height: 16),
                    Text(
                      'خطأ في تحميل الآيات',
                      style:
                          TextStyle(fontSize: 18, color: Colors.grey.shade600),
                    ),
                  ],
                ),
              );
            }

            final verses = snapshot.data ?? _cachedVerses ?? [];
            _cachedVerses = verses;

            if (verses.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.menu_book,
                      size: 64,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'جاري إضافة آيات سورة ${widget.surah.nameAr}',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              );
            }

            return SafeArea(
                child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              itemCount: verses.length,
              itemBuilder: (context, index) {
                final verse = verses[index];
                final isPlaying = _currentPlayingVerse == verse.verseNumber;
                final isActive = isPlaying && _audioService.player.playing;

                return InkWell(
                  onTap: () {
                    setState(() {
                      _isSequentialPlay = false;
                    });
                    _playVerse(verse.verseNumber);
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12.0),
                    elevation: isPlaying ? 6 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                      side: isPlaying
                          ? const BorderSide(color: Colors.green, width: 2)
                          : BorderSide.none,
                    ),
                    color: isPlaying ? Colors.green.shade50 : Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isPlaying
                                      ? Colors.green
                                      : Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${verse.verseNumber}',
                                  style: TextStyle(
                                    color: isPlaying
                                        ? Colors.white
                                        : Colors.black87,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              if (_isLoading && isPlaying)
                                const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 3),
                                )
                              else if (isActive)
                                const Icon(Icons.volume_up, color: Colors.green)
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            verse.text,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: isPlaying
                                  ? Colors.green.shade900
                                  : Colors.black87,
                              height: 1.8,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ));
          },
        ),
      ),
    );
  }
}
