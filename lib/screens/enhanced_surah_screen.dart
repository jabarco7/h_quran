
import 'package:flutter/material.dart';
import '../models/surah.dart';
import '../models/verse.dart';
import '../data/verses_data.dart';
import '../services/quran_audio_controller.dart';
import '../widgets/surah_view.dart';

/// Enhanced Surah Screen that uses the new SurahView widget
/// Provides a complete Quran reading experience with audio playback
class EnhancedSurahScreen extends StatefulWidget {
  final Surah surah;

  const EnhancedSurahScreen({super.key, required this.surah});

  @override
  State<EnhancedSurahScreen> createState() => _EnhancedSurahScreenState();
}

class _EnhancedSurahScreenState extends State<EnhancedSurahScreen> {
  late final QuranAudioController _audioController;
  late Future<List<Verse>> _versesFuture;

  @override
  void initState() {
    super.initState();
    _audioController = QuranAudioController();
    _versesFuture = VersesData.getVersesForSurah(widget.surah.id);
  }

  @override
  void dispose() {
    _audioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Verse>>(
      future: _versesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(
              title: Text(widget.surah.nameAr),
              backgroundColor: Colors.green.shade100,
              elevation: 0,
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: Colors.red.shade400),
                  const SizedBox(height: 16),
                  Text(
                    'خطأ في تحميل الآيات',
                    style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${snapshot.error}',
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        final verses = snapshot.data ?? [];

        if (verses.isEmpty) {
          return Scaffold(
            appBar: AppBar(
              title: Text(widget.surah.nameAr),
              backgroundColor: Colors.green.shade100,
              elevation: 0,
            ),
            body: Center(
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
            ),
          );
        }

        return SurahView(
          surah: widget.surah,
          verses: verses,
          audioController: _audioController,
        );
      },
    );
  }
}
